package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMPinchScreensBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMPinchScreens");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMPinchScreens_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__pinch_screens_get_version();
    public static native String __EXT_JNI__pinch_screens_last_error();
    public static native double __EXT_JNI__pinch_screens_start(String game, String name, double network);
    public static native double __EXT_JNI__pinch_screens_stop();
    public static native double __EXT_JNI__pinch_screens_is_started();
    public static native double __EXT_JNI__pinch_screens_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__pinch_screens_clear_callback();
    public static native double __EXT_JNI__pinch_screens_get_device();
    public static native double __EXT_JNI__pinch_screens_get_devices(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__pinch_screens_get_screen(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__pinch_screens_set_size(double width, double height, double window_width);
    public static native double __EXT_JNI__pinch_screens_set_pixels_per_mm(double pixels_per_mm);
    public static native double __EXT_JNI__pinch_screens_set_bezel(double mm);
    public static native double __EXT_JNI__pinch_screens_touch(double finger, double x, double y, double down);
    public static native double __EXT_JNI__pinch_screens_set_pinching(double on);
    public static native double __EXT_JNI__pinch_screens_set_window(double ms);
    public static native double __EXT_JNI__pinch_screens_get_field(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__pinch_screens_get_count();
    public static native double __EXT_JNI__pinch_screens_is_host();
    public static native double __EXT_JNI__pinch_screens_get_time();
    public static native double __EXT_JNI__pinch_screens_leave();
    public static native double __EXT_JNI__pinch_screens_send(String text, double device);
    public static native double __EXT_JNI__pinch_screens_set_transport(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__pinch_screens_clear_transport();
    public static native double __EXT_JNI__pinch_screens_receive(String packet);
    public static native double __EXT_JNI__pinch_screens_test_start(double count, double width, double height, double pixels_per_mm);
    public static native double __EXT_JNI__pinch_screens_test_network(double loss, double delay, double jitter, double clocks);
    public static native double __EXT_JNI__pinch_screens_test_screen(double index, double width, double height, double pixels_per_mm);
    public static native double __EXT_JNI__pinch_screens_test_swipe(double index, double x1, double y1, double x2, double y2, double ms, double wait);
    public static native double __EXT_JNI__pinch_screens_test_advance(double ms);
    public static native double __EXT_JNI__pinch_screens_test_get_field(double index, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__pinch_screens_test_get_device(double index);
    public static native double __EXT_JNI__pinch_screens_test_get_time(double index);
    public static native double __EXT_JNI__pinch_screens_test_do(double index, double what);
    public static native double __EXT_JNI__pinch_screens_test_send(double index, String text, double device);
    public static native String __EXT_JNI__pinch_screens_test_heard(double index);
    public static native double __EXT_JNI__pinch_screens_test_noise(double count);
}