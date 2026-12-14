package com.gamemaker.GMPinchScreens;

import android.app.Activity;
import android.content.Context;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.util.DisplayMetrics;
import android.util.Log;

/** How large the glass is, and the lock that lets Wi-Fi hear calls to the whole network. */
public final class GMPinchScreensPhone {
    private static Activity activity;
    private static WifiManager.MulticastLock lock;

    static native void nativeInit();

    private GMPinchScreensPhone() { }

    public static void attach(Activity a) {
        activity = a;
        nativeInit();
    }

    /** The long side of everything the game covers, in mm. Less than 0: only a guess. 0: not known */
    @SuppressWarnings("deprecation")
    public static double longSide() {
        if (activity == null) return 0;
        DisplayMetrics all = new DisplayMetrics();
        activity.getWindowManager().getDefaultDisplay().getRealMetrics(all);
        int w = all.widthPixels, h = all.heightPixels;
        if (Build.VERSION.SDK_INT >= 24 && activity.isInMultiWindowMode()) {
            DisplayMetrics m = new DisplayMetrics();
            activity.getWindowManager().getDefaultDisplay().getMetrics(m);
            w = m.widthPixels;
            h = m.heightPixels;
        }
        final double dpi = (all.xdpi + all.ydpi) / 2;
        // a few phones tell nonsense here. The density of their pictures is never that far away
        final boolean sure = dpi > 100 && dpi < 1200 && Math.abs(all.xdpi - all.ydpi) < dpi * 0.1 && dpi / all.densityDpi > 0.6 && dpi / all.densityDpi < 1.6;
        return sure ? Math.max(w, h) / dpi * 25.4 : -Math.max(w, h) / (double) all.densityDpi * 25.4;
    }

    public static synchronized void hold(boolean yes) {
        try {
            if (yes && lock == null && activity != null) {
                WifiManager w = (WifiManager) activity.getApplicationContext().getSystemService(Context.WIFI_SERVICE);
                if (w == null) return;
                lock = w.createMulticastLock("GMPinchScreens");
                lock.setReferenceCounted(false);
                lock.acquire();
            } else if (!yes && lock != null) {
                lock.release();
                lock = null;
            }
        } catch (RuntimeException e) {
            Log.w("yoyo", "GMPinchScreens: no multicast lock: " + e);
        }
    }
}
