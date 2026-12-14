// Browsers: tools/web/browser.js measures the canvas. The game carries the packets
#include "../core/gps_core.h"
#include <emscripten/emscripten.h>

extern "C" {
__attribute__((import_module("env"), import_name("gps_js_long_mm"))) double gps_js_long_mm();
EMSCRIPTEN_KEEPALIVE void gps_web_frame() { gps::Engine::get().frame(); }
}
namespace gps {
void hold_network(bool) {}
Glass glass() {
    const double mm = gps_js_long_mm();
    return {0, mm > 0 ? mm : 150, false, "guess: browser"};
}
} // namespace gps
