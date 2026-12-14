// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMPinchScreensInternal_native.h"
#include "GMPinchScreensInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMPinchScreens_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT char* __EXT_NATIVE__pinch_screens_get_version()
{
    static std::string __result;
    __result = pinch_screens_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__pinch_screens_last_error()
{
    static std::string __result;
    __result = pinch_screens_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__pinch_screens_start(char* game, char* name, double network)
{
    auto&& __result = pinch_screens_start(game, name, static_cast<std::int32_t>(network));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_stop()
{
    pinch_screens_stop();
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_is_started()
{
    auto&& __result = pinch_screens_is_started();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    pinch_screens_set_callback(callback);
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_clear_callback()
{
    pinch_screens_clear_callback();
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_get_device()
{
    auto&& __result = pinch_screens_get_device();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_get_devices(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = pinch_screens_get_devices();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct PinchScreensDevice[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_get_screen(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = pinch_screens_get_screen();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct PinchScreensInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_size(double width, double height, double window_width)
{
    auto&& __result = pinch_screens_set_size(static_cast<double>(width), static_cast<double>(height), static_cast<double>(window_width));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_pixels_per_mm(double pixels_per_mm)
{
    auto&& __result = pinch_screens_set_pixels_per_mm(static_cast<double>(pixels_per_mm));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_bezel(double mm)
{
    auto&& __result = pinch_screens_set_bezel(static_cast<double>(mm));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_touch(double finger, double x, double y, double down)
{
    auto&& __result = pinch_screens_touch(static_cast<std::int32_t>(finger), static_cast<double>(x), static_cast<double>(y), static_cast<bool>(down));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_pinching(double on)
{
    pinch_screens_set_pinching(static_cast<bool>(on));
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_window(double ms)
{
    auto&& __result = pinch_screens_set_window(static_cast<double>(ms));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_get_field(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = pinch_screens_get_field();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct PinchScreensField
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_get_count()
{
    auto&& __result = pinch_screens_get_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_is_host()
{
    auto&& __result = pinch_screens_is_host();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_get_time()
{
    auto&& __result = pinch_screens_get_time();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_leave()
{
    auto&& __result = pinch_screens_leave();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_send(char* text, double device)
{
    auto&& __result = pinch_screens_send(text, static_cast<std::int32_t>(device));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_set_transport(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    pinch_screens_set_transport(callback);
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_clear_transport()
{
    pinch_screens_clear_transport();
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_receive(char* packet)
{
    auto&& __result = pinch_screens_receive(packet);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_start(double count, double width, double height, double pixels_per_mm)
{
    auto&& __result = pinch_screens_test_start(static_cast<std::int32_t>(count), static_cast<double>(width), static_cast<double>(height), static_cast<double>(pixels_per_mm));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_network(double loss, double delay, double jitter, double clocks)
{
    auto&& __result = pinch_screens_test_network(static_cast<double>(loss), static_cast<double>(delay), static_cast<double>(jitter), static_cast<double>(clocks));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_screen(double index, double width, double height, double pixels_per_mm)
{
    auto&& __result = pinch_screens_test_screen(static_cast<std::int32_t>(index), static_cast<double>(width), static_cast<double>(height), static_cast<double>(pixels_per_mm));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_swipe(double index, double x1, double y1, double x2, double y2, double ms, double wait)
{
    auto&& __result = pinch_screens_test_swipe(static_cast<std::int32_t>(index), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(ms), static_cast<double>(wait));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_advance(double ms)
{
    auto&& __result = pinch_screens_test_advance(static_cast<double>(ms));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_get_field(double index, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = pinch_screens_test_get_field(static_cast<std::int32_t>(index));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct PinchScreensField
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_get_device(double index)
{
    auto&& __result = pinch_screens_test_get_device(static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_get_time(double index)
{
    auto&& __result = pinch_screens_test_get_time(static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_do(double index, double what)
{
    auto&& __result = pinch_screens_test_do(static_cast<std::int32_t>(index), static_cast<std::int32_t>(what));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_send(double index, char* text, double device)
{
    auto&& __result = pinch_screens_test_send(static_cast<std::int32_t>(index), text, static_cast<std::int32_t>(device));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__pinch_screens_test_heard(double index)
{
    static std::string __result;
    __result = pinch_screens_test_heard(static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__pinch_screens_test_noise(double count)
{
    auto&& __result = pinch_screens_test_noise(static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

