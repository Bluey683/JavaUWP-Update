// Experimental Xbox/UWP Ole32 compatibility shim.
// This is built under a BanditVault-specific name; it does NOT replace Windows Ole32.dll.
// Only exports needed by current OSHI/JNA diagnostics are provided. COM object creation
// deliberately fails so callers can degrade gracefully instead of receiving fake objects.

#include <windows.h>

typedef LONG MGB_HRESULT;
typedef void* MGB_PTR;
typedef const wchar_t* MGB_LPCOLESTR;
typedef wchar_t* MGB_LPOLESTR;

#ifndef S_OK
#define S_OK ((MGB_HRESULT)0L)
#endif
#ifndef E_NOINTERFACE
#define E_NOINTERFACE ((MGB_HRESULT)0x80004002L)
#endif
#ifndef E_INVALIDARG
#define E_INVALIDARG ((MGB_HRESULT)0x80070057L)
#endif

#define MGB_OLE32_EXPORT extern "C" __declspec(dllexport)

static FARPROC GetCombaseProc(const char* name)
{
    static HMODULE combase = LoadPackagedLibrary(L"combase.dll", 0);
    return combase ? GetProcAddress(combase, name) : nullptr;
}

// These initialization stubs are only suitable for libraries that use COM
// initialization as a best-effort hardware-probe prerequisite. They do not
// initialize a real COM apartment.
MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoInitializeEx(MGB_PTR, DWORD) { return S_OK; }
MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoInitialize(MGB_PTR) { return S_OK; }
MGB_OLE32_EXPORT void WINAPI CoUninitialize() {}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoInitializeSecurity(
    MGB_PTR, LONG, MGB_PTR, MGB_PTR, DWORD, DWORD, MGB_PTR, DWORD, MGB_PTR)
{
    return S_OK;
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoCreateInstance(
    MGB_PTR, MGB_PTR, DWORD, MGB_PTR, MGB_PTR* ppv)
{
    if (ppv) *ppv = nullptr;
    return E_NOINTERFACE;
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoCreateFreeThreadedMarshaler(
    MGB_PTR outer, MGB_PTR* marshal)
{
    using Proc = MGB_HRESULT (WINAPI *)(MGB_PTR, MGB_PTR*);
    auto proc = reinterpret_cast<Proc>(GetCombaseProc("CoCreateFreeThreadedMarshaler"));
    if (proc) return proc(outer, marshal);
    if (marshal) *marshal = nullptr;
    return E_NOINTERFACE;
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoGetContextToken(MGB_PTR* token)
{
    using Proc = MGB_HRESULT (WINAPI *)(MGB_PTR*);
    auto proc = reinterpret_cast<Proc>(GetCombaseProc("CoGetContextToken"));
    if (proc) return proc(token);
    if (token) *token = nullptr;
    return E_NOINTERFACE;
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoSetProxyBlanket(
    MGB_PTR, DWORD, DWORD, MGB_LPOLESTR, DWORD, DWORD, MGB_PTR, DWORD)
{
    return S_OK;
}

MGB_OLE32_EXPORT MGB_PTR WINAPI CoTaskMemAlloc(SIZE_T bytes)
{
    return HeapAlloc(GetProcessHeap(), 0, bytes);
}

MGB_OLE32_EXPORT void WINAPI CoTaskMemFree(MGB_PTR memory)
{
    if (memory) HeapFree(GetProcessHeap(), 0, memory);
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CLSIDFromString(MGB_LPCOLESTR, MGB_PTR clsid)
{
    if (clsid) ZeroMemory(clsid, 16);
    return E_INVALIDARG;
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI StringFromCLSID(MGB_PTR, MGB_LPOLESTR* text)
{
    if (text) *text = nullptr;
    return E_INVALIDARG;
}

MGB_OLE32_EXPORT MGB_HRESULT WINAPI CoGetClassObject(
    MGB_PTR, DWORD, MGB_PTR, MGB_PTR, MGB_PTR* object)
{
    if (object) *object = nullptr;
    return E_NOINTERFACE;
}
