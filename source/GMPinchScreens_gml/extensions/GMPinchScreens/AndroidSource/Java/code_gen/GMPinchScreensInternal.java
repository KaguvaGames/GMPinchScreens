package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMPinchScreensBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMPinchScreensInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMPinchScreens_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMPinchScreens_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__pinch_screens_get_version()
    {
        return __EXT_JNI__pinch_screens_get_version();
    }
    public String __EXT_NATIVE__pinch_screens_last_error()
    {
        return __EXT_JNI__pinch_screens_last_error();
    }
    public double __EXT_NATIVE__pinch_screens_start(String game, String name, double network)
    {
        return __EXT_JNI__pinch_screens_start(game, name, network);
    }
    public double __EXT_NATIVE__pinch_screens_stop()
    {
        return __EXT_JNI__pinch_screens_stop();
    }
    public double __EXT_NATIVE__pinch_screens_is_started()
    {
        return __EXT_JNI__pinch_screens_is_started();
    }
    public double __EXT_NATIVE__pinch_screens_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__pinch_screens_set_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__pinch_screens_clear_callback()
    {
        return __EXT_JNI__pinch_screens_clear_callback();
    }
    public double __EXT_NATIVE__pinch_screens_get_device()
    {
        return __EXT_JNI__pinch_screens_get_device();
    }
    public double __EXT_NATIVE__pinch_screens_get_devices(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__pinch_screens_get_devices(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__pinch_screens_get_screen(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__pinch_screens_get_screen(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__pinch_screens_set_size(double width, double height, double window_width)
    {
        return __EXT_JNI__pinch_screens_set_size(width, height, window_width);
    }
    public double __EXT_NATIVE__pinch_screens_set_pixels_per_mm(double pixels_per_mm)
    {
        return __EXT_JNI__pinch_screens_set_pixels_per_mm(pixels_per_mm);
    }
    public double __EXT_NATIVE__pinch_screens_set_bezel(double mm)
    {
        return __EXT_JNI__pinch_screens_set_bezel(mm);
    }
    public double __EXT_NATIVE__pinch_screens_touch(double finger, double x, double y, double down)
    {
        return __EXT_JNI__pinch_screens_touch(finger, x, y, down);
    }
    public double __EXT_NATIVE__pinch_screens_set_pinching(double on)
    {
        return __EXT_JNI__pinch_screens_set_pinching(on);
    }
    public double __EXT_NATIVE__pinch_screens_set_window(double ms)
    {
        return __EXT_JNI__pinch_screens_set_window(ms);
    }
    public double __EXT_NATIVE__pinch_screens_get_field(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__pinch_screens_get_field(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__pinch_screens_get_count()
    {
        return __EXT_JNI__pinch_screens_get_count();
    }
    public double __EXT_NATIVE__pinch_screens_is_host()
    {
        return __EXT_JNI__pinch_screens_is_host();
    }
    public double __EXT_NATIVE__pinch_screens_get_time()
    {
        return __EXT_JNI__pinch_screens_get_time();
    }
    public double __EXT_NATIVE__pinch_screens_leave()
    {
        return __EXT_JNI__pinch_screens_leave();
    }
    public double __EXT_NATIVE__pinch_screens_send(String text, double device)
    {
        return __EXT_JNI__pinch_screens_send(text, device);
    }
    public double __EXT_NATIVE__pinch_screens_set_transport(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__pinch_screens_set_transport(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__pinch_screens_clear_transport()
    {
        return __EXT_JNI__pinch_screens_clear_transport();
    }
    public double __EXT_NATIVE__pinch_screens_receive(String packet)
    {
        return __EXT_JNI__pinch_screens_receive(packet);
    }
    public double __EXT_NATIVE__pinch_screens_test_start(double count, double width, double height, double pixels_per_mm)
    {
        return __EXT_JNI__pinch_screens_test_start(count, width, height, pixels_per_mm);
    }
    public double __EXT_NATIVE__pinch_screens_test_network(double loss, double delay, double jitter, double clocks)
    {
        return __EXT_JNI__pinch_screens_test_network(loss, delay, jitter, clocks);
    }
    public double __EXT_NATIVE__pinch_screens_test_screen(double index, double width, double height, double pixels_per_mm)
    {
        return __EXT_JNI__pinch_screens_test_screen(index, width, height, pixels_per_mm);
    }
    public double __EXT_NATIVE__pinch_screens_test_swipe(double index, double x1, double y1, double x2, double y2, double ms, double wait)
    {
        return __EXT_JNI__pinch_screens_test_swipe(index, x1, y1, x2, y2, ms, wait);
    }
    public double __EXT_NATIVE__pinch_screens_test_advance(double ms)
    {
        return __EXT_JNI__pinch_screens_test_advance(ms);
    }
    public double __EXT_NATIVE__pinch_screens_test_get_field(double index, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__pinch_screens_test_get_field(index, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__pinch_screens_test_get_device(double index)
    {
        return __EXT_JNI__pinch_screens_test_get_device(index);
    }
    public double __EXT_NATIVE__pinch_screens_test_get_time(double index)
    {
        return __EXT_JNI__pinch_screens_test_get_time(index);
    }
    public double __EXT_NATIVE__pinch_screens_test_do(double index, double what)
    {
        return __EXT_JNI__pinch_screens_test_do(index, what);
    }
    public double __EXT_NATIVE__pinch_screens_test_send(double index, String text, double device)
    {
        return __EXT_JNI__pinch_screens_test_send(index, text, device);
    }
    public String __EXT_NATIVE__pinch_screens_test_heard(double index)
    {
        return __EXT_JNI__pinch_screens_test_heard(index);
    }
    public double __EXT_NATIVE__pinch_screens_test_noise(double count)
    {
        return __EXT_JNI__pinch_screens_test_noise(count);
    }
}