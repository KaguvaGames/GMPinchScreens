// This device for GML: a thread that hears the network, and the made-up devices of the tests
#include "gps_core.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <random>

namespace gps {

// A made-up network with a clock of its own: the same seed gives the same test on every platform
struct Engine::World {
    struct Packet { double at; int to; Bytes b; };
    struct Finger { int who; double x1, y1, x2, y2, from, to; bool down; };
    std::vector<std::unique_ptr<Node>> others; // device 1 and up; 0 is Engine::node_
    std::vector<double> clock;                 // what their clocks say at 0
    std::vector<bool> cut;
    std::vector<std::string> heard;
    std::vector<Packet> way;
    std::vector<Finger> fingers;
    std::mt19937 dice{12345};
    Bytes last; // of device 1, for test_noise
    double t = 0, loss = 0, delay = 5, jitter = 0;
    double roll() { return dice() / 4294967296.0; }
};

Engine& Engine::get() {
    static Engine* e = new Engine; // never destroyed: its thread may still run while the game ends
    return *e;
}
#define GPS_LOCK std::lock_guard<std::recursive_mutex> lock_(m_)

int Engine::fail(int code, const std::string& why) {
    GPS_LOCK;
    error_ = why;
    return code;
}
std::string Engine::last_error() { GPS_LOCK; return error_; }
double Engine::now() const {
    if (world_) return world_->t + world_->clock[0];
    static const auto zero = std::chrono::steady_clock::now();
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - zero).count();
}
void Engine::listen(std::function<void(const Event&)> f) { GPS_LOCK; listener_ = std::move(f); }
void Engine::transport(std::function<void(const std::string&)> f) { GPS_LOCK; transport_ = std::move(f); }
bool Engine::started() { GPS_LOCK; return node_ != nullptr; }

// ------------------------------------------------------------------------------------------------ the screen

double Engine::per_mm_now() {
    if (own_per_mm_ > 0) return own_per_mm_;
    if (!glass_known_) { glass_ = glass(); glass_known_ = true; }
    if (glass_.long_mm > 0) return std::max(w_, h_) / glass_.long_mm;
    return glass_.per_mm * (window_w_ > 0 && w_ > 0 ? w_ / window_w_ : 1);
}
void Engine::apply() {
    if (!node_) return;
    node_->bezel(bezel_);
    node_->window = window_;
    node_->pinching = pinching_;
    if (!world_ && w_ > 0 && h_ > 0) node_->screen(w_, h_, per_mm_now(), now());
}
int Engine::size(double w, double h, double window_w) {
    if (!(w > 0 && h > 0 && w < 1e6 && h < 1e6) || !(window_w >= 0 && window_w < 1e6)) return fail(InvalidArgument, "width and height are pixels");
    GPS_LOCK;
    error_.clear();
    if (w == w_ && h == h_ && window_w == window_w_) return Ok;
    w_ = w;
    h_ = h;
    window_w_ = window_w;
    glass_known_ = false; // perhaps another monitor
    apply();
    return Ok;
}
int Engine::per_mm(double v) {
    if (v != 0 && !(v >= 0.5 && v <= 200)) return fail(InvalidArgument, "pixels_per_mm is 0.5 to 200, or 0 for the system's");
    GPS_LOCK;
    error_.clear();
    own_per_mm_ = v;
    apply();
    return Ok;
}
int Engine::bezel(double mm) {
    if (!(mm >= 0 && mm <= 100)) return fail(InvalidArgument, "the bezel is 0 to 100 mm");
    GPS_LOCK;
    error_.clear();
    bezel_ = mm;
    apply();
    return Ok;
}
int Engine::window(double ms) {
    if (!(ms >= 50 && ms <= 2000)) return fail(InvalidArgument, "the window is 50 to 2000 ms");
    GPS_LOCK;
    error_.clear();
    window_ = ms;
    apply();
    return Ok;
}
void Engine::pinching(bool on) { GPS_LOCK; pinching_ = on; apply(); }
int Engine::touch(int finger, double x, double y, bool down) {
    if (finger < 0 || finger > 9) return fail(InvalidArgument, "finger is 0 to 9");
    if (!(std::fabs(x) < 1e6 && std::fabs(y) < 1e6)) return fail(InvalidArgument, "x and y are pixels");
    GPS_LOCK;
    error_.clear();
    if (!node_) return fail(NotStarted, "pinch_screens_start first");
    node_->touch(finger, x, y, down, now());
    return Ok;
}
Engine::Info Engine::info() {
    GPS_LOCK;
    if (world_) return {node_->field().screens[0].w * node_->ppm(), node_->field().screens[0].h * node_->ppm(), node_->ppm(), true, "test"};
    const double v = per_mm_now();
    return {w_, h_, v, own_per_mm_ > 0 || glass_.exact, own_per_mm_ > 0 ? "the game" : glass_.source};
}

// ------------------------------------------------------------------------------------------------ start and stop

void Engine::hook(Node& n) {
    n.on_event = [this](const Event& e) {
        if (!listener_) return;
        Event g = e;
        g.position = e.position * node_->ppm();
        listener_(g);
    };
}
int Engine::start(const std::string& game, const std::string& name, int network) {
    if (game.empty() || game.size() > 200) return fail(InvalidArgument, "game is a text of 1 to 200 bytes");
    if (network < Local || network > ThisComputer) return fail(InvalidArgument, "network is a PinchScreensNetwork");
    stop();
    std::unique_ptr<Net> net;
    if (network != Game) {
        int code = Failed;
        std::string why;
        if (network == Local) hold_network(true);
        net = open_net(network == ThisComputer, code, why);
        if (!net) { hold_network(false); return fail(code, why); }
    }
    GPS_LOCK;
    error_.clear();
    network_ = network;
    net_ = std::move(net);
    node_ = std::make_unique<Node>(game, name, new_id());
    hook(*node_);
    node_->on_send = [this](const Bytes& b, bool find) {
        if (net_) net_->send(b, find, now());
        else if (transport_) transport_(to_text(b));
    };
    apply();
#ifndef __EMSCRIPTEN__
    quit_ = false;
    th_ = std::thread([this] { run(); });
#endif
    return Ok;
}
void Engine::run() {
    Bytes b;
    Address from;
    for (;;) {
        Net* net;
        {
            GPS_LOCK;
            if (quit_) return;
            net = net_.get(); // only stop() takes it away, and that waits for this thread
        }
        bool got = false;
        if (net) got = net->receive(b, from, 8);
        else std::this_thread::sleep_for(std::chrono::milliseconds(8));
        GPS_LOCK;
        if (quit_) return;
        for (int i = 0; got && i < 100; ++i) {
            if (node_->receive(b.data(), b.size(), now())) net->known(from, now());
            got = net->receive(b, from, 0);
        }
        node_->tick(now());
    }
}
void Engine::frame() {
    GPS_LOCK;
    if (node_ && !world_) node_->tick(now());
}
void Engine::stop() {
    std::thread t;
    {
        GPS_LOCK;
        if (!node_) return;
        if (!world_) node_->bye(now());
        quit_ = true;
        t = std::move(th_);
    }
    if (t.joinable()) t.join();
    GPS_LOCK;
    const bool real = net_ != nullptr && network_ == Local;
    node_.reset();
    net_.reset();
    world_.reset();
    error_.clear();
    if (real) hold_network(false);
}
int Engine::receive(const std::string& packet) {
    Bytes b;
    if (!from_text(packet, b) || b.empty()) return fail(InvalidArgument, "that is not a packet of this extension");
    GPS_LOCK;
    error_.clear();
    if (!node_) return fail(NotStarted, "pinch_screens_start first");
    if (world_) { // the game carries the packets of the made-up devices too
        if (b.size() > 12) {
            const uint32_t from = b[8] | b[9] << 8 | b[10] << 16 | static_cast<uint32_t>(b[11]) << 24;
            if (from == node_->id()) {
                for (size_t i = 1; i < world_->clock.size(); ++i) world_->way.push_back({world_->t, static_cast<int>(i), b});
                return Ok;
            }
        }
        world_->way.push_back({world_->t, 0, b});
        return Ok;
    }
    node_->receive(b.data(), b.size(), now());
    return Ok;
}

// ------------------------------------------------------------------------------------------------ the field

uint32_t Engine::device() { GPS_LOCK; return node_ ? node_->id() : 0; }
std::vector<Node::Seen> Engine::devices() { GPS_LOCK; return node_ ? node_->seen() : std::vector<Node::Seen>{}; }
Engine::View Engine::view(int i) {
    GPS_LOCK;
    View v;
    const Node* n = i == 0 ? node_.get() : world_ && i > 0 && i < static_cast<int>(world_->clock.size()) ? world_->others[i - 1].get() : nullptr;
    if (!n) return v;
    v.field = n->field();
    v.version = n->version();
    v.me = n->id();
    for (const Screen& s : v.field.screens) v.names[s.id] = n->name_of(s.id);
    return v;
}
double Engine::time() { GPS_LOCK; return node_ ? node_->host_time(now()) : now(); }
int Engine::leave() {
    GPS_LOCK;
    error_.clear();
    if (!node_) return fail(NotStarted, "pinch_screens_start first");
    node_->leave(now());
    return Ok;
}
int Engine::send(const std::string& text, uint32_t to) {
    GPS_LOCK;
    error_.clear();
    if (!node_) return fail(NotStarted, "pinch_screens_start first");
    std::string why;
    const int r = node_->send(text, to, now(), why);
    return r == Ok ? Ok : fail(r, why);
}

// ------------------------------------------------------------------------------------------------ tests

int Engine::test_start(int count, double w, double h, double per_mm) {
    if (count < 1 || count > kOthers) return fail(InvalidArgument, "count is 1 to 15");
    if (!(w > 0 && h > 0 && per_mm > 0 && w < 1e6 && h < 1e6 && per_mm < 1e4)) return fail(InvalidArgument, "width, height and pixels_per_mm are over 0");
    stop();
    GPS_LOCK;
    error_.clear();
    world_ = std::make_unique<World>();
    World& o = *world_;
    for (int i = 0; i <= count; ++i) {
        // numbers in order, so that a test knows which is the lowest. Every clock starts somewhere else
        auto n = std::make_unique<Node>("test", i == 0 ? "This one" : "Device " + std::to_string(i), 1000 + i);
        o.clock.push_back(i * 7777.0);
        o.cut.push_back(false);
        o.heard.emplace_back();
        n->on_send = [this, i](const Bytes& b, bool) {
            World& x = *world_;
            if (i == 1) x.last = b;
            if (x.cut[i]) return;
            if (transport_) { transport_(to_text(b)); return; }
            for (size_t k = 0; k < x.clock.size(); ++k)
                if (static_cast<int>(k) != i && !x.cut[k] && x.roll() >= x.loss) x.way.push_back({x.t + x.delay + x.roll() * x.jitter, static_cast<int>(k), b});
        };
        if (i == 0) { hook(*n); node_ = std::move(n); apply(); }
        else {
            n->on_event = [this, i](const Event& e) { if (e.type == Message) world_->heard[i] += e.text + "\n"; };
            o.others.push_back(std::move(n));
        }
        (i == 0 ? node_ : o.others.back())->screen(w, h, per_mm, o.clock[i]);
    }
    return Ok;
}
#define GPS_TEST(i) GPS_LOCK; error_.clear(); if (!world_) return fail(NotStarted, "pinch_screens_test_start first"); \
    if (i < 0 || i >= static_cast<int>(world_->clock.size())) return fail(InvalidArgument, "there is no such made-up device"); \
    [[maybe_unused]] World& o = *world_; [[maybe_unused]] Node& n = i == 0 ? *node_ : *o.others[i - 1];
int Engine::test_network(double loss, double delay, double jitter, double clocks) {
    if (!(loss >= 0 && loss <= 1 && delay >= 0 && delay < 1e5 && jitter >= 0 && jitter < 1e5 && std::fabs(clocks) < 1e9)) return fail(InvalidArgument, "loss is 0 to 1, the others are ms");
    GPS_TEST(0)
    if (o.t > 0 && clocks != 0) return fail(InvalidArgument, "clocks only before the first pinch_screens_test_advance");
    o.loss = loss;
    o.delay = delay;
    o.jitter = jitter;
    for (size_t i = 0; clocks != 0 && i < o.clock.size(); ++i) o.clock[i] = static_cast<double>(i) * clocks;
    return Ok;
}
int Engine::test_screen(int i, double w, double h, double per_mm) {
    if (!(w > 0 && h > 0 && per_mm > 0 && w < 1e6 && h < 1e6 && per_mm < 1e4)) return fail(InvalidArgument, "width, height and pixels_per_mm are over 0");
    GPS_TEST(i)
    n.screen(w, h, per_mm, o.t + o.clock[i]);
    return Ok;
}
int Engine::test_swipe(int i, double x1, double y1, double x2, double y2, double ms, double wait) {
    for (double v : {x1, y1, x2, y2, ms, wait}) if (!(std::fabs(v) < 1e6)) return fail(InvalidArgument, "that is not a number of pixels or ms");
    if (ms <= 0 || wait < 0) return fail(InvalidArgument, "ms is over 0, wait at least 0");
    GPS_TEST(i)
    o.fingers.push_back({i, x1, y1, x2, y2, o.t + wait, o.t + wait + ms, false});
    return Ok;
}
void Engine::step(double t) {
    World& o = *world_;
    o.t = t;
    for (size_t k = 0; k < o.fingers.size();) {
        World::Finger& f = o.fingers[k];
        Node& n = f.who == 0 ? *node_ : *o.others[f.who - 1];
        const int finger = static_cast<int>(k % 10);
        if (t < f.from) { ++k; continue; }
        const double p = std::min(1.0, (t - f.from) / (f.to - f.from));
        if (t < f.to) {
            n.touch(finger, f.x1 + (f.x2 - f.x1) * p, f.y1 + (f.y2 - f.y1) * p, true, t + o.clock[f.who]);
            f.down = true;
            ++k;
            continue;
        }
        // the fingers of one screen must keep their numbers: the list only shrinks when all have ended
        if (f.down) n.touch(finger, f.x2, f.y2, false, t + o.clock[f.who]);
        f.down = false;
        bool all = true;
        for (const World::Finger& g : o.fingers) if (t < g.to || g.down) all = false;
        if (all) { o.fingers.clear(); break; }
        ++k;
    }
    for (size_t k = 0; k < o.way.size();) {
        if (o.way[k].at > t) { ++k; continue; }
        const World::Packet p = std::move(o.way[k]);
        o.way.erase(o.way.begin() + static_cast<long>(k));
        if (!o.cut[p.to]) (p.to == 0 ? *node_ : *o.others[p.to - 1]).receive(p.b.data(), p.b.size(), t + o.clock[p.to]);
    }
    for (size_t i = 0; i < o.clock.size(); ++i) (i == 0 ? *node_ : *o.others[i - 1]).tick(t + o.clock[i]);
}
int Engine::test_advance(double ms) {
    if (!(ms > 0 && ms <= 600000)) return fail(InvalidArgument, "ms is up to 600000");
    GPS_TEST(0)
    const double end = o.t + ms;
    while (o.t < end) step(std::min(end, o.t + 8)); // as the real thread does
    return Ok;
}
uint32_t Engine::test_device(int i) { return view(i).me; }
double Engine::test_time(int i) {
    GPS_TEST(i)
    return n.host_time(o.t + o.clock[i]);
}
int Engine::test_do(int i, int what) {
    if (what < 0 || what > 2) return fail(InvalidArgument, "what is 0, 1 or 2");
    GPS_TEST(i)
    if (what == 0) n.leave(o.t + o.clock[i]);
    else o.cut[i] = what == 1;
    return Ok;
}
int Engine::test_send(int i, const std::string& text, uint32_t to) {
    GPS_TEST(i)
    std::string why;
    const int r = n.send(text, to, o.t + o.clock[i], why);
    return r == Ok ? Ok : fail(r, why);
}
std::string Engine::test_heard(int i) {
    GPS_LOCK;
    return world_ && i > 0 && i < static_cast<int>(world_->heard.size()) ? world_->heard[i] : "";
}
int Engine::test_noise(int count) {
    if (count < 0 || count > 1000000) return fail(InvalidArgument, "count is up to 1000000");
    GPS_TEST(0)
    // the last packet of device 1, damaged at random places or cut off, and plain nonsense
    const Bytes& real = o.last;
    for (int k = 0; k < count; ++k) {
        Bytes b = real;
        if (b.size() < 20 || k % 4 == 0) {
            b.resize(o.dice() % 300);
            for (uint8_t& c : b) c = static_cast<uint8_t>(o.dice());
        } else if (k % 4 == 1) b.resize(o.dice() % b.size());
        else for (unsigned j = 0, m = 1 + o.dice() % 6; j < m; ++j) b[12 + o.dice() % (b.size() - 12)] = static_cast<uint8_t>(o.dice());
        if (k % 8 < 4) { b.resize(b.size() > 4 ? b.size() - 4 : 0); seal(b); } // these pass the checksum, and must do no harm either
        node_->receive(b.data(), b.size(), o.t + o.clock[0]);
    }
    return Ok;
}

} // namespace gps
