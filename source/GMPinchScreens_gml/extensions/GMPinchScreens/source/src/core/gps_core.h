// GMPinchScreens: the logic without GameMaker and without a network. Layout (gps_layout.cpp), one device (gps_node.cpp), and the
// engine that runs this device and the made-up ones of the tests (gps_engine.cpp)
#pragma once
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

namespace gps {

// The values of spec.gmidl
enum Error { Ok = 0, NotSupported = -1, InvalidArgument = -2, NotStarted = -3, Failed = -4 };
enum Network { Local = 0, Game = 1, ThisComputer = 2 };
enum EventType { DeviceFound, DeviceLost, Swiped, Joined, Parted, Refused, Message };
enum Reason { None, NoPartner, NotAlike, Ambiguous, NoAnswer };
enum Edge { Right, Top, Left, Bottom };

constexpr int kOthers = 15; // devices one can see
constexpr int kLinks = 8;   // pinches one device keeps
constexpr size_t kText = 900;

struct Event {
    int type = 0;
    uint32_t device = 0;
    int edge = -1;
    double position = 0; // mm in the node, pixels in GML
    int reason = None;
    std::string text;
};

// Two devices beside each other. a is the lower number, so both make the same one
struct Link {
    uint32_t a = 0, b = 0;
    uint16_t a_epoch = 0, b_epoch = 0; // old links of a device that left or was turned don't count
    uint8_t a_edge = 0, b_edge = 0;
    float a_pos = 0, b_pos = 0; // mm from the top or left end of the edge
    uint32_t stamp = 0;         // order of the pinches: new ones win over old ones
    bool operator==(const Link& o) const {
        return a == o.a && b == o.b && a_epoch == o.a_epoch && b_epoch == o.b_epoch && a_edge == o.a_edge && b_edge == o.b_edge && a_pos == o.a_pos &&
               b_pos == o.b_pos && stamp == o.stamp;
    }
};
// What everybody must know about a device
struct Record {
    uint32_t id = 0;
    uint16_t epoch = 0;
    uint32_t since = 0; // stamp of its first pinch since it was alone. 0 = alone
    float w = 0, h = 0, bezel = 0;
    std::string name;
    std::vector<Link> links;
};
struct Screen {
    uint32_t id = 0;
    double x = 0, y = 0, w = 0, h = 0;
    int turn = 0; // quarter turns against the clock
    std::vector<uint32_t> beside;
};
struct Field {
    double w = 0, h = 0;
    uint32_t host = 0;
    std::vector<Screen> screens; // the host first
    std::vector<Link> dropped;   // links that can't be true any more: their screens would cover each other
    const Screen* find(uint32_t id) const {
        for (const Screen& s : screens)
            if (s.id == id) return &s;
        return nullptr;
    }
};
// The field of device `me`. The same records give the same field on every device
Field make_field(const std::vector<const Record*>& all, uint32_t me);

struct Swipe {
    uint16_t n = 0; // 0 = none
    uint8_t edge = 0;
    float pos = 0, speed = 0; // mm, mm per second
    double start = 0, end = 0;
    uint32_t order = 0;
};
struct Choice {
    uint16_t mine = 0;
    uint32_t peer = 0;
    uint16_t its = 0;
};

using Bytes = std::vector<uint8_t>;

// One device. Not thread safe. `now` is its own clock in ms
class Node {
public:
    std::function<void(const Event&)> on_event;
    std::function<void(const Bytes&, bool find)> on_send; // find: also to those who are not known yet
    double window = 400;
    bool pinching = true;

    Node(const std::string& game, const std::string& name, uint32_t id);
    void screen(double w, double h, double pixels_per_mm, double now);
    void bezel(double mm);
    void touch(int finger, double x, double y, bool down, double now); // pixels
    bool receive(const uint8_t* p, size_t n, double now); // true: a packet of the same game
    void tick(double now);
    void leave(double now);
    void bye(double now);
    int send(const std::string& text, uint32_t to, double now, std::string& why);
    double host_time(double now);

    uint32_t id() const { return me_.id; }
    const Field& field() const { return field_; }
    int version() const { return version_; }
    std::string name_of(uint32_t id) const;
    double ppm() const { return ppm_; }
    struct Seen { uint32_t id; std::string name; bool joined; double ping, clock; };
    std::vector<Seen> seen() const;

private:
    struct Sample { double t, x, y; };
    struct Finger { bool down = false; bool alone = true; std::vector<Sample> path; };
    struct Clock { double rtt, offset, at; };
    struct Peer {
        Record r;
        Swipe swipe;
        Choice choice;
        uint16_t seq = 0;
        double heard = 0;        // my clock
        double stamp = 0;        // its clock in its last packet
        std::vector<Clock> clocks;
        double rtt = -1, offset = 0; // its clock - mine
        // messages
        std::deque<std::pair<uint32_t, std::string>> out;
        double sent = -1e9;
        uint32_t expected = 0;
        std::map<uint32_t, std::pair<uint32_t, std::string>> early; // number -> the number before it, text
    };
    struct Made { Link link; double at; double bad; };

    void lift(Finger& f, double now);
    void decide(double now);
    void agree(double now);
    void refuse(int reason);
    void join(Peer& p, double now);
    void check_links(double now);
    void refresh(double now);
    void alone(double now);
    void drop(uint32_t id, double now);
    void state(double now, bool find);
    void data(Peer& p, double now);
    bool read_state(const uint8_t* p, size_t n, double now);
    bool read_data(const uint8_t* p, size_t n, double now);
    void hurry(double now, double ms) { if (now + ms > fast_until_) fast_until_ = now + ms; soon_ = true; }
    void tell(int type, uint32_t device = 0, int edge = -1, double pos = 0, int reason = None, const std::string& text = {});
    uint32_t order(uint32_t seen = 0) { return order_ = (seen > order_ ? seen : order_) + 1; }

    uint32_t game_;
    Record me_;
    double ppm_ = 0, px_w_ = 0, px_h_ = 0;
    Finger fingers_[10];
    Swipe swipe_;
    bool waiting_ = false; // swipe_ has no answer yet
    Choice choice_;
    double choice_until_ = 0;
    std::vector<Made> made_;
    std::map<uint32_t, Peer> peers_;
    Field field_;
    int version_ = 0;
    uint32_t again_ = 0; // pinched again while it was in the field
    uint32_t order_ = 0;
    uint16_t seq_ = 0;
    double next_ = 0, next_find_ = 0, last_ = -1e9, fast_until_ = 0;
    bool soon_ = true;
    double shown_ = 0, shown_at_ = 0;
    uint32_t shown_host_ = 0;
};

void seal(Bytes& b); // the end of every packet: a checksum
uint32_t new_id();
std::string to_text(const Bytes& b);              // base64
bool from_text(const std::string& s, Bytes& b);

// ---------------------------------------------------------------------------------------------------------------- platform

struct Address { uint32_t ip = 0; uint16_t port = 0; bool operator<(const Address& o) const { return ip != o.ip ? ip < o.ip : port < o.port; } };
// UDP in the local network (src/platform/gps_net.cpp). Browsers have none: open_net returns null
class Net {
public:
    virtual ~Net() = default;
    virtual void send(const Bytes& b, bool find, double now) = 0;
    virtual bool receive(Bytes& b, Address& from, int wait_ms) = 0; // false: nothing came in time
    virtual void known(const Address& a, double now) = 0;           // this one plays the same game
};
std::unique_ptr<Net> open_net(bool this_computer, int& code, std::string& why);

// How large the pixels are
struct Glass {
    double per_mm = 0;    // pixels of a window per mm (computers)
    double long_mm = 0;   // the long side of everything the game covers (phones, browsers). One of the two is set
    bool exact = false;
    std::string source;
};
Glass glass();
void hold_network(bool yes); // Android: hear broadcasts

// ---------------------------------------------------------------------------------------------------------------- engine

class Engine {
public:
    static Engine& get();
    int fail(int code, const std::string& why);
    std::string last_error();

    int start(const std::string& game, const std::string& name, int network);
    void stop();
    bool started();
    void listen(std::function<void(const Event&)> f);
    void transport(std::function<void(const std::string&)> f);
    int receive(const std::string& packet);

    int size(double w, double h, double window_w);
    int per_mm(double v);
    int bezel(double mm);
    int touch(int finger, double x, double y, bool down);
    void pinching(bool on);
    int window(double ms);
    struct Info { double w, h, per_mm; bool exact; std::string source; };
    Info info();

    uint32_t device();
    std::vector<Node::Seen> devices();
    struct View { Field field; int version = 0; uint32_t me = 0; std::map<uint32_t, std::string> names; };
    View view(int index = 0);
    double time();
    int leave();
    int send(const std::string& text, uint32_t to);
    void frame(); // browsers: once a frame, there is no thread

    int test_start(int count, double w, double h, double per_mm);
    int test_network(double loss, double delay, double jitter, double clocks);
    int test_screen(int i, double w, double h, double per_mm);
    int test_swipe(int i, double x1, double y1, double x2, double y2, double ms, double wait);
    int test_advance(double ms);
    uint32_t test_device(int i);
    double test_time(int i);
    int test_do(int i, int what);
    int test_send(int i, const std::string& text, uint32_t to);
    std::string test_heard(int i);
    int test_noise(int count);

private:
    struct World;
    double now() const;
    double per_mm_now();
    void apply();
    void hook(Node& n);
    void run();
    void step(double t);

    std::recursive_mutex m_;
    std::string error_;
    std::function<void(const Event&)> listener_;
    std::function<void(const std::string&)> transport_;
    std::unique_ptr<Node> node_;
    std::unique_ptr<Net> net_;
    std::unique_ptr<World> world_;
    std::thread th_;
    bool quit_ = false;
    int network_ = Local;
    double w_ = 0, h_ = 0, window_w_ = 0, own_per_mm_ = 0, bezel_ = 4, window_ = 400;
    bool pinching_ = true;
    Glass glass_;
    bool glass_known_ = false;
};

} // namespace gps
