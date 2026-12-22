#include "lwjgl2uwp_host.h"
#include <mutex>

namespace {
std::mutex g_hostMutex;
Lwjgl2UwpHost g_host{};
bool g_registered = false;

bool GetHost(Lwjgl2UwpHost& out) {
    std::lock_guard<std::mutex> lock(g_hostMutex);
    if (!g_registered) return false;
    out = g_host;
    return true;
}

void Throw(JNIEnv* env, const char* message) {
    jclass type = env->FindClass("java/lang/IllegalStateException");
    if (type) env->ThrowNew(type, message);
}

std::wstring ToWide(JNIEnv* env, jstring value) {
    if (!value) return std::wstring();
    const jchar* chars = env->GetStringChars(value, nullptr);
    if (!chars) return std::wstring();
    const jsize length = env->GetStringLength(value);
    std::wstring result(reinterpret_cast<const wchar_t*>(chars),
                        reinterpret_cast<const wchar_t*>(chars) + length);
    env->ReleaseStringChars(value, chars);
    return result;
}
}

extern "C" void Lwjgl2UwpRegisterHost(const Lwjgl2UwpHost* host) {
    std::lock_guard<std::mutex> lock(g_hostMutex);
    if (host) {
        g_host = *host;
        g_registered = true;
    } else {
        g_host = {};
        g_registered = false;
    }
}

extern "C" JNIEXPORT void JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeInitialize(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.initialize || !host.initialize(host.context)) {
        Throw(env, "LWJGL2 UWP host is not registered or failed to initialize");
    }
}

extern "C" JNIEXPORT void JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeCreate(JNIEnv* env, jclass, jint width, jint height, jstring title) {
    Lwjgl2UwpHost host{};
    if (width <= 0 || height <= 0 || !GetHost(host) || !host.create) {
        Throw(env, "LWJGL2 UWP CoreWindow create callback unavailable");
        return;
    }
    const std::wstring text = ToWide(env, title);
    if (!host.create(host.context, width, height, text.c_str()))
        Throw(env, "Xbox CoreWindow host rejected LWJGL2 window creation");
}

extern "C" JNIEXPORT void JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativePumpEvents(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.pumpEvents) { Throw(env, "CoreWindow event pump unavailable"); return; }
    host.pumpEvents(host.context);
}

extern "C" JNIEXPORT void JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeSwapBuffers(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.swapBuffers) { Throw(env, "Graphics present callback unavailable"); return; }
    host.swapBuffers(host.context);
}

extern "C" JNIEXPORT void JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeSetTitle(JNIEnv* env, jclass, jstring title) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.setTitle) { Throw(env, "CoreWindow title callback unavailable"); return; }
    const std::wstring text = ToWide(env, title);
    host.setTitle(host.context, text.c_str());
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeShouldClose(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.shouldClose) { Throw(env, "CoreWindow close-state callback unavailable"); return JNI_TRUE; }
    return host.shouldClose(host.context) ? JNI_TRUE : JNI_FALSE;
}

extern "C" JNIEXPORT jint JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeWidth(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.width) { Throw(env, "CoreWindow width callback unavailable"); return 0; }
    return host.width(host.context);
}

extern "C" JNIEXPORT jint JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeHeight(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.height) { Throw(env, "CoreWindow height callback unavailable"); return 0; }
    return host.height(host.context);
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeIsActive(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.isActive) { Throw(env, "CoreWindow activation callback unavailable"); return JNI_FALSE; }
    return host.isActive(host.context) ? JNI_TRUE : JNI_FALSE;
}

extern "C" JNIEXPORT void JNICALL
Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeDestroy(JNIEnv* env, jclass) {
    Lwjgl2UwpHost host{};
    if (!GetHost(host) || !host.destroy) { Throw(env, "CoreWindow destroy callback unavailable"); return; }
    host.destroy(host.context);
}
