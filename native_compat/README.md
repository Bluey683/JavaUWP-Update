# BanditVault Native Compatibility (experimental)

This directory contains experimental x64 UWP-oriented compatibility DLLs for
optional Windows hardware-probing APIs used by Java/JNA dependencies such as OSHI.

- `Ole32.dll`: a deliberately limited COM shim.
- `Pdh.dll`: PDH performance-counter calls return `PDH_NO_DATA`.

## Build

The two DLL targets are defined in `CMakeLists.txt`. Build them with CMake 3.21+
and the Visual Studio C++ tools / Windows 10 SDK:

```powershell
.\build_native_compat.ps1 -OutputDir .\out
```

The script configures the Visual Studio x64 generator for the Windows Store
(UWP) target and writes `Ole32.dll` and `Pdh.dll` into the requested output
directory.

These are **not complete replacements** for the Windows system libraries.
The Ole32 shim does not implement COM object activation or real COM apartments;
the PDH shim does not fabricate performance measurements. Packaging these
files does not automatically redirect Windows imports or JNA library lookup.
A controlled loader/search-path integration must be implemented and tested
separately. Do not overwrite Windows system DLLs.

Embeddium compatibility is not guaranteed: confirm the exact missing native
library/symbol from the Xbox `latest.log` or crash report before enabling
any redirection.
