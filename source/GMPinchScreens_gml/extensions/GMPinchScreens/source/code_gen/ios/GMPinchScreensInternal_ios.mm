// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMPinchScreensInternal_ios.h"
#import "native/GMPinchScreensInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMPinchScreensInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMPinchScreensInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__pinch_screens_get_version
{
    return __EXT_NATIVE__pinch_screens_get_version();
}
- (char*)__EXT_NATIVE__pinch_screens_last_error
{
    return __EXT_NATIVE__pinch_screens_last_error();
}
- (double)__EXT_NATIVE__pinch_screens_start:(char*)game arg1:(char*)name arg2:(double)network
{
    return __EXT_NATIVE__pinch_screens_start(game, name, network);
}
- (double)__EXT_NATIVE__pinch_screens_stop
{
    return __EXT_NATIVE__pinch_screens_stop();
}
- (double)__EXT_NATIVE__pinch_screens_is_started
{
    return __EXT_NATIVE__pinch_screens_is_started();
}
- (double)__EXT_NATIVE__pinch_screens_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__pinch_screens_set_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__pinch_screens_clear_callback
{
    return __EXT_NATIVE__pinch_screens_clear_callback();
}
- (double)__EXT_NATIVE__pinch_screens_get_device
{
    return __EXT_NATIVE__pinch_screens_get_device();
}
- (double)__EXT_NATIVE__pinch_screens_get_devices:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__pinch_screens_get_devices(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__pinch_screens_get_screen:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__pinch_screens_get_screen(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__pinch_screens_set_size:(double)width arg1:(double)height arg2:(double)window_width
{
    return __EXT_NATIVE__pinch_screens_set_size(width, height, window_width);
}
- (double)__EXT_NATIVE__pinch_screens_set_pixels_per_mm:(double)pixels_per_mm
{
    return __EXT_NATIVE__pinch_screens_set_pixels_per_mm(pixels_per_mm);
}
- (double)__EXT_NATIVE__pinch_screens_set_bezel:(double)mm
{
    return __EXT_NATIVE__pinch_screens_set_bezel(mm);
}
- (double)__EXT_NATIVE__pinch_screens_touch:(double)finger arg1:(double)x arg2:(double)y arg3:(double)down
{
    return __EXT_NATIVE__pinch_screens_touch(finger, x, y, down);
}
- (double)__EXT_NATIVE__pinch_screens_set_pinching:(double)on
{
    return __EXT_NATIVE__pinch_screens_set_pinching(on);
}
- (double)__EXT_NATIVE__pinch_screens_set_window:(double)ms
{
    return __EXT_NATIVE__pinch_screens_set_window(ms);
}
- (double)__EXT_NATIVE__pinch_screens_get_field:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__pinch_screens_get_field(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__pinch_screens_get_count
{
    return __EXT_NATIVE__pinch_screens_get_count();
}
- (double)__EXT_NATIVE__pinch_screens_is_host
{
    return __EXT_NATIVE__pinch_screens_is_host();
}
- (double)__EXT_NATIVE__pinch_screens_get_time
{
    return __EXT_NATIVE__pinch_screens_get_time();
}
- (double)__EXT_NATIVE__pinch_screens_leave
{
    return __EXT_NATIVE__pinch_screens_leave();
}
- (double)__EXT_NATIVE__pinch_screens_send:(char*)text arg1:(double)device
{
    return __EXT_NATIVE__pinch_screens_send(text, device);
}
- (double)__EXT_NATIVE__pinch_screens_set_transport:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__pinch_screens_set_transport(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__pinch_screens_clear_transport
{
    return __EXT_NATIVE__pinch_screens_clear_transport();
}
- (double)__EXT_NATIVE__pinch_screens_receive:(char*)packet
{
    return __EXT_NATIVE__pinch_screens_receive(packet);
}
- (double)__EXT_NATIVE__pinch_screens_test_start:(double)count arg1:(double)width arg2:(double)height arg3:(double)pixels_per_mm
{
    return __EXT_NATIVE__pinch_screens_test_start(count, width, height, pixels_per_mm);
}
- (double)__EXT_NATIVE__pinch_screens_test_network:(double)loss arg1:(double)delay arg2:(double)jitter arg3:(double)clocks
{
    return __EXT_NATIVE__pinch_screens_test_network(loss, delay, jitter, clocks);
}
- (double)__EXT_NATIVE__pinch_screens_test_screen:(double)index arg1:(double)width arg2:(double)height arg3:(double)pixels_per_mm
{
    return __EXT_NATIVE__pinch_screens_test_screen(index, width, height, pixels_per_mm);
}
- (double)__EXT_NATIVE__pinch_screens_test_swipe:(double)index arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2 arg5:(double)ms arg6:(double)wait
{
    return __EXT_NATIVE__pinch_screens_test_swipe(index, x1, y1, x2, y2, ms, wait);
}
- (double)__EXT_NATIVE__pinch_screens_test_advance:(double)ms
{
    return __EXT_NATIVE__pinch_screens_test_advance(ms);
}
- (double)__EXT_NATIVE__pinch_screens_test_get_field:(double)index arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__pinch_screens_test_get_field(index, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__pinch_screens_test_get_device:(double)index
{
    return __EXT_NATIVE__pinch_screens_test_get_device(index);
}
- (double)__EXT_NATIVE__pinch_screens_test_get_time:(double)index
{
    return __EXT_NATIVE__pinch_screens_test_get_time(index);
}
- (double)__EXT_NATIVE__pinch_screens_test_do:(double)index arg1:(double)what
{
    return __EXT_NATIVE__pinch_screens_test_do(index, what);
}
- (double)__EXT_NATIVE__pinch_screens_test_send:(double)index arg1:(char*)text arg2:(double)device
{
    return __EXT_NATIVE__pinch_screens_test_send(index, text, device);
}
- (char*)__EXT_NATIVE__pinch_screens_test_heard:(double)index
{
    return __EXT_NATIVE__pinch_screens_test_heard(index);
}
- (double)__EXT_NATIVE__pinch_screens_test_noise:(double)count
{
    return __EXT_NATIVE__pinch_screens_test_noise(count);
}
- (double)__EXT_NATIVE__GMPinchScreens_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMPinchScreens_invocation_handler(__arg_buffer, __arg_buffer_length);
}
@end

