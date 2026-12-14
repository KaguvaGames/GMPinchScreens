#include "../core/gps_core.h"
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <shellscalingapi.h>

namespace gps {
void hold_network(bool) {}
// The monitor's own size from its description (EDID), as Windows passes it on
Glass glass() {
    HWND w = GetForegroundWindow();
    DWORD p = 0;
    if (w) GetWindowThreadProcessId(w, &p);
    HMONITOR m = p == GetCurrentProcessId() ? MonitorFromWindow(w, MONITOR_DEFAULTTOPRIMARY) : MonitorFromPoint({0, 0}, MONITOR_DEFAULTTOPRIMARY);
    UINT x = 0, y = 0;
    if (GetDpiForMonitor(m, MDT_RAW_DPI, &x, &y) == S_OK && x >= 40 && x <= 800) return {x / 25.4, 0, true, "monitor"};
    return {96 / 25.4, 0, false, "guess: 96 dpi"};
}
} // namespace gps
