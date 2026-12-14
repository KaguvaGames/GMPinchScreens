// UDP in the local network. Everybody calls once a second to the whole network, and then talks to the ones that answered.
// iPhones may not call to everybody without a permission from Apple, so they ask each address of their small network instead.
#include "../core/gps_core.h"
#include <cstring>

#ifdef __EMSCRIPTEN__
namespace gps {
std::unique_ptr<Net> open_net(bool, int& code, std::string& why) {
    code = NotSupported;
    why = "browsers can't search the local network: use PinchScreensNetwork.Game";
    return nullptr;
}
}
#else
#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>
#else
#include <arpa/inet.h>
#include <cerrno>
#include <fcntl.h>
#include <net/if.h>
#include <netinet/in.h>
#include <poll.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <unistd.h>
#if defined(__APPLE__)
#include <TargetConditionals.h>
#include <ifaddrs.h>
#endif
#endif

namespace gps {
namespace {

constexpr uint16_t kPort = 41973; // and the next ones, when several games run on one computer
constexpr int kPorts = 8;

#ifdef _WIN32
using Handle = SOCKET;
void shut(Handle h) { closesocket(h); }
std::string last() { return "socket error " + std::to_string(WSAGetLastError()); }
#else
using Handle = int;
constexpr Handle INVALID_SOCKET = -1;
void shut(Handle h) { close(h); }
std::string last() { return std::strerror(errno); }
#endif

struct Lan { uint32_t ip, mask; }; // host byte order
std::vector<Lan> lans() {
    std::vector<Lan> v;
#ifdef _WIN32
    ULONG n = 32768;
    std::vector<uint8_t> b(n);
    ULONG r = 0;
    for (int i = 0; i < 3 && (r = GetAdaptersAddresses(AF_INET, GAA_FLAG_SKIP_ANYCAST | GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER, nullptr,
                                                        reinterpret_cast<IP_ADAPTER_ADDRESSES*>(b.data()), &n)) == ERROR_BUFFER_OVERFLOW; ++i) b.resize(n);
    if (r != NO_ERROR) return v;
    for (auto* a = reinterpret_cast<IP_ADAPTER_ADDRESSES*>(b.data()); a; a = a->Next) {
        if (a->OperStatus != IfOperStatusUp || a->IfType == IF_TYPE_SOFTWARE_LOOPBACK) continue;
        for (auto* u = a->FirstUnicastAddress; u; u = u->Next) {
            const ULONG bits = u->OnLinkPrefixLength;
            if (bits > 0 && bits < 32) v.push_back({ntohl(reinterpret_cast<sockaddr_in*>(u->Address.lpSockaddr)->sin_addr.s_addr), ~0u << (32 - bits)});
        }
    }
#elif defined(__APPLE__)
    ifaddrs* all = nullptr;
    if (getifaddrs(&all) != 0) return v;
    for (ifaddrs* a = all; a; a = a->ifa_next) {
        if (!a->ifa_addr || a->ifa_addr->sa_family != AF_INET || !a->ifa_netmask || !(a->ifa_flags & IFF_UP) || (a->ifa_flags & (IFF_LOOPBACK | IFF_POINTOPOINT))) continue;
        v.push_back({ntohl(reinterpret_cast<sockaddr_in*>(a->ifa_addr)->sin_addr.s_addr), ntohl(reinterpret_cast<sockaddr_in*>(a->ifa_netmask)->sin_addr.s_addr)});
    }
    freeifaddrs(all);
#else // getifaddrs needs Android 7
    const int s = socket(AF_INET, SOCK_DGRAM, 0);
    if (s < 0) return v;
    ifreq all[32];
    ifconf c{};
    c.ifc_len = sizeof all;
    c.ifc_req = all;
    if (ioctl(s, SIOCGIFCONF, &c) == 0)
        for (size_t i = 0; i < static_cast<size_t>(c.ifc_len) / sizeof(ifreq); ++i) {
            ifreq r = all[i];
            if (r.ifr_addr.sa_family != AF_INET) continue;
            const uint32_t ip = ntohl(reinterpret_cast<sockaddr_in*>(&r.ifr_addr)->sin_addr.s_addr);
            if (ioctl(s, SIOCGIFFLAGS, &r) != 0 || !(r.ifr_flags & IFF_UP) || (r.ifr_flags & (IFF_LOOPBACK | IFF_POINTOPOINT))) continue;
            if (ioctl(s, SIOCGIFNETMASK, &r) == 0) v.push_back({ip, ntohl(reinterpret_cast<sockaddr_in*>(&r.ifr_addr)->sin_addr.s_addr)});
        }
    close(s);
#endif
    return v;
}

class Udp : public Net {
public:
    Handle h = INVALID_SOCKET;
    bool only_here = false;
    uint16_t port = 0;
    std::map<Address, double> friends;
    std::vector<uint32_t> ask; // addresses still to call (iOS)
    double next_ask = 0;

    ~Udp() override {
        if (h != INVALID_SOCKET) shut(h);
#ifdef _WIN32
        WSACleanup();
#endif
    }
    bool to(uint32_t ip, uint16_t p, const Bytes& b) {
        sockaddr_in a{};
        a.sin_family = AF_INET;
        a.sin_port = htons(p);
        a.sin_addr.s_addr = htonl(ip);
        return sendto(h, reinterpret_cast<const char*>(b.data()), static_cast<int>(b.size()), 0, reinterpret_cast<sockaddr*>(&a), sizeof a) == static_cast<int>(b.size());
    }
    void send(const Bytes& b, bool find, double now) override {
        for (auto i = friends.begin(); i != friends.end();) {
            if (now - i->second > 10000) { i = friends.erase(i); continue; }
            to(i->first.ip, i->first.port, b);
            ++i;
        }
        // another window on this computer
        if (find)
            for (int i = 0; i < kPorts; ++i)
                if (kPort + i != port) to(0x7F000001, static_cast<uint16_t>(kPort + i), b);
        if (only_here) return;
#if defined(__APPLE__) && TARGET_OS_IPHONE
        if (find && ask.empty() && now >= next_ask) {
            next_ask = now + (friends.empty() ? 4000 : 15000);
            for (const Lan& l : lans()) {
                const uint32_t net = l.ip & l.mask, most = ~l.mask;
                if (most < 2 || most > 1023) continue; // a large network (a school, a company): the others must call this one
                for (uint32_t k = 1; k < most; ++k) if ((net | k) != l.ip) ask.push_back(net | k);
            }
        }
        for (int i = 0; i < 40 && !ask.empty(); ++i) { to(ask.back(), kPort, b); ask.pop_back(); }
#else
        if (!find) return;
        for (const Lan& l : lans())
            for (int i = 0; i < kPorts; ++i) to(l.ip | ~l.mask, static_cast<uint16_t>(kPort + i), b);
#endif
    }
    bool receive(Bytes& b, Address& from, int wait) override {
#ifdef _WIN32
        WSAPOLLFD p{h, POLLRDNORM, 0};
        if (wait > 0 && WSAPoll(&p, 1, wait) == 0) return false;
        int n = sizeof(sockaddr_in);
#else
        pollfd p{h, POLLIN, 0};
        if (wait > 0 && poll(&p, 1, wait) == 0) return false;
        socklen_t n = sizeof(sockaddr_in);
#endif
        sockaddr_in a{};
        b.resize(2048);
        const auto k = recvfrom(h, reinterpret_cast<char*>(b.data()), b.size(), 0, reinterpret_cast<sockaddr*>(&a), &n);
        if (k <= 0) { // also "nobody listens there", after a packet to a window that closed
            if (wait > 0) std::this_thread::sleep_for(std::chrono::milliseconds(1));
            return false;
        }
        b.resize(static_cast<size_t>(k));
        from = {ntohl(a.sin_addr.s_addr), ntohs(a.sin_port)};
        return true;
    }
    void known(const Address& a, double now) override {
        if (friends.size() < 32 || friends.count(a)) friends[a] = now;
    }
};

} // namespace

std::unique_ptr<Net> open_net(bool this_computer, int& code, std::string& why) {
    code = Failed;
#ifdef _WIN32
    WSADATA d;
    if (WSAStartup(MAKEWORD(2, 2), &d) != 0) { why = "Winsock doesn't start"; return nullptr; }
#endif
    auto u = std::make_unique<Udp>();
    u->only_here = this_computer;
    u->h = socket(AF_INET, SOCK_DGRAM, 0);
    if (u->h == INVALID_SOCKET) { why = last(); return nullptr; }
    int yes = 1;
    setsockopt(u->h, SOL_SOCKET, SO_BROADCAST, reinterpret_cast<const char*>(&yes), sizeof yes);
#ifdef _WIN32
    setsockopt(u->h, SOL_SOCKET, SO_EXCLUSIVEADDRUSE, reinterpret_cast<const char*>(&yes), sizeof yes);
    u_long on = 1;
    ioctlsocket(u->h, FIONBIO, &on);
#else
    fcntl(u->h, F_SETFL, fcntl(u->h, F_GETFL, 0) | O_NONBLOCK);
#if defined(__APPLE__)
    setsockopt(u->h, SOL_SOCKET, SO_NOSIGPIPE, &yes, sizeof yes);
#endif
#endif
    for (int i = 0; i < kPorts; ++i) {
        sockaddr_in a{};
        a.sin_family = AF_INET;
        a.sin_port = htons(static_cast<uint16_t>(kPort + i));
        a.sin_addr.s_addr = htonl(this_computer ? INADDR_LOOPBACK : INADDR_ANY);
        if (bind(u->h, reinterpret_cast<sockaddr*>(&a), sizeof a) == 0) {
            u->port = static_cast<uint16_t>(kPort + i);
            code = Ok;
            return u;
        }
    }
    why = "UDP ports 41973 to 41980 are taken: " + last();
    return nullptr;
}

} // namespace gps
#endif
