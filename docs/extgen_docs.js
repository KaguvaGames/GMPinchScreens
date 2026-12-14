/**
 * @function_partial pinch_screens_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial pinch_screens_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial pinch_screens_start
 * @param {String} game
 * @param {String} name
 * @param {Real} network
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_stop
 * @function_end
 */

/**
 * @function_partial pinch_screens_is_started
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_callback
 * @param {Function} callback
 * @function_end
 */

/**
 * @function_partial pinch_screens_clear_callback
 * @function_end
 */

/**
 * @function_partial pinch_screens_get_device
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_get_devices
 * @returns {Array[Struct.PinchScreensDevice]}
 * @function_end
 */

/**
 * @function_partial pinch_screens_get_screen
 * @returns {Struct.PinchScreensInfo}
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_size
 * @param {Real} width
 * @param {Real} height
 * @param {Real} window_width
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_pixels_per_mm
 * @param {Real} pixels_per_mm
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_bezel
 * @param {Real} mm
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_touch
 * @param {Real} finger
 * @param {Real} x
 * @param {Real} y
 * @param {Bool} down
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_pinching
 * @param {Bool} on
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_window
 * @param {Real} ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_get_field
 * @returns {Struct.PinchScreensField}
 * @function_end
 */

/**
 * @function_partial pinch_screens_get_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_is_host
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial pinch_screens_get_time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_leave
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_send
 * @param {String} text
 * @param {Real} device
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_set_transport
 * @param {Function} callback
 * @function_end
 */

/**
 * @function_partial pinch_screens_clear_transport
 * @function_end
 */

/**
 * @function_partial pinch_screens_receive
 * @param {String} packet
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_start
 * @param {Real} count
 * @param {Real} width
 * @param {Real} height
 * @param {Real} pixels_per_mm
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_network
 * @param {Real} loss
 * @param {Real} delay
 * @param {Real} jitter
 * @param {Real} clocks
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_screen
 * @param {Real} index
 * @param {Real} width
 * @param {Real} height
 * @param {Real} pixels_per_mm
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_swipe
 * @param {Real} index
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} ms
 * @param {Real} wait
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_advance
 * @param {Real} ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_get_field
 * @param {Real} index
 * @returns {Struct.PinchScreensField}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_get_device
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_get_time
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_do
 * @param {Real} index
 * @param {Real} what
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_send
 * @param {Real} index
 * @param {String} text
 * @param {Real} device
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_heard
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial pinch_screens_test_noise
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial PinchScreensEvent
 * @member {Enum.PinchScreensEventType} type
 * @member {Real} device
 * @member {Real} edge
 * @member {Real} position
 * @member {Enum.PinchScreensReason} reason
 * @member {String} text
 * @struct_end
 */

/**
 * @struct_partial PinchScreensScreen
 * @member {Real} device
 * @member {String} name
 * @member {Bool} is_me
 * @member {Bool} is_host
 * @member {Real} x
 * @member {Real} y
 * @member {Real} width
 * @member {Real} height
 * @member {Real} angle
 * @member {Array[Real]} beside
 * @struct_end
 */

/**
 * @struct_partial PinchScreensDevice
 * @member {Real} device
 * @member {String} name
 * @member {Bool} joined
 * @member {Real} ping
 * @member {Real} clock
 * @struct_end
 */

/**
 * @struct_partial PinchScreensInfo
 * @member {Real} width
 * @member {Real} height
 * @member {Real} pixels_per_mm
 * @member {Bool} exact
 * @member {String} source
 * @struct_end
 */

/**
 * @struct_partial PinchScreensField
 * @member {Real} width
 * @member {Real} height
 * @member {Real} host
 * @member {Real} version
 * @member {Array[Struct.PinchScreensScreen]} screens
 * @struct_end
 */

/**
 * @enum_partial PinchScreensError
 * @member Ok
 * @member NotSupported
 * @member InvalidArgument
 * @member NotStarted
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial PinchScreensNetwork
 * @member Local
 * @member Game
 * @member ThisComputer
 * @enum_end
 */

/**
 * @enum_partial PinchScreensEventType
 * @member DeviceFound
 * @member DeviceLost
 * @member Swipe
 * @member Joined
 * @member Parted
 * @member Refused
 * @member Message
 * @enum_end
 */

/**
 * @enum_partial PinchScreensReason
 * @member None
 * @member NoPartner
 * @member NotAlike
 * @member Ambiguous
 * @member NoAnswer
 * @enum_end
 */

/**
 * @enum_partial PinchScreensEdge
 * @member Right
 * @member Top
 * @member Left
 * @member Bottom
 * @enum_end
 */

