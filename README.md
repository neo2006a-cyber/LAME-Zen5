# LAME-Zen5

LAME 4.1 Windows x64, Opt3 build targeting AMD Ryzen 9 9950X3D (Zen 5).

- `lame.exe`: command-line MP3 encoder
- `lame_enc.dll`: 64-bit BladeEnc API encoder library

Build flags: MSVC v145, Release, /MT (upstream project), /O2 /Ob3 /Oi /Ot /GL /Gy /Gw /arch:AVX512 /fp:precise and /LTCG /OPT:REF /OPT:ICF. Requires an AVX-512-capable CPU and OS. No decoding library or libsndfile dependency is enabled. No changes to encoding algorithms are intended.

## Download

Successful GitHub Actions builds publish binary files under Releases. The hosted runner is used for compilation, not a Zen 5 performance benchmark; it may not support executing AVX-512 binaries. Test on a compatible Windows PC.

## Build locally

Install Visual Studio 2026 with C++ x64 tools and Windows SDK, then run in PowerShell:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build-opt3.ps1
```
The script extracts the included source archive and uses the original Visual Studio projects. The two binaries and original license notices are placed in `dist`.

## Upstream

[LAME](https://lame.sourceforge.io/) — original source archive included, with upstream license notices retained. This is a separate build configuration, not an official LAME release. Performance and bitstream equivalence of new builds have not been independently verified.
