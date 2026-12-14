// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum PinchScreensError
{
    Ok = 0,
    NotSupported = -1,
    InvalidArgument = -2,
    NotStarted = -3,
    Failed = -4
}

enum PinchScreensNetwork
{
    Local = 0,
    Game = 1,
    ThisComputer = 2
}

enum PinchScreensEventType
{
    DeviceFound = 0,
    DeviceLost = 1,
    Swipe = 2,
    Joined = 3,
    Parted = 4,
    Refused = 5,
    Message = 6
}

enum PinchScreensReason
{
    None = 0,
    NoPartner = 1,
    NotAlike = 2,
    Ambiguous = 3,
    NoAnswer = 4
}

enum PinchScreensEdge
{
    Right = 0,
    Top = 1,
    Left = 2,
    Bottom = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.PinchScreensEvent}
 */
function PinchScreensEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2455534608;

    self.type = undefined;
    self.device = undefined;
    self.edge = undefined;
    self.position = undefined;
    self.reason = undefined;
    self.text = undefined;

}

/**
 * @returns {Struct.PinchScreensScreen}
 */
function PinchScreensScreen() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2304761852;

    self.device = undefined;
    self.name = undefined;
    self.is_me = undefined;
    self.is_host = undefined;
    self.x = undefined;
    self.y = undefined;
    self.width = undefined;
    self.height = undefined;
    self.angle = undefined;
    self.beside = undefined;

}

/**
 * @returns {Struct.PinchScreensDevice}
 */
function PinchScreensDevice() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2003668098;

    self.device = undefined;
    self.name = undefined;
    self.joined = undefined;
    self.ping = undefined;
    self.clock = undefined;

}

/**
 * @returns {Struct.PinchScreensInfo}
 */
function PinchScreensInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3358155284;

    self.width = undefined;
    self.height = undefined;
    self.pixels_per_mm = undefined;
    self.exact = undefined;
    self.source = undefined;

}

/**
 * @returns {Struct.PinchScreensField}
 */
function PinchScreensField() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3435370436;

    self.width = undefined;
    self.height = undefined;
    self.host = undefined;
    self.version = undefined;
    self.screens = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __PinchScreensEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PinchScreensEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PinchScreensEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum PinchScreensEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: edge, type: Int32
        if (!is_numeric(self.edge)) show_error($"{_where} :: self.edge expected number", true);
        buffer_write(_buffer, buffer_s32, self.edge);

        // field: position, type: Float64
        if (!is_numeric(self.position)) show_error($"{_where} :: self.position expected number", true);
        buffer_write(_buffer, buffer_f64, self.position);

        // field: reason, type: enum PinchScreensReason

        if (!is_numeric(self.reason)) show_error($"{_where} :: self.reason expected number", true);
        buffer_write(_buffer, buffer_s32, self.reason);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

    }
}

/**
 * @func __PinchScreensEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PinchScreensEvent}
 * @ignore
 */
function __PinchScreensEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PinchScreensEvent();
    with (_inst)
    {
        // field: type, type: enum PinchScreensEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: edge, type: Int32
        self.edge = buffer_read(_buffer, buffer_s32);

        // field: position, type: Float64
        self.position = buffer_read(_buffer, buffer_f64);

        // field: reason, type: enum PinchScreensReason
        self.reason = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __PinchScreensScreen_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PinchScreensScreen} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PinchScreensScreen_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: is_me, type: Bool
        if (!is_bool(self.is_me)) show_error($"{_where} :: self.is_me expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_me);

        // field: is_host, type: Bool
        if (!is_bool(self.is_host)) show_error($"{_where} :: self.is_host expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_host);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: angle, type: Int32
        if (!is_numeric(self.angle)) show_error($"{_where} :: self.angle expected number", true);
        buffer_write(_buffer, buffer_s32, self.angle);

        // field: beside, type: Int32[]
        if (!is_array(self.beside)) show_error($"{_where} :: self.beside expected array", true);
        var __length__ = array_length(self.beside);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.beside[_i])) show_error($"{_where} :: self.beside[_i] expected number", true);
            buffer_write(_buffer, buffer_s32, self.beside[_i]);
        }

    }
}

/**
 * @func __PinchScreensScreen_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PinchScreensScreen}
 * @ignore
 */
function __PinchScreensScreen_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PinchScreensScreen();
    with (_inst)
    {
        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: is_me, type: Bool
        self.is_me = bool(buffer_read(_buffer, buffer_bool));

        // field: is_host, type: Bool
        self.is_host = bool(buffer_read(_buffer, buffer_bool));

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: angle, type: Int32
        self.angle = buffer_read(_buffer, buffer_s32);

        // field: beside, type: Int32[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.beside = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.beside[_i] = buffer_read(_buffer, buffer_s32);
        }

    }

    return _inst;
}

/**
 * @func __PinchScreensDevice_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PinchScreensDevice} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PinchScreensDevice_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: joined, type: Bool
        if (!is_bool(self.joined)) show_error($"{_where} :: self.joined expected bool", true);
        buffer_write(_buffer, buffer_bool, self.joined);

        // field: ping, type: Float64
        if (!is_numeric(self.ping)) show_error($"{_where} :: self.ping expected number", true);
        buffer_write(_buffer, buffer_f64, self.ping);

        // field: clock, type: Float64
        if (!is_numeric(self.clock)) show_error($"{_where} :: self.clock expected number", true);
        buffer_write(_buffer, buffer_f64, self.clock);

    }
}

/**
 * @func __PinchScreensDevice_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PinchScreensDevice}
 * @ignore
 */
function __PinchScreensDevice_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PinchScreensDevice();
    with (_inst)
    {
        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: joined, type: Bool
        self.joined = bool(buffer_read(_buffer, buffer_bool));

        // field: ping, type: Float64
        self.ping = buffer_read(_buffer, buffer_f64);

        // field: clock, type: Float64
        self.clock = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __PinchScreensInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PinchScreensInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PinchScreensInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: pixels_per_mm, type: Float64
        if (!is_numeric(self.pixels_per_mm)) show_error($"{_where} :: self.pixels_per_mm expected number", true);
        buffer_write(_buffer, buffer_f64, self.pixels_per_mm);

        // field: exact, type: Bool
        if (!is_bool(self.exact)) show_error($"{_where} :: self.exact expected bool", true);
        buffer_write(_buffer, buffer_bool, self.exact);

        // field: source, type: String
        if (!is_string(self.source)) show_error($"{_where} :: self.source expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.source));
        buffer_write(_buffer, buffer_string, self.source);

    }
}

/**
 * @func __PinchScreensInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PinchScreensInfo}
 * @ignore
 */
function __PinchScreensInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PinchScreensInfo();
    with (_inst)
    {
        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: pixels_per_mm, type: Float64
        self.pixels_per_mm = buffer_read(_buffer, buffer_f64);

        // field: exact, type: Bool
        self.exact = bool(buffer_read(_buffer, buffer_bool));

        // field: source, type: String
        buffer_read(_buffer, buffer_u32);
        self.source = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __PinchScreensField_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.PinchScreensField} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __PinchScreensField_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

        // field: host, type: Int32
        if (!is_numeric(self.host)) show_error($"{_where} :: self.host expected number", true);
        buffer_write(_buffer, buffer_s32, self.host);

        // field: version, type: Int32
        if (!is_numeric(self.version)) show_error($"{_where} :: self.version expected number", true);
        buffer_write(_buffer, buffer_s32, self.version);

        // field: screens, type: struct PinchScreensScreen[]
        if (!is_array(self.screens)) show_error($"{_where} :: self.screens expected array", true);
        var __length__ = array_length(self.screens);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.screens[_i].__uid != 2304761852) show_error($"{_where} :: self.screens[_i] expected PinchScreensScreen", true);
            __PinchScreensScreen_encode(self.screens[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __PinchScreensField_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.PinchScreensField}
 * @ignore
 */
function __PinchScreensField_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new PinchScreensField();
    with (_inst)
    {
        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

        // field: host, type: Int32
        self.host = buffer_read(_buffer, buffer_s32);

        // field: version, type: Int32
        self.version = buffer_read(_buffer, buffer_s32);

        // field: screens, type: struct PinchScreensScreen[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.screens = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.screens[_i] = __PinchScreensScreen_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function pinch_screens_get_version (no wrapper is required)


// Skipping function pinch_screens_last_error (no wrapper is required)


// Skipping function pinch_screens_start (no wrapper is required)


// Skipping function pinch_screens_stop (no wrapper is required)


// Skipping function pinch_screens_is_started (no wrapper is required)


/**
 * @param {Function} _callback
 */
function pinch_screens_set_callback(_callback)
{
    var __available__ = __GMPinchScreens_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMPinchScreens_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __pinch_screens_set_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function pinch_screens_clear_callback (no wrapper is required)


// Skipping function pinch_screens_get_device (no wrapper is required)


/**
 * @returns {Array[Struct.PinchScreensDevice]}
 */
function pinch_screens_get_devices()
{
    var __available__ = __GMPinchScreens_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __pinch_screens_get_devices(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = __PinchScreensDevice_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    return __result__;
}

/**
 * @returns {Struct.PinchScreensInfo}
 */
function pinch_screens_get_screen()
{
    var __available__ = __GMPinchScreens_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __pinch_screens_get_screen(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __PinchScreensInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function pinch_screens_set_size (no wrapper is required)


// Skipping function pinch_screens_set_pixels_per_mm (no wrapper is required)


// Skipping function pinch_screens_set_bezel (no wrapper is required)


// Skipping function pinch_screens_touch (no wrapper is required)


// Skipping function pinch_screens_set_pinching (no wrapper is required)


// Skipping function pinch_screens_set_window (no wrapper is required)


/**
 * @returns {Struct.PinchScreensField}
 */
function pinch_screens_get_field()
{
    var __available__ = __GMPinchScreens_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __pinch_screens_get_field(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __PinchScreensField_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function pinch_screens_get_count (no wrapper is required)


// Skipping function pinch_screens_is_host (no wrapper is required)


// Skipping function pinch_screens_get_time (no wrapper is required)


// Skipping function pinch_screens_leave (no wrapper is required)


// Skipping function pinch_screens_send (no wrapper is required)


/**
 * @param {Function} _callback
 */
function pinch_screens_set_transport(_callback)
{
    var __available__ = __GMPinchScreens_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMPinchScreens_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __pinch_screens_set_transport(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function pinch_screens_clear_transport (no wrapper is required)


// Skipping function pinch_screens_receive (no wrapper is required)


// Skipping function pinch_screens_test_start (no wrapper is required)


// Skipping function pinch_screens_test_network (no wrapper is required)


// Skipping function pinch_screens_test_screen (no wrapper is required)


// Skipping function pinch_screens_test_swipe (no wrapper is required)


// Skipping function pinch_screens_test_advance (no wrapper is required)


/**
 * @param {Real} _index
 * @returns {Struct.PinchScreensField}
 */
function pinch_screens_test_get_field(_index)
{
    var __available__ = __GMPinchScreens_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __pinch_screens_test_get_field(_index, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __PinchScreensField_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function pinch_screens_test_get_device (no wrapper is required)


// Skipping function pinch_screens_test_get_time (no wrapper is required)


// Skipping function pinch_screens_test_do (no wrapper is required)


// Skipping function pinch_screens_test_send (no wrapper is required)


// Skipping function pinch_screens_test_heard (no wrapper is required)


// Skipping function pinch_screens_test_noise (no wrapper is required)


/// @ignore
function __GMPinchScreens_get_decoders()
{
    static __decoders__ = [
        __PinchScreensEvent_decode,
        __PinchScreensScreen_decode,
        __PinchScreensDevice_decode,
        __PinchScreensInfo_decode,
        __PinchScreensField_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMPinchScreens_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMPinchScreens_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMPinchScreens_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMPinchScreens_is_available()
{
    static __available__ = extension_exists("GMPinchScreens");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export PinchScreensError, PinchScreensNetwork, PinchScreensEventType, PinchScreensReason, PinchScreensEdge, PinchScreensEvent, PinchScreensScreen, PinchScreensDevice, PinchScreensInfo, PinchScreensField, pinch_screens_set_callback, pinch_screens_get_devices, pinch_screens_get_screen, pinch_screens_get_field, pinch_screens_set_transport, pinch_screens_test_get_field
