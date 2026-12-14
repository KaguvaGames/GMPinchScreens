// Android: AndroidSource/Java/GMPinchScreensPhone.java knows the glass, and lets Wi-Fi hear calls to everybody
#include "../core/gps_core.h"
#include <jni.h>

namespace gps {
namespace {
JavaVM* g_vm = nullptr;
jclass g_class = nullptr;
template <class F> void java(F f) {
    if (!g_vm || !g_class) return;
    JNIEnv* e = nullptr;
    const bool attach = g_vm->GetEnv(reinterpret_cast<void**>(&e), JNI_VERSION_1_6) != JNI_OK;
    if (attach && g_vm->AttachCurrentThread(&e, nullptr) != JNI_OK) return;
    f(e);
    if (e->ExceptionCheck()) { e->ExceptionDescribe(); e->ExceptionClear(); }
    if (attach) g_vm->DetachCurrentThread();
}
} // namespace
void hold_network(bool yes) {
    java([&](JNIEnv* e) {
        jmethodID m = e->GetStaticMethodID(g_class, "hold", "(Z)V");
        if (m) e->CallStaticVoidMethod(g_class, m, static_cast<jboolean>(yes));
    });
}
Glass glass() {
    Glass g{0, 150, false, "guess: a usual phone"};
    java([&](JNIEnv* e) {
        jmethodID m = e->GetStaticMethodID(g_class, "longSide", "()D");
        const double mm = m ? e->CallStaticDoubleMethod(g_class, m) : 0;
        if (mm > 0) g = {0, mm, true, "display"};
        else if (mm < 0) g = {0, -mm, false, "guess: density"};
    });
    return g;
}
} // namespace gps

extern "C" JNIEXPORT void JNICALL Java_com_gamemaker_GMPinchScreens_GMPinchScreensPhone_nativeInit(JNIEnv* e, jclass c) {
    if (gps::g_class) return;
    e->GetJavaVM(&gps::g_vm);
    gps::g_class = static_cast<jclass>(e->NewGlobalRef(c));
}
