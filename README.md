# WMCL-native

Shared Android native runtime for WMCL-derived launchers.

## Layout

- components/glfw/ - WMCL single-window GLFW ABI (source, build script, artifact)
- include/ - public headers
- third_party/ - pinned upstream source submodules
- artifacts/arm64-v8a/ - shared prebuilt Android arm64 libraries
- artifacts/*/libeasytier_ffi.so - EasyTier FFI (含 set_port_forward 导出)
- artifacts/*/libeasytier-cli.so - EasyTier CLI（仅旧版启动器兜底用，可不下发）
- manifest.json - component and artifact versions

## Pinned sources

| Component | Repository |
| --- | --- |
| SDL3 / PCL Android patches | WMCL-Development/SDL |
| MobileGlues | WMCL-Development/MobileGlues |
| MobileGlues build helpers | WMCL-Development/MobileGlues-Build |
| SPIRV-Cross | WMCL-Development/SPIRV-Cross |
| OpenAL | WMCL-Development/OpenAL |
| LWJGL 3 | WMCL-Development/lwjgl3 |
| LWJGLX | WMCL-Development/lwjglx |
| SimpleFPEWrapper | WMCL-Development/SimpleFPEWrapper |
| EasyTier | WMCL-Development/EasyTier |

## Consumption

Launchers copy the matching files from artifacts/arm64-v8a/ into their Android
native library directory, and use include/wmcl_glfw.h for the GLFW host ABI.
Do not rebuild the GLFW shim from a launcher-local copy.

## Artifact contract

libwmcl_glfw.so exports the wmcl_glfw_* entry points and is built for Android
arm64 with 16 KiB page alignment.
