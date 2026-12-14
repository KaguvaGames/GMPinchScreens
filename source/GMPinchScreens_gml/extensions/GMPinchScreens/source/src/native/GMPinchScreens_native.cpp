// GMPinchScreens extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMPinchScreens_native.h"
#include "gps_core.h"

using gps::Engine;

namespace {
gm_structs::PinchScreensField field(int index) {
    const Engine::View v = Engine::get().view(index);
    gm_structs::PinchScreensField f{};
    f.width = v.field.w;
    f.height = v.field.h;
    f.host = static_cast<std::int32_t>(v.field.host);
    f.version = v.version;
    for (const gps::Screen& s : v.field.screens) {
        gm_structs::PinchScreensScreen g{};
        g.device = static_cast<std::int32_t>(s.id);
        const auto n = v.names.find(s.id);
        g.name = n == v.names.end() ? "" : n->second;
        g.is_me = s.id == v.me;
        g.is_host = s.id == v.field.host;
        g.x = s.x;
        g.y = s.y;
        g.width = s.w;
        g.height = s.h;
        g.angle = s.turn * 90;
        for (std::uint32_t b : s.beside) g.beside.push_back(static_cast<std::int32_t>(b));
        f.screens.push_back(std::move(g));
    }
    return f;
}
} // namespace

std::string pinch_screens_get_version() { return "1.0.0"; }
std::string pinch_screens_last_error() { return Engine::get().last_error(); }
std::int32_t pinch_screens_start(std::string_view game, std::string_view name, std::int32_t network) { return Engine::get().start(std::string(game), std::string(name), network); }
void pinch_screens_stop() { Engine::get().stop(); }
bool pinch_screens_is_started() { return Engine::get().started(); }
void pinch_screens_set_callback(const gm::wire::GMFunction& callback) {
    Engine::get().listen([cb = callback](const gps::Event& e) {
        gm_structs::PinchScreensEvent g{};
        g.type = static_cast<gm_enums::PinchScreensEventType>(e.type);
        g.device = static_cast<std::int32_t>(e.device);
        g.edge = e.edge;
        g.position = e.position;
        g.reason = static_cast<gm_enums::PinchScreensReason>(e.reason);
        g.text = e.text;
        cb.call(g);
    });
}
void pinch_screens_clear_callback() { Engine::get().listen(nullptr); }
std::int32_t pinch_screens_get_device() { return static_cast<std::int32_t>(Engine::get().device()); }
std::vector<gm_structs::PinchScreensDevice> pinch_screens_get_devices() {
    std::vector<gm_structs::PinchScreensDevice> v;
    for (const gps::Node::Seen& s : Engine::get().devices()) {
        gm_structs::PinchScreensDevice d{};
        d.device = static_cast<std::int32_t>(s.id);
        d.name = s.name;
        d.joined = s.joined;
        d.ping = s.ping;
        d.clock = s.clock;
        v.push_back(std::move(d));
    }
    return v;
}

gm_structs::PinchScreensInfo pinch_screens_get_screen() {
    const Engine::Info i = Engine::get().info();
    gm_structs::PinchScreensInfo g{};
    g.width = i.w;
    g.height = i.h;
    g.pixels_per_mm = i.per_mm;
    g.exact = i.exact;
    g.source = i.source;
    return g;
}
std::int32_t pinch_screens_set_size(double width, double height, double window_width) { return Engine::get().size(width, height, window_width); }
std::int32_t pinch_screens_set_pixels_per_mm(double pixels_per_mm) { return Engine::get().per_mm(pixels_per_mm); }
std::int32_t pinch_screens_set_bezel(double mm) { return Engine::get().bezel(mm); }
std::int32_t pinch_screens_touch(std::int32_t finger, double x, double y, bool down) { return Engine::get().touch(finger, x, y, down); }
void pinch_screens_set_pinching(bool on) { Engine::get().pinching(on); }
std::int32_t pinch_screens_set_window(double ms) { return Engine::get().window(ms); }

gm_structs::PinchScreensField pinch_screens_get_field() { return field(0); }
std::int32_t pinch_screens_get_count() { return std::max<std::int32_t>(1, static_cast<std::int32_t>(Engine::get().view().field.screens.size())); }
bool pinch_screens_is_host() {
    const Engine::View v = Engine::get().view();
    return v.me == v.field.host;
}
double pinch_screens_get_time() { return Engine::get().time(); }
std::int32_t pinch_screens_leave() { return Engine::get().leave(); }
std::int32_t pinch_screens_send(std::string_view text, std::int32_t device) { return Engine::get().send(std::string(text), static_cast<std::uint32_t>(device)); }
void pinch_screens_set_transport(const gm::wire::GMFunction& callback) {
    Engine::get().transport([cb = callback](const std::string& packet) { cb.call(packet); });
}
void pinch_screens_clear_transport() { Engine::get().transport(nullptr); }
std::int32_t pinch_screens_receive(std::string_view packet) { return Engine::get().receive(std::string(packet)); }

std::int32_t pinch_screens_test_start(std::int32_t count, double width, double height, double pixels_per_mm) { return Engine::get().test_start(count, width, height, pixels_per_mm); }
std::int32_t pinch_screens_test_network(double loss, double delay, double jitter, double clocks) { return Engine::get().test_network(loss, delay, jitter, clocks); }
std::int32_t pinch_screens_test_screen(std::int32_t index, double width, double height, double pixels_per_mm) { return Engine::get().test_screen(index, width, height, pixels_per_mm); }
std::int32_t pinch_screens_test_swipe(std::int32_t index, double x1, double y1, double x2, double y2, double ms, double wait) {
    return Engine::get().test_swipe(index, x1, y1, x2, y2, ms, wait);
}
std::int32_t pinch_screens_test_advance(double ms) { return Engine::get().test_advance(ms); }
gm_structs::PinchScreensField pinch_screens_test_get_field(std::int32_t index) { return field(index); }
std::int32_t pinch_screens_test_get_device(std::int32_t index) { return static_cast<std::int32_t>(Engine::get().test_device(index)); }
double pinch_screens_test_get_time(std::int32_t index) { return Engine::get().test_time(index); }
std::int32_t pinch_screens_test_do(std::int32_t index, std::int32_t what) { return Engine::get().test_do(index, what); }
std::int32_t pinch_screens_test_send(std::int32_t index, std::string_view text, std::int32_t device) {
    return Engine::get().test_send(index, std::string(text), static_cast<std::uint32_t>(device));
}
std::string pinch_screens_test_heard(std::int32_t index) { return Engine::get().test_heard(index); }
std::int32_t pinch_screens_test_noise(std::int32_t count) { return Engine::get().test_noise(count); }
