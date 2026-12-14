// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMPinchScreens_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT char* __EXT_NATIVE__pinch_screens_get_version();
GMEXPORT char* __EXT_NATIVE__pinch_screens_last_error();
GMEXPORT double __EXT_NATIVE__pinch_screens_start(char* game, char* name, double network);
GMEXPORT double __EXT_NATIVE__pinch_screens_stop();
GMEXPORT double __EXT_NATIVE__pinch_screens_is_started();
GMEXPORT double __EXT_NATIVE__pinch_screens_set_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__pinch_screens_clear_callback();
GMEXPORT double __EXT_NATIVE__pinch_screens_get_device();
GMEXPORT double __EXT_NATIVE__pinch_screens_get_devices(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__pinch_screens_get_screen(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__pinch_screens_set_size(double width, double height, double window_width);
GMEXPORT double __EXT_NATIVE__pinch_screens_set_pixels_per_mm(double pixels_per_mm);
GMEXPORT double __EXT_NATIVE__pinch_screens_set_bezel(double mm);
GMEXPORT double __EXT_NATIVE__pinch_screens_touch(double finger, double x, double y, double down);
GMEXPORT double __EXT_NATIVE__pinch_screens_set_pinching(double on);
GMEXPORT double __EXT_NATIVE__pinch_screens_set_window(double ms);
GMEXPORT double __EXT_NATIVE__pinch_screens_get_field(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__pinch_screens_get_count();
GMEXPORT double __EXT_NATIVE__pinch_screens_is_host();
GMEXPORT double __EXT_NATIVE__pinch_screens_get_time();
GMEXPORT double __EXT_NATIVE__pinch_screens_leave();
GMEXPORT double __EXT_NATIVE__pinch_screens_send(char* text, double device);
GMEXPORT double __EXT_NATIVE__pinch_screens_set_transport(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__pinch_screens_clear_transport();
GMEXPORT double __EXT_NATIVE__pinch_screens_receive(char* packet);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_start(double count, double width, double height, double pixels_per_mm);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_network(double loss, double delay, double jitter, double clocks);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_screen(double index, double width, double height, double pixels_per_mm);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_swipe(double index, double x1, double y1, double x2, double y2, double ms, double wait);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_advance(double ms);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_get_field(double index, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_get_device(double index);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_get_time(double index);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_do(double index, double what);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_send(double index, char* text, double device);
GMEXPORT char* __EXT_NATIVE__pinch_screens_test_heard(double index);
GMEXPORT double __EXT_NATIVE__pinch_screens_test_noise(double count);

