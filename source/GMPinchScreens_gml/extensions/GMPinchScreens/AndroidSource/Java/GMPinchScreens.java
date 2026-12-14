package ${YYAndroidPackageName};

import com.gamemaker.GMPinchScreens.GMPinchScreensPhone;

public final class GMPinchScreens extends GMPinchScreensInternal {
    public GMPinchScreens() {
        __EXT_NATIVE__pinch_screens_get_version(); // loads the library
        GMPinchScreensPhone.attach(RunnerActivity.CurrentActivity);
    }
}
