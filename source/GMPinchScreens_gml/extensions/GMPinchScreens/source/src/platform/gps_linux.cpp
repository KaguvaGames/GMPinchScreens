#include "../core/gps_core.h"
#include <cstdio>
#include <glob.h>

namespace gps {
void hold_network(bool) {}
// The monitor's description (EDID): its size in cm or mm, and the pixels of its best mode
Glass glass() {
    glob_t g{};
    Glass r{96 / 25.4, 0, false, "guess: 96 dpi"};
    if (glob("/sys/class/drm/card*-*/edid", 0, nullptr, &g) == 0)
        for (size_t i = 0; i < g.gl_pathc && !r.exact; ++i) {
            uint8_t e[128];
            FILE* f = std::fopen(g.gl_pathv[i], "rb");
            if (!f) continue;
            const size_t n = std::fread(e, 1, sizeof e, f);
            std::fclose(f);
            if (n < 128) continue;
            const uint8_t* d = e + 54; // the first timing: the native mode
            const double w = d[2] | (d[4] & 0xF0) << 4, mm = d[12] | (d[14] & 0xF0) << 4;
            if (w >= 320 && mm >= 50 && w / mm > 1 && w / mm < 40) r = {w / mm, 0, true, "monitor"};
        }
    globfree(&g);
    return r;
}
} // namespace gps
