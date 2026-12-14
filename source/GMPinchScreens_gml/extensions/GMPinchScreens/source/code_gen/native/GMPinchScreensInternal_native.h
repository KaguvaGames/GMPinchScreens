// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class PinchScreensError : std::int32_t
    {
        Ok = 0,
        NotSupported = -1,
        InvalidArgument = -2,
        NotStarted = -3,
        Failed = -4
    };

    enum class PinchScreensNetwork : std::int32_t
    {
        Local = 0,
        Game = 1,
        ThisComputer = 2
    };

    enum class PinchScreensEventType : std::int32_t
    {
        DeviceFound = 0,
        DeviceLost = 1,
        Swipe = 2,
        Joined = 3,
        Parted = 4,
        Refused = 5,
        Message = 6
    };

    enum class PinchScreensReason : std::int32_t
    {
        None = 0,
        NoPartner = 1,
        NotAlike = 2,
        Ambiguous = 3,
        NoAnswer = 4
    };

    enum class PinchScreensEdge : std::int32_t
    {
        Right = 0,
        Top = 1,
        Left = 2,
        Bottom = 3
    };

}


namespace gm_structs
{
    struct PinchScreensEvent;
    struct PinchScreensScreen;
    struct PinchScreensDevice;
    struct PinchScreensInfo;
    struct PinchScreensField;

    struct PinchScreensEvent
    {
        gm_enums::PinchScreensEventType type;
        std::int32_t device;
        std::int32_t edge;
        double position;
        gm_enums::PinchScreensReason reason;
        std::string text;
    };

    struct PinchScreensScreen
    {
        std::int32_t device;
        std::string name;
        bool is_me;
        bool is_host;
        double x;
        double y;
        double width;
        double height;
        std::int32_t angle;
        std::vector<std::int32_t> beside;
    };

    struct PinchScreensDevice
    {
        std::int32_t device;
        std::string name;
        bool joined;
        double ping;
        double clock;
    };

    struct PinchScreensInfo
    {
        double width;
        double height;
        double pixels_per_mm;
        bool exact;
        std::string source;
    };

    struct PinchScreensField
    {
        double width;
        double height;
        std::int32_t host;
        std::int32_t version;
        std::vector<gm_structs::PinchScreensScreen> screens;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::PinchScreensEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::PinchScreensEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.edge);
        gm::wire::codec::writeValue(_buf, obj.position);
        gm::wire::codec::writeValue(_buf, obj.reason);
        gm::wire::codec::writeValue(_buf, obj.text);
    }

    template<>
    inline gm_structs::PinchScreensEvent readValue<gm_structs::PinchScreensEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PinchScreensEvent obj;
        obj.type = gm::wire::codec::readValue<gm_enums::PinchScreensEventType>(_buf);
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.edge = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.position = gm::wire::codec::readValue<double>(_buf);
        obj.reason = gm::wire::codec::readValue<gm_enums::PinchScreensReason>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::PinchScreensScreen>(gm::byteio::IByteWriter& _buf, const gm_structs::PinchScreensScreen& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.is_me);
        gm::wire::codec::writeValue(_buf, obj.is_host);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.angle);
        gm::wire::codec::writeValue(_buf, obj.beside);
    }

    template<>
    inline gm_structs::PinchScreensScreen readValue<gm_structs::PinchScreensScreen>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PinchScreensScreen obj;
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.is_me = gm::wire::codec::readValue<bool>(_buf);
        obj.is_host = gm::wire::codec::readValue<bool>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.angle = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.beside = gm::wire::codec::readVector<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::PinchScreensDevice>(gm::byteio::IByteWriter& _buf, const gm_structs::PinchScreensDevice& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.joined);
        gm::wire::codec::writeValue(_buf, obj.ping);
        gm::wire::codec::writeValue(_buf, obj.clock);
    }

    template<>
    inline gm_structs::PinchScreensDevice readValue<gm_structs::PinchScreensDevice>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PinchScreensDevice obj;
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.joined = gm::wire::codec::readValue<bool>(_buf);
        obj.ping = gm::wire::codec::readValue<double>(_buf);
        obj.clock = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::PinchScreensInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::PinchScreensInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.pixels_per_mm);
        gm::wire::codec::writeValue(_buf, obj.exact);
        gm::wire::codec::writeValue(_buf, obj.source);
    }

    template<>
    inline gm_structs::PinchScreensInfo readValue<gm_structs::PinchScreensInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PinchScreensInfo obj;
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.pixels_per_mm = gm::wire::codec::readValue<double>(_buf);
        obj.exact = gm::wire::codec::readValue<bool>(_buf);
        obj.source = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::PinchScreensField>(gm::byteio::IByteWriter& _buf, const gm_structs::PinchScreensField& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.host);
        gm::wire::codec::writeValue(_buf, obj.version);
        gm::wire::codec::writeValue(_buf, obj.screens);
    }

    template<>
    inline gm_structs::PinchScreensField readValue<gm_structs::PinchScreensField>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::PinchScreensField obj;
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        obj.host = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.version = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.screens = gm::wire::codec::readVector<gm_structs::PinchScreensScreen>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::PinchScreensEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::PinchScreensScreen>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::PinchScreensDevice>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::PinchScreensInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::PinchScreensField>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

}

std::string pinch_screens_get_version();
std::string pinch_screens_last_error();
std::int32_t pinch_screens_start(std::string_view game, std::string_view name, std::int32_t network);
void pinch_screens_stop();
bool pinch_screens_is_started();
void pinch_screens_set_callback(const gm::wire::GMFunction& callback);
void pinch_screens_clear_callback();
std::int32_t pinch_screens_get_device();
std::vector<gm_structs::PinchScreensDevice> pinch_screens_get_devices();
gm_structs::PinchScreensInfo pinch_screens_get_screen();
std::int32_t pinch_screens_set_size(double width, double height, double window_width);
std::int32_t pinch_screens_set_pixels_per_mm(double pixels_per_mm);
std::int32_t pinch_screens_set_bezel(double mm);
std::int32_t pinch_screens_touch(std::int32_t finger, double x, double y, bool down);
void pinch_screens_set_pinching(bool on);
std::int32_t pinch_screens_set_window(double ms);
gm_structs::PinchScreensField pinch_screens_get_field();
std::int32_t pinch_screens_get_count();
bool pinch_screens_is_host();
double pinch_screens_get_time();
std::int32_t pinch_screens_leave();
std::int32_t pinch_screens_send(std::string_view text, std::int32_t device);
void pinch_screens_set_transport(const gm::wire::GMFunction& callback);
void pinch_screens_clear_transport();
std::int32_t pinch_screens_receive(std::string_view packet);
std::int32_t pinch_screens_test_start(std::int32_t count, double width, double height, double pixels_per_mm);
std::int32_t pinch_screens_test_network(double loss, double delay, double jitter, double clocks);
std::int32_t pinch_screens_test_screen(std::int32_t index, double width, double height, double pixels_per_mm);
std::int32_t pinch_screens_test_swipe(std::int32_t index, double x1, double y1, double x2, double y2, double ms, double wait);
std::int32_t pinch_screens_test_advance(double ms);
gm_structs::PinchScreensField pinch_screens_test_get_field(std::int32_t index);
std::int32_t pinch_screens_test_get_device(std::int32_t index);
double pinch_screens_test_get_time(std::int32_t index);
std::int32_t pinch_screens_test_do(std::int32_t index, std::int32_t what);
std::int32_t pinch_screens_test_send(std::int32_t index, std::string_view text, std::int32_t device);
std::string pinch_screens_test_heard(std::int32_t index);
std::int32_t pinch_screens_test_noise(std::int32_t count);
