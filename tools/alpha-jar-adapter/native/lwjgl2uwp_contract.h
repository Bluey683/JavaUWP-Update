#pragma once
#include <jni.h>

// Implement these JNI exports in the Xbox UWP native host and link them into
// the app package. The host owns CoreWindow, the graphics device/context,
// event dispatch and presentation; this library must attach to that host.
extern "C" {
JNIEXPORT void JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeInitialize(JNIEnv*, jclass);
JNIEXPORT void JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeCreate(JNIEnv*, jclass, jint, jint, jstring);
JNIEXPORT void JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativePumpEvents(JNIEnv*, jclass);
JNIEXPORT void JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeSwapBuffers(JNIEnv*, jclass);
JNIEXPORT void JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeSetTitle(JNIEnv*, jclass, jstring);
JNIEXPORT jboolean JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeShouldClose(JNIEnv*, jclass);
JNIEXPORT jint JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeWidth(JNIEnv*, jclass);
JNIEXPORT jint JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeHeight(JNIEnv*, jclass);
JNIEXPORT jboolean JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeIsActive(JNIEnv*, jclass);
JNIEXPORT void JNICALL Java_com_onyx_lwjgl2_uwp_CoreWindowBridge_nativeDestroy(JNIEnv*, jclass);
}
