# BanditVault Native Compatibility (experimental)

This directory contains one experimental x64 UWP-oriented compatibility DLL
for optional Windows performance-counter APIs used by Java/JNA dependencies
such as OSHI.

- `BanditVaultPdhShim.dll`: PDH performance-counter calls return
  `PDH_NO_DATA`, allowing optional telemetry probes to degrade gracefully.

## System DLL safety

Do not package custom DLLs named `Ole32.dll`, `Pdh.dll`, or other Windows
system-library names beside the JVM or Minecraft natives. Windows and native
loaders may resolve those names before the real system libraries, causing
unrelated components (including audio/OpenAL) to fail with errors such as
`ERROR_PROC_NOT_FOUND (127)`.

The COM shim source is retained for reference but is deliberately not built or
packaged. The launcher must use the Windows-provided COM implementation.

## Build

Build the PDH shim with CMake 3.21+ and the Visual Studio C++ tools / Windows
10 SDK:

```powershell
.\build_native_compat.ps1 -OutputDir .\out
```

The script configures the Visual Studio x64 generator for the Windows Store
(UWP) target and writes only `BanditVaultPdhShim.dll` into the output
directory. This shim is not a complete PDH implementation and does not
fabricate performance measurements.

Packaging the shim does not automatically redirect JNA library lookup.
Any future integration must explicitly load this uniquely named DLL and must
not alter system DLL resolution.
