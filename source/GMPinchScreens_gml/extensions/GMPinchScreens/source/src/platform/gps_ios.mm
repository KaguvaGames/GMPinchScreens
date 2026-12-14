#include "../core/gps_core.h"
#import <UIKit/UIKit.h>

namespace gps {
void hold_network(bool) {}
// Apple tells the pixels but not their size. All iPhones and iPads since 2014 have one of a few
Glass glass() {
    __block Glass g;
    dispatch_block_t look = ^{
        UIScreen* s = UIScreen.mainScreen;
        const CGSize p = s.nativeBounds.size;
        const int w = (int)MIN(p.width, p.height), h = (int)MAX(p.width, p.height);
        double ppi = 0;
        if (UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad) ppi = w == 1488 ? 326 : 264;
        else if (h == 1334 || h == 1136 || h == 1792) ppi = 326;                                   // SE, 8, XR, 11
        else if (h == 1920 || h == 2208) ppi = 401;                                                // Plus
        else if (h == 2340) ppi = 476;                                                             // mini
        else if (h == 2436 || h == 2688) ppi = 458;                                                // X, XS, 11 Pro
        else if (s.nativeScale >= 2.9) ppi = 460;                                                  // 12 to 17, Air
        const bool known = ppi > 0 && w != 1536; // an iPad of 1536 pixels can be a mini too
        if (ppi == 0) ppi = s.nativeScale >= 2.5 ? 460 : 326;
        g.long_mm = h / ppi * 25.4;
        g.exact = known;
        g.source = known ? "model" : "guess: a usual one";
#if TARGET_OS_SIMULATOR
        g.exact = false;
#endif
    };
    if (NSThread.isMainThread) look();
    else dispatch_sync(dispatch_get_main_queue(), look);
    return g;
}
} // namespace gps
