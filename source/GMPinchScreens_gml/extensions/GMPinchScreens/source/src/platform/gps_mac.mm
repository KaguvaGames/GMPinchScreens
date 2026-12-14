#include "../core/gps_core.h"
#import <CoreGraphics/CoreGraphics.h>

namespace gps {
void hold_network(bool) {}
Glass glass() {
    const CGDirectDisplayID d = CGMainDisplayID();
    const CGSize mm = CGDisplayScreenSize(d);
    const double w = CGDisplayBounds(d).size.width; // the same points as a window's
    if (mm.width >= 50 && w / mm.width > 1 && w / mm.width < 40) return {w / mm.width, 0, true, "monitor"};
    return {110 / 25.4, 0, false, "guess: 110 dpi"};
}
} // namespace gps
