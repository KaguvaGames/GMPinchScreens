// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMPinchScreensInternal : NSObject
- (char*)__EXT_NATIVE__pinch_screens_get_version;
- (char*)__EXT_NATIVE__pinch_screens_last_error;
- (double)__EXT_NATIVE__pinch_screens_start:(char*)game arg1:(char*)name arg2:(double)network;
- (double)__EXT_NATIVE__pinch_screens_stop;
- (double)__EXT_NATIVE__pinch_screens_is_started;
- (double)__EXT_NATIVE__pinch_screens_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__pinch_screens_clear_callback;
- (double)__EXT_NATIVE__pinch_screens_get_device;
- (double)__EXT_NATIVE__pinch_screens_get_devices:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__pinch_screens_get_screen:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__pinch_screens_set_size:(double)width arg1:(double)height arg2:(double)window_width;
- (double)__EXT_NATIVE__pinch_screens_set_pixels_per_mm:(double)pixels_per_mm;
- (double)__EXT_NATIVE__pinch_screens_set_bezel:(double)mm;
- (double)__EXT_NATIVE__pinch_screens_touch:(double)finger arg1:(double)x arg2:(double)y arg3:(double)down;
- (double)__EXT_NATIVE__pinch_screens_set_pinching:(double)on;
- (double)__EXT_NATIVE__pinch_screens_set_window:(double)ms;
- (double)__EXT_NATIVE__pinch_screens_get_field:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__pinch_screens_get_count;
- (double)__EXT_NATIVE__pinch_screens_is_host;
- (double)__EXT_NATIVE__pinch_screens_get_time;
- (double)__EXT_NATIVE__pinch_screens_leave;
- (double)__EXT_NATIVE__pinch_screens_send:(char*)text arg1:(double)device;
- (double)__EXT_NATIVE__pinch_screens_set_transport:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__pinch_screens_clear_transport;
- (double)__EXT_NATIVE__pinch_screens_receive:(char*)packet;
- (double)__EXT_NATIVE__pinch_screens_test_start:(double)count arg1:(double)width arg2:(double)height arg3:(double)pixels_per_mm;
- (double)__EXT_NATIVE__pinch_screens_test_network:(double)loss arg1:(double)delay arg2:(double)jitter arg3:(double)clocks;
- (double)__EXT_NATIVE__pinch_screens_test_screen:(double)index arg1:(double)width arg2:(double)height arg3:(double)pixels_per_mm;
- (double)__EXT_NATIVE__pinch_screens_test_swipe:(double)index arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2 arg5:(double)ms arg6:(double)wait;
- (double)__EXT_NATIVE__pinch_screens_test_advance:(double)ms;
- (double)__EXT_NATIVE__pinch_screens_test_get_field:(double)index arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__pinch_screens_test_get_device:(double)index;
- (double)__EXT_NATIVE__pinch_screens_test_get_time:(double)index;
- (double)__EXT_NATIVE__pinch_screens_test_do:(double)index arg1:(double)what;
- (double)__EXT_NATIVE__pinch_screens_test_send:(double)index arg1:(char*)text arg2:(double)device;
- (char*)__EXT_NATIVE__pinch_screens_test_heard:(double)index;
- (double)__EXT_NATIVE__pinch_screens_test_noise:(double)count;
- (double)__EXT_NATIVE__GMPinchScreens_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end

