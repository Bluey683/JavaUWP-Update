#pragma once
#include <jni.h>

// The existing Xbox app registers these callbacks from its CoreWindow/render
// host before Java calls CoreWindowBridge.load(). All callbacks run on the
// owning UI/render thread unless the host explicitly marshals them.
struct Lwjgl2UwpHost {
    void* context;
    bool (*initialize)(void* context);
    bool (*create)(void* context, int width, int height, const wchar_t* title);
    void (*pumpEvents)(void* context);
    void (*swapBuffers)(void* context);
    void (*setTitle)(void* context, const wchar_t* title);
    bool (*shouldClose)(void* context);
    int (*width)(void* context);
    int (*height)(void* context);
    bool (*isActive)(void* context);
    void (*destroy)(void* context);
};

// Called by the Xbox app's CoreWindow/render integration during startup.
// Passing null unregisters the host. The table is copied by value.
extern "C" void Lwjgl2UwpRegisterHost(const Lwjgl2UwpHost* host);
