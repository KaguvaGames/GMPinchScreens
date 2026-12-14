/* A browser doesn't tell how large its pixels are. Phones and tablets draw about 153 CSS pixels per inch, computers 96 */
var GMPinchScreens_browser = (function () {
    'use strict';
    return {
        start: function () { },
        frame: function (E) { E.gps_web_frame(); },
        longSide: function () {
            var c = document.getElementById('canvas') || document.querySelector('canvas');
            var r = c ? c.getBoundingClientRect() : { width: window.innerWidth, height: window.innerHeight };
            var phone = typeof matchMedia !== 'undefined' && matchMedia('(pointer: coarse)').matches;
            return Math.max(r.width, r.height) / (phone ? 153 : 96) * 25.4;
        }
    };
})();
