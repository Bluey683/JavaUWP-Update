package com.onyx.lwjgl2.uwp;

/**
 * Native boundary for the LWJGL 2 compatibility implementation.
 *
 * The Xbox application owns the CoreWindow and graphics device. This bridge
 * attaches LWJGL 2's Display lifecycle to that existing host; it must never
 * create a desktop HWND or initialize AWT/Swing.
 */
public final class CoreWindowBridge {
    private static boolean loaded;

    private CoreWindowBridge() {}

    public static synchronized void load() {
        if (loaded) return;
        System.loadLibrary("lwjgl2uwp");
        nativeInitialize();
        loaded = true;
    }

    public static native void nativeInitialize();
    public static native void nativeCreate(int width, int height, String title);
    public static native void nativePumpEvents();
    public static native void nativeSwapBuffers();
    public static native void nativeSetTitle(String title);
    public static native boolean nativeShouldClose();
    public static native int nativeWidth();
    public static native int nativeHeight();
    public static native boolean nativeIsActive();
    public static native void nativeDestroy();

    /** Called by the native CoreWindow event handler. */
    public static void dispatchKey(int lwjglKey, char character, boolean down) {
        InputQueue.key(lwjglKey, character, down);
    }

    /** Called by the native CoreWindow pointer handler. */
    public static void dispatchMouse(int x, int y, int button, boolean down, int wheel) {
        InputQueue.mouse(x, y, button, down, wheel);
    }
}
