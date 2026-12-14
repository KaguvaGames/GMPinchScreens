{
  "$GMExtension": "",
  "%Name": "GMPinchScreens",
  "androidactivityinject": null,
  "androidclassname": "GMPinchScreens",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [
    "android.permission.INTERNET",
    "android.permission.ACCESS_NETWORK_STATE",
    "android.permission.ACCESS_WIFI_STATE",
    "android.permission.CHANGE_WIFI_MULTICAST_STATE"
  ],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMPinchScreens",
  "copyToTargets": -1,
  "description": "",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMPinchScreens.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__pinch_screens_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_start",
          "argCount": 3,
          "args": [
            1,
            1,
            2
          ],
          "documentation": "@param {String} game\n@param {String} name\n@param {Real} network\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_start",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_stop",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_is_started",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_is_started",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_is_started",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pinch_screens_set_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__pinch_screens_set_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_clear_callback",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_clear_callback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_clear_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_get_device",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_device",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_get_device",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pinch_screens_get_devices",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_devices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__pinch_screens_get_devices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pinch_screens_get_screen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_screen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__pinch_screens_get_screen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_set_size",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} height\n@param {Real} window_width\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_set_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_set_pixels_per_mm",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} pixels_per_mm\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_pixels_per_mm",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_set_pixels_per_mm",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_set_bezel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mm\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_bezel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_set_bezel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_touch",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} finger\n@param {Real} x\n@param {Real} y\n@param {Real} down\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_touch",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_touch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_set_pinching",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} on\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_pinching",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_set_pinching",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_set_window",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} ms\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_window",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_set_window",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pinch_screens_get_field",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_field",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__pinch_screens_get_field",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_get_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_get_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_is_host",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_is_host",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_is_host",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_get_time",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_get_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_get_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_leave",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_leave",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_leave",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_send",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} text\n@param {Real} device\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_send",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pinch_screens_set_transport",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_set_transport",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__pinch_screens_set_transport",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_clear_transport",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_clear_transport",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_clear_transport",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_receive",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} packet\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_receive",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_receive",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_start",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} count\n@param {Real} width\n@param {Real} height\n@param {Real} pixels_per_mm\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_start",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_network",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} loss\n@param {Real} delay\n@param {Real} jitter\n@param {Real} clocks\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_network",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_network",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_screen",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} index\n@param {Real} width\n@param {Real} height\n@param {Real} pixels_per_mm\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_screen",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_screen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_swipe",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} index\n@param {Real} x1\n@param {Real} y1\n@param {Real} x2\n@param {Real} y2\n@param {Real} ms\n@param {Real} wait\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_swipe",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_swipe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_advance",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} ms\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_advance",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_advance",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pinch_screens_test_get_field",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} index\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_get_field",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__pinch_screens_test_get_field",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_get_device",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_get_device",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_get_device",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_get_time",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_get_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_get_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_do",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} index\n@param {Real} what\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_do",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_do",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_send",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} index\n@param {String} text\n@param {Real} device\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_send",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_heard",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_heard",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_heard",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "pinch_screens_test_noise",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__pinch_screens_test_noise",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "pinch_screens_test_noise",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMPinchScreens_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMPinchScreens_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMPinchScreens_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMPinchScreens.js",
          "name": "GMPinchScreens.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMPinchScreens.dll",
          "name": "GMPinchScreens.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMPinchScreens.dylib",
          "name": "libGMPinchScreens.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMPinchScreens.so",
          "name": "libGMPinchScreens.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "\r\n<YYIosPlist>\r\n<toExpand condition='${YYEXTOPT_GMPinchScreens_ios_network}'>\r\n<key>NSLocalNetworkUsageDescription</key>\r\n<string>${YYEXTOPT_GMPinchScreens_ios_network_text}</string>\r\n</toExpand>\r\n</YYIosPlist>\r\n",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Foundation.framework",
      "embed": 0,
      "name": "Foundation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "UIKit.framework",
      "embed": 0,
      "name": "UIKit.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMPinchScreens.xcframework",
      "embed": 0,
      "name": "GMPinchScreens.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMPinchScreens",
  "options": [
    {
      "$GMExtensionOption": "",
      "%Name": "ios_network",
      "defaultValue": "True",
      "description": "Adds NSLocalNetworkUsageDescription to Info.plist: the words iOS shows when the game first looks for other devices. Turn it off when another extension already adds it, or when the game only uses PinchScreensNetwork.Game.",
      "displayName": "iOS: add the local network text",
      "exportToINI": false,
      "extensionId": null,
      "guid": "2a076204-f874-549b-8079-422f768b84e0",
      "hidden": false,
      "listItems": [],
      "name": "ios_network",
      "optType": 0,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    },
    {
      "$GMExtensionOption": "",
      "%Name": "ios_network_text",
      "defaultValue": "The game finds the other phones on the table, to make one big screen.",
      "description": "Why the game looks for other devices",
      "displayName": "iOS: local network text",
      "exportToINI": false,
      "extensionId": null,
      "guid": "e2b75769-730e-5a74-afee-660178d1ee2c",
      "hidden": false,
      "listItems": [],
      "name": "ios_network_text",
      "optType": 2,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    }
  ],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMPinchScreens",
    "path": "folders/GMPinchScreens.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}
