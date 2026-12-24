// One device: its fingers, what it knows of the others, and the packets.
//
// There is one kind of news, the state: everything the others must know about this device, sent again and again. A lost packet
// does no harm, and everybody ends with the same picture. Both ends of a pinch must choose each other before a link counts.
#include "gps_core.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <random>

namespace gps {
namespace {

constexpr uint8_t kMagic[3] = {'G', 'P', 'S'};
constexpr uint8_t kVersion = 1, kState = 1, kData = 2, kBye = 3;
constexpr double kEvery = 400, kFast = 50, kFind = 1000, kLost = 5000;
constexpr double kAlike = 3;      // times as fast
constexpr double kClear = 0.35;   // how much better the best one must be than the second
constexpr double kAnswer = 2000;  // ms to wait for the other's choice
constexpr size_t kName = 120;
constexpr size_t kQueue = 256;

struct Writer {
    Bytes b;
    void raw(const void* p, size_t n) { const uint8_t* c = static_cast<const uint8_t*>(p); b.insert(b.end(), c, c + n); }
    template <class T> void put(T v) { raw(&v, sizeof v); } // every platform of GameMaker is little-endian
    void text(const std::string& s) { put(static_cast<uint16_t>(s.size())); raw(s.data(), s.size()); }
};
struct Reader {
    const uint8_t* p;
    size_t n;
    bool ok = true;
    template <class T> T get() {
        T v{};
        if (n < sizeof v) { ok = false; n = 0; return v; }
        std::memcpy(&v, p, sizeof v);
        p += sizeof v;
        n -= sizeof v;
        return v;
    }
    double number(double low, double high) { const double v = get<double>(); if (!(v >= low && v <= high)) ok = false; return ok ? v : 0; }
    float small(float low, float high) { const float v = get<float>(); if (!(v >= low && v <= high)) ok = false; return ok ? v : 0; }
    std::string text(size_t most) {
        const size_t k = get<uint16_t>();
        if (!ok || k > n || k > most) { ok = false; return {}; }
        std::string s(reinterpret_cast<const char*>(p), k);
        p += k;
        n -= k;
        return s;
    }
};
uint32_t hash(const uint8_t* p, size_t n) {
    uint32_t h = 2166136261u;
    for (size_t i = 0; i < n; ++i) h = (h ^ p[i]) * 16777619u;
    return h;
}
std::string cut(std::string s, size_t most) { // never in the middle of a letter
    if (s.size() <= most) return s;
    while (most > 0 && (static_cast<unsigned char>(s[most]) & 0xC0) == 0x80) --most;
    s.resize(most);
    return s;
}
constexpr double kMs = 1e15; // a clock can't be beyond this

} // namespace

void seal(Bytes& b) {
    const uint32_t h = hash(b.data(), b.size());
    for (int i = 0; i < 4; ++i) b.push_back(static_cast<uint8_t>(h >> 8 * i));
}
uint32_t new_id() {
    static std::mt19937 r = [] {
        std::random_device d;
        const auto t = std::chrono::high_resolution_clock::now().time_since_epoch().count();
        std::seed_seq s{d(), d(), static_cast<unsigned>(t), static_cast<unsigned>(t >> 20)};
        return std::mt19937(s);
    }();
    return 1 + (r() & 0x3FFFFFFF);
}
std::string to_text(const Bytes& b) {
    static const char k[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    std::string s;
    s.reserve(b.size() * 4 / 3 + 3);
    for (size_t i = 0; i < b.size(); i += 3) {
        const uint32_t v = b[i] << 16 | (i + 1 < b.size() ? b[i + 1] << 8 : 0) | (i + 2 < b.size() ? b[i + 2] : 0);
        const size_t n = std::min<size_t>(3, b.size() - i) + 1;
        for (size_t j = 0; j < n; ++j) s += k[v >> (18 - 6 * j) & 63];
    }
    return s;
}
bool from_text(const std::string& s, Bytes& b) {
    b.clear();
    if (s.size() % 4 == 1 || s.size() > 4000) return false;
    uint32_t v = 0;
    int have = 0;
    for (char c : s) {
        const int d = c >= 'A' && c <= 'Z' ? c - 'A' : c >= 'a' && c <= 'z' ? c - 'a' + 26 : c >= '0' && c <= '9' ? c - '0' + 52 : c == '-' ? 62 : c == '_' ? 63 : -1;
        if (d < 0) return false;
        v = v << 6 | static_cast<uint32_t>(d);
        have += 6;
        if (have >= 8) { have -= 8; b.push_back(static_cast<uint8_t>(v >> have)); }
    }
    return true;
}

Node::Node(const std::string& game, const std::string& name, uint32_t id) : game_(hash(reinterpret_cast<const uint8_t*>(game.data()), game.size())) {
    me_.id = id;
    me_.name = cut(name, kName);
    me_.bezel = 4;
}
std::string Node::name_of(uint32_t id) const {
    if (id == me_.id) return me_.name;
    const auto p = peers_.find(id);
    return p == peers_.end() ? "" : p->second.r.name;
}
std::vector<Node::Seen> Node::seen() const {
    std::vector<Seen> v;
    for (const auto& [id, p] : peers_) v.push_back({id, p.r.name, field_.find(id) != nullptr, std::max(0.0, p.rtt), p.offset});
    return v;
}
void Node::tell(int type, uint32_t device, int edge, double pos, int reason, const std::string& text) {
    if (on_event) on_event({type, device, edge, pos, reason, text});
}

// ------------------------------------------------------------------------------------------------ the screen and the fingers

void Node::screen(double w, double h, double pixels_per_mm, double now) {
    if (pixels_per_mm <= 0) return;
    const float mw = static_cast<float>(std::clamp(w / pixels_per_mm, 5.0, 5000.0)), mh = static_cast<float>(std::clamp(h / pixels_per_mm, 5.0, 5000.0));
    px_w_ = w;
    px_h_ = h;
    ppm_ = pixels_per_mm;
    if (std::fabs(mw - me_.w) < 0.5f + me_.w * 0.005f && std::fabs(mh - me_.h) < 0.5f + me_.h * 0.005f) return;
    const bool first = me_.w == 0;
    me_.w = mw;
    me_.h = mh;
    if (first) { refresh(now); hurry(now, 300); }
    else leave(now); // it doesn't lie as before
}
void Node::bezel(double mm) {
    me_.bezel = static_cast<float>(mm);
    soon_ = true;
}
void Node::touch(int i, double x, double y, bool down, double now) {
    if (i < 0 || i > 9 || ppm_ <= 0) return;
    Finger& f = fingers_[i];
    if (down) {
        if (!f.down) {
            f = {};
            f.down = true;
            for (int k = 0; k < 10; ++k)
                if (k != i && fingers_[k].down) fingers_[k].alone = f.alone = false; // two fingers on one screen: the game's own zoom
        }
        if (f.path.size() >= 256) f.path.erase(f.path.begin(), f.path.begin() + 128);
        f.path.push_back({now, x / ppm_, y / ppm_});
        return;
    }
    if (!f.down) return;
    f.down = false;
    lift(f, now);
    f.path.clear();
}
// Was that a swipe off an edge? Its last straight piece counts
void Node::lift(Finger& f, double now) {
    const std::vector<Sample>& s = f.path;
    if (!pinching || !f.alone || s.size() < 2) return;
    size_t e = s.size() - 1;
    while (e > 0 && std::hypot(s[e].x - s[e - 1].x, s[e].y - s[e - 1].y) < 0.1) --e; // the last move
    if (e == 0) return;
    size_t back = e;
    while (back > 0 && s[e].t - s[back - 1].t <= 120) --back;
    if (back == e) --back; // a slow frame
    const double dx = s[e].x - s[back].x, dy = s[e].y - s[back].y;
    const bool flat = std::fabs(dx) > std::fabs(dy);
    const double sign = (flat ? dx : dy) > 0 ? 1 : -1;
    const auto along = [&](const Sample& a) { return (flat ? a.x : a.y) * sign; };
    const auto across = [&](const Sample& a) { return flat ? a.y : a.x; };
    size_t b = e;
    while (b > 0 && s[e].t - s[b - 1].t <= 600 && along(s[b - 1]) < along(s[b]) + 0.3) --b;
    while (b < e && along(s[b + 1]) - along(s[b]) < 0.1) ++b; // the finger that waited before it went
    const double length = along(s[e]) - along(s[b]), side = across(s[e]) - across(s[b]), time = std::max(s[e].t - s[b].t, 1.0), speed = length / time * 1000;
    const double size = flat ? me_.w : me_.h, wide = flat ? me_.h : me_.w;
    const double left = sign > 0 ? size - along(s[e]) : -along(s[e]); // mm to the edge
    // A finger that slid off the glass onto the bezel stays pinned at the edge until it lifts: there the pause doesn't count,
    // and the swipe's moment is when it reached the edge. Anywhere else a finger that rested before it left is no swipe
    const bool at_edge = left <= 5;
    if (!at_edge && now - s[e].t > 100) return;
    if (length < 8 || std::fabs(side) > length * 0.6 || speed < 40 || left > std::min(25.0, size * 0.4)) return;

    Swipe w;
    w.n = static_cast<uint16_t>(swipe_.n == 65535 ? 1 : swipe_.n + 1);
    w.edge = static_cast<uint8_t>(flat ? (sign > 0 ? Right : Left) : (sign > 0 ? Bottom : Top));
    w.pos = static_cast<float>(std::clamp(across(s[e]) + side / length * std::max(0.0, left), 0.0, wide));
    w.speed = static_cast<float>(std::min(speed, 1e5));
    w.start = s[b].t;
    w.end = at_edge ? s[e].t : now;
    w.order = order();
    swipe_ = w;
    waiting_ = true;
    choice_ = {};
    hurry(now, window + 1000);
    tell(Swiped, 0, w.edge, w.pos);
}

// ------------------------------------------------------------------------------------------------ two become one

void Node::refuse(int reason) {
    waiting_ = false;
    choice_ = {};
    tell(Refused, 0, swipe_.edge, swipe_.pos, reason);
}
// Everybody who swiped at the same moment is known now: who fits best?
void Node::decide(double now) {
    double slow = 60;
    for (const auto& [id, p] : peers_) slow = std::max(slow, std::min(400.0, p.rtt));
    if (now < swipe_.end + window + slow + 60) return;
    double best = 1e9, second = 1e9;
    const Peer* who = nullptr;
    bool near_miss = false;
    for (const auto& [id, p] : peers_) {
        if (p.swipe.n == 0 || p.rtt < 0) continue;
        const double start = p.swipe.start - p.offset, end = p.swipe.end - p.offset, apart = std::fabs(end - swipe_.end), room = std::min(p.rtt / 2, 100.0);
        if (apart > window * 2 + room) continue;
        const double times = std::max(p.swipe.speed, swipe_.speed) / std::max(1e-3f, std::min(p.swipe.speed, swipe_.speed));
        // a longer window (people by hand) also lets the two slides overlap less; at the default 400 ms nothing changes
        const bool together = std::max(start, swipe_.start) <= std::min(end, swipe_.end) + 150 + room + std::max(0.0, window - 400);
        if (apart > window + room || times > kAlike || !together) { near_miss = true; continue; }
        const double score = apart / window + std::log(times) / std::log(kAlike) * 0.5;
        if (score < best) { second = best; best = score; who = &p; }
        else second = std::min(second, score);
    }
    if (!who) { refuse(near_miss ? NotAlike : NoPartner); return; }
    if (second - best < kClear) { refuse(Ambiguous); return; }
    choice_ = {swipe_.n, who->r.id, who->swipe.n};
    choice_until_ = now + kAnswer;
    hurry(now, 1000);
}
void Node::agree(double now) {
    const auto it = peers_.find(choice_.peer);
    if (it == peers_.end()) { refuse(NoAnswer); return; }
    Peer& p = it->second;
    if (p.choice.mine == choice_.its && p.choice.peer == me_.id && p.choice.its == choice_.mine && p.swipe.n == choice_.its) { join(p, now); return; }
    const bool other = p.choice.mine == choice_.its && p.choice.peer != me_.id && p.choice.peer != 0;
    if (other || now > choice_until_) refuse(NoAnswer);
}
void Node::join(Peer& p, double now) {
    waiting_ = false; // choice_ stays: the other one may still need it
    Link l;
    const bool first = me_.id < p.r.id;
    l.a = first ? me_.id : p.r.id;
    l.b = first ? p.r.id : me_.id;
    l.a_epoch = first ? me_.epoch : p.r.epoch;
    l.b_epoch = first ? p.r.epoch : me_.epoch;
    l.a_edge = first ? swipe_.edge : p.swipe.edge;
    l.b_edge = first ? p.swipe.edge : swipe_.edge;
    l.a_pos = first ? swipe_.pos : p.swipe.pos;
    l.b_pos = first ? p.swipe.pos : swipe_.pos;
    l.stamp = std::max(swipe_.order, p.swipe.order);
    order(l.stamp);
    made_.erase(std::remove_if(made_.begin(), made_.end(), [&](const Made& m) { return m.link.a == l.a && m.link.b == l.b; }), made_.end());
    made_.insert(made_.begin(), {l, now, 0});
    if (made_.size() > kLinks) made_.pop_back();
    if (me_.since == 0) me_.since = l.stamp;
    if (field_.find(p.r.id)) again_ = p.r.id;
    hurry(now, 1500);
    refresh(now);
}
// Links that the other end doesn't have, or that can't be true
void Node::check_links(double now) {
    bool gone = false;
    for (size_t i = 0; i < made_.size();) {
        Made& m = made_[i];
        const uint32_t other = m.link.a == me_.id ? m.link.b : m.link.a;
        const uint16_t epoch = m.link.a == me_.id ? m.link.b_epoch : m.link.a_epoch;
        const auto p = peers_.find(other);
        bool bad = p == peers_.end() || p->second.r.epoch != epoch;
        if (!bad) {
            const std::vector<Link>& l = p->second.r.links;
            const bool both = std::find(l.begin(), l.end(), m.link) != l.end(), dropped = std::find(field_.dropped.begin(), field_.dropped.end(), m.link) != field_.dropped.end();
            if (both && !dropped) { m.at = 0; m.bad = 0; }
            else if (m.at != 0 && !dropped) bad = now - m.at > 2500; // the other one has it in a moment
            else if (m.bad == 0) m.bad = now;
            else bad = now - m.bad > 1500;
        }
        if (bad) { made_.erase(made_.begin() + static_cast<long>(i)); gone = true; }
        else ++i;
    }
    if (gone) { hurry(now, 800); refresh(now); }
}
void Node::refresh(double now) {
    me_.links.clear();
    for (const Made& m : made_) me_.links.push_back(m.link);
    std::vector<const Record*> all{&me_};
    for (const auto& [id, p] : peers_)
        if (p.r.w > 0) all.push_back(&p.r);
    Field f = make_field(all, me_.id);
    if (f.screens.size() < 2 && made_.empty() && me_.since != 0) { me_.since = 0; soon_ = true; }

    const auto same = [](const Field& a, const Field& b) {
        if (a.host != b.host || a.screens.size() != b.screens.size()) return false;
        for (const Screen& s : a.screens) {
            const Screen* o = b.find(s.id);
            if (!o || o->turn != s.turn || std::fabs(o->x - s.x) + std::fabs(o->y - s.y) + std::fabs(o->w - s.w) + std::fabs(o->h - s.h) > 0.01) return false;
        }
        return true;
    };
    const Field old = std::move(field_);
    field_ = std::move(f);
    if (same(old, field_)) return;
    ++version_;
    for (const Screen& s : field_.screens) {
        if (s.id == me_.id || (old.find(s.id) && s.id != again_)) continue;
        int edge = -1;
        double pos = 0;
        for (const Link& l : me_.links) {
            if (l.a == s.id) { edge = l.b_edge; pos = l.b_pos; }
            if (l.b == s.id) { edge = l.a_edge; pos = l.a_pos; }
        }
        tell(Joined, s.id, edge, pos, None, name_of(s.id));
    }
    again_ = 0;
    for (const Screen& s : old.screens)
        if (s.id != me_.id && !field_.find(s.id)) {
            const auto p = peers_.find(s.id);
            if (p != peers_.end()) p->second.out.clear();
            tell(Parted, s.id, -1, 0, None, name_of(s.id));
        }
    (void)now;
}
void Node::leave(double now) {
    ++me_.epoch;
    made_.clear();
    me_.since = 0;
    if (waiting_) { waiting_ = false; choice_ = {}; }
    hurry(now, 800);
    refresh(now);
}
void Node::drop(uint32_t id, double now) {
    const auto p = peers_.find(id);
    if (p == peers_.end()) return;
    const std::string name = p->second.r.name;
    made_.erase(std::remove_if(made_.begin(), made_.end(), [&](const Made& m) { return m.link.a == id || m.link.b == id; }), made_.end());
    // the field first: "parted" needs the name
    p->second.r.links.clear();
    refresh(now);
    peers_.erase(p);
    tell(DeviceLost, id, -1, 0, None, name);
}

// ------------------------------------------------------------------------------------------------ packets

void Node::state(double now, bool find) {
    if (!on_send) return;
    Writer w;
    w.raw(kMagic, 3);
    w.put(kVersion);
    w.put(game_);
    w.put(me_.id);
    w.put(kState);
    w.put(++seq_);
    w.put(now);
    w.put(me_.epoch);
    w.put(me_.since);
    w.put(order_);
    w.put(me_.w);
    w.put(me_.h);
    w.put(me_.bezel);
    w.text(me_.name);
    w.put(static_cast<uint8_t>(me_.links.size()));
    for (const Link& l : me_.links) {
        w.put(l.a); w.put(l.b); w.put(l.a_epoch); w.put(l.b_epoch); w.put(l.a_edge); w.put(l.b_edge); w.put(l.a_pos); w.put(l.b_pos); w.put(l.stamp);
    }
    w.put(swipe_.n); w.put(swipe_.edge); w.put(swipe_.pos); w.put(swipe_.speed); w.put(swipe_.start); w.put(swipe_.end); w.put(swipe_.order);
    w.put(choice_.mine); w.put(choice_.peer); w.put(choice_.its);
    w.put(static_cast<uint8_t>(peers_.size()));
    for (const auto& [id, p] : peers_) {
        w.put(id);
        w.put(p.stamp);                              // "your clock said this
        w.put(static_cast<float>(now - p.heard));    //  so many ms ago", and that tells both the way's time and the clocks' difference
        w.put(p.expected);                           // messages before this one have come
    }
    seal(w.b);
    on_send(w.b, find);
}
bool Node::receive(const uint8_t* p, size_t n, double now) {
    if (n < 5) return false;
    n -= 4;
    const uint32_t h = hash(p, n);
    for (int i = 0; i < 4; ++i) if (p[n + static_cast<size_t>(i)] != static_cast<uint8_t>(h >> 8 * i)) return false; // damaged on its way
    Reader r{p, n};
    uint8_t m[3] = {r.get<uint8_t>(), r.get<uint8_t>(), r.get<uint8_t>()};
    if (!r.ok || std::memcmp(m, kMagic, 3) != 0 || r.get<uint8_t>() != kVersion || r.get<uint32_t>() != game_) return false;
    const uint32_t id = r.get<uint32_t>();
    const uint8_t kind = r.get<uint8_t>();
    if (!r.ok || id == 0 || id > 0x7FFFFFFF || id == me_.id) return false;
    if (kind == kBye) {
        if (r.n != 0) return false;
        drop(id, now);
        return true;
    }
    if (kind == kState) return read_state(p, n, now);
    return kind == kData && read_data(p, n, now);
}
bool Node::read_state(const uint8_t* bytes, size_t n, double now) {
    Reader r{bytes, n};
    r.get<uint64_t>(); // magic, version, game
    Record d;
    d.id = r.get<uint32_t>();
    r.get<uint8_t>();
    const uint16_t seq = r.get<uint16_t>();
    const double stamp = r.number(-kMs, kMs);
    d.epoch = r.get<uint16_t>();
    d.since = r.get<uint32_t>();
    const uint32_t its_order = r.get<uint32_t>();
    d.w = r.small(0, 5000);
    d.h = r.small(0, 5000);
    d.bezel = r.small(0, 100);
    d.name = r.text(kName);
    const int links = r.get<uint8_t>();
    if (!r.ok || links > kLinks) return false;
    for (int i = 0; i < links; ++i) {
        Link l;
        l.a = r.get<uint32_t>(); l.b = r.get<uint32_t>(); l.a_epoch = r.get<uint16_t>(); l.b_epoch = r.get<uint16_t>();
        l.a_edge = r.get<uint8_t>(); l.b_edge = r.get<uint8_t>(); l.a_pos = r.small(0, 5000); l.b_pos = r.small(0, 5000); l.stamp = r.get<uint32_t>();
        if (!r.ok || l.a >= l.b || (l.a != d.id && l.b != d.id) || l.a_edge > 3 || l.b_edge > 3) return false;
        d.links.push_back(l);
    }
    Swipe s;
    s.n = r.get<uint16_t>(); s.edge = r.get<uint8_t>(); s.pos = r.small(0, 5000); s.speed = r.small(0, 1e6f);
    s.start = r.number(-kMs, kMs); s.end = r.number(-kMs, kMs); s.order = r.get<uint32_t>();
    Choice c;
    c.mine = r.get<uint16_t>(); c.peer = r.get<uint32_t>(); c.its = r.get<uint16_t>();
    const int echoes = r.get<uint8_t>();
    if (!r.ok || s.edge > 3 || its_order > 0x7FFFFFFF || echoes > kOthers) return false;
    double my_stamp = 0, held = -1;
    uint32_t acked = 0;
    for (int i = 0; i < echoes; ++i) {
        const uint32_t id = r.get<uint32_t>();
        const double t = r.number(-kMs, kMs);
        const float ago = r.small(0, 1e9f);
        const uint32_t next = r.get<uint32_t>();
        if (id == me_.id) { my_stamp = t; held = ago; acked = next; }
    }
    if (!r.ok || r.n != 0) return false;

    auto it = peers_.find(d.id);
    const bool fresh = it == peers_.end();
    if (fresh) {
        if (peers_.size() >= kOthers) return true;
        it = peers_.emplace(d.id, Peer{}).first;
    } else if (static_cast<int16_t>(seq - it->second.seq) <= 0 && now - it->second.heard < 1500) return true; // an old one that came late
    Peer& p = it->second;
    p.seq = seq;
    p.heard = now;
    p.stamp = stamp;
    if (its_order > order_ && its_order - order_ < 10000000) order_ = its_order;
    if (held >= 0 && my_stamp <= now) {
        const double rtt = std::max(0.0, now - my_stamp - held);
        if (rtt < 10000) {
            p.clocks.push_back({rtt, stamp + rtt / 2 - now, now});
            if (p.clocks.size() > 12) p.clocks.erase(p.clocks.begin());
            const Clock* best = &p.clocks[0]; // the quickest one was delayed the least
            for (const Clock& k : p.clocks) if (k.rtt <= best->rtt) best = &k;
            p.rtt = best->rtt;
            p.offset = best->offset;
        }
    }
    while (!p.out.empty() && p.out.front().first < acked) { p.out.pop_front(); p.sent = -1e9; }
    p.swipe = s;
    p.choice = c;
    const Record& o = p.r;
    const bool news = fresh || o.epoch != d.epoch || o.since != d.since || o.w != d.w || o.h != d.h || o.bezel != d.bezel || !(o.links == d.links);
    p.r = std::move(d);
    if (fresh) {
        hurry(now, 400); // it wants to know this one too, and the clocks
        tell(DeviceFound, p.r.id, -1, 0, None, p.r.name);
    }
    if (waiting_ && choice_.mine != 0) agree(now);
    if (news) refresh(now);
    return true;
}

// ------------------------------------------------------------------------------------------------ messages

int Node::send(const std::string& text, uint32_t to, double now, std::string& why) {
    if (text.size() > kText) { why = "the text is longer than 900 bytes"; return InvalidArgument; }
    if (to == me_.id || (to != 0 && !field_.find(to))) { why = "that device is not in the field"; return InvalidArgument; }
    for (auto& [id, p] : peers_)
        if ((to == 0 ? field_.find(id) != nullptr : id == to) && p.out.size() >= kQueue) { why = "too many messages wait"; return Failed; }
    for (auto& [id, p] : peers_) {
        if (to == 0 ? !field_.find(id) : id != to) continue;
        p.out.push_back({order(), text}); // the order counts up, with holes
        data(p, now);
    }
    return Ok;
}
// The first few that have not been confirmed. Each names the one before it, so nothing can be missed
void Node::data(Peer& p, double now) {
    if (p.out.empty() || !on_send) return;
    const double wait = std::clamp(p.rtt * 1.5 + 30, 60.0, 800.0);
    const bool all = now - p.sent >= wait;
    size_t i = all ? 0 : p.out.size() - 1; // a new one goes at once
    for (const size_t end = std::min<size_t>(p.out.size(), 16); i < end; ++i) {
        Writer w;
        w.raw(kMagic, 3);
        w.put(kVersion);
        w.put(game_);
        w.put(me_.id);
        w.put(kData);
        w.put(p.r.id);
        w.put(i == 0 ? 0u : p.out[i - 1].first);
        w.put(p.out[i].first);
        w.text(p.out[i].second);
        seal(w.b);
        on_send(w.b, false);
    }
    if (all) p.sent = now;
}
bool Node::read_data(const uint8_t* bytes, size_t n, double now) {
    Reader r{bytes, n};
    r.get<uint64_t>();
    const uint32_t id = r.get<uint32_t>();
    r.get<uint8_t>();
    const uint32_t to = r.get<uint32_t>(), before = r.get<uint32_t>(), seq = r.get<uint32_t>();
    const std::string text = r.text(kText);
    if (!r.ok || r.n != 0 || seq == 0 || before >= seq) return false;
    if (to != me_.id) return true;
    const auto it = peers_.find(id);
    if (it == peers_.end()) return true; // its state comes first
    Peer& p = it->second;
    soon_ = true; // confirm it
    if (seq < p.expected) return true;
    if (before != 0 && before >= p.expected) { // the one before it is missing
        if (p.early.size() < 64) p.early[seq] = {before, text};
        return true;
    }
    p.expected = seq + 1;
    tell(Message, id, -1, 0, None, text);
    for (auto e = p.early.begin(); e != p.early.end(); e = p.early.erase(e)) {
        if (e->first < p.expected) continue;       // came twice
        if (e->second.first >= p.expected) break;
        p.expected = e->first + 1;
        tell(Message, id, -1, 0, None, e->second.second);
    }
    (void)now;
    return true;
}
void Node::bye(double) {
    if (!on_send) return;
    Writer w;
    w.raw(kMagic, 3);
    w.put(kVersion);
    w.put(game_);
    w.put(me_.id);
    w.put(kBye);
    seal(w.b);
    for (int i = 0; i < 3; ++i) on_send(w.b, false);
}

// ------------------------------------------------------------------------------------------------ time

void Node::tick(double now) {
    if (now < last_) return;
    // this device slept (a phone in a pocket, a window being moved): the others are only lost if they stay silent from now on
    if (now - last_ > 2000)
        for (auto& [id, p] : peers_) p.heard += now - last_;
    last_ = now;
    if (me_.w <= 0) return; // the game has not said how large the screen is
    for (auto it = peers_.begin(); it != peers_.end();) {
        const uint32_t id = it->first;
        const bool lost = now - it->second.heard > kLost;
        ++it;
        if (lost) drop(id, now);
    }
    check_links(now);
    if (waiting_) {
        if (choice_.mine == 0) decide(now);
        if (waiting_ && choice_.mine != 0) agree(now);
    }
    for (auto& [id, p] : peers_)
        if (!p.out.empty() && now - p.sent >= std::clamp(p.rtt * 1.5 + 30, 60.0, 800.0)) data(p, now);
    if (soon_ && next_ > now + 8) next_ = now + 8; // several reasons, one packet
    if (now >= next_) {
        const bool find = now >= next_find_;
        if (find) next_find_ = now + kFind;
        soon_ = false;
        state(now, find);
        next_ = now + (now < fast_until_ ? kFast : kEvery);
    }
}
double Node::host_time(double now) {
    double want = 0;
    const auto p = peers_.find(field_.host);
    if (p != peers_.end()) want = p->second.offset;
    const double dt = std::max(0.0, now - shown_at_);
    if (shown_host_ != field_.host || std::fabs(want - shown_) > 200) shown_ = want;
    else shown_ += std::clamp(want - shown_, -dt * 0.05, dt * 0.05); // never backwards
    shown_host_ = field_.host;
    shown_at_ = now;
    return now + shown_;
}

} // namespace gps
