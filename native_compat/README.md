# BanditVault Native Compatibility (experimental)

This directory contains x64 UWP-oriented compatibility DLL prototypes for optional
Windows hardware-probing APIs used by Java/JNA dependencies such as OSHI.

- `BanditVaultOle32Shim.dll`: a deliberately limited COM shim.
- `BanditVaultPdhShim.dll`: PDH performance-counter calls return `PDH_NO_DATA`.

These are **not replacements** for Windows system DLLs and are not named
`Ole32.dll` or `Pdh.dll`. In particular, the Ole32 shim does not implement
COM object activation, GUID parsing, or a real COM apartment. The PDH shim
does not fabricate performance measurements.

The build packages them under `runtime/native-compat/` for controlled,
explicit loading. Packaging alone does not redirect Windows DLL imports or
make JNA load these shims. A later integration must configure the exact JNA
library lookup path or patch the caller after confirming the imported symbols.
Do not copy these files into Windows system directories or overwrite system DLLs.

Embeddium compatibility is not guaranteed: the failing native dependency and
the exact missing symbol must be confirmed from the Xbox `latest.log` or
crash report before enabling a redirect.
