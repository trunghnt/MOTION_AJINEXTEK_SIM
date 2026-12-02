# Ajinextek AXL SDK

This folder contains the AXL SDK files copied from `ReleaseFiles/AXL(Library)`.
The release notes identify the AXL library as version 5.1.0.3.

## Layout

- `include/c-cpp/`: C/C++ API headers. Add this directory to the compiler include path.
- `bindings/csharp/`: Ajinextek C# P/Invoke declarations for `AXL.dll`.
- `bindings/vb-net/`, `bindings/vb6/`, `bindings/delphi/`: vendor API bindings for those languages.
- `dynamic-link/`: C++ sample sources for loading AXL functions dynamically. These files include `stdafx.h`, which must come from the consuming Visual Studio project.
- `binaries/x86/link/AXL.lib` and `binaries/x64/link/AXL.lib`: import libraries for native C/C++ linking.
- `binaries/x86/runtime/` and `binaries/x64/runtime/`: native runtime DLLs. Match the directory to the application's process architecture.
- `compiler-support/`: C++Builder import-library utility and vendor alarm definition files.
- `legacy/v4.33/`: older `EzBasic.dll`, kept separate from the current runtime files.

## C/C++ integration

1. Add `include/c-cpp/` to the project's include directories.
2. Link `binaries/x64/link/AXL.lib` for an x64 application, or `binaries/x86/link/AXL.lib` for x86.
3. Place the matching architecture's `AXL.dll` from `binaries/<architecture>/runtime/` beside the application executable or in its DLL search path.
4. Include the relevant vendor headers, such as `AXL.h`, `AXM.h`, `AXD.h`, `AXA.h`, and `AXC.h`, as needed by the APIs used.

## C# integration

Use the declarations in `bindings/csharp/` or define P/Invoke declarations against `AXL.dll`. Deploy the matching `AXL.dll` beside the application. The application's target architecture must match the native DLL; an Any CPU build should be configured deliberately to avoid loading the wrong architecture.

`EzBasicAxl.dll` is also included in each runtime folder for vendor components that depend on it. `EzBasic.dll` under `legacy/v4.33/` is a separate older library and should only be used by a project that explicitly requires that version.

## Simulation boundary

AXL exposes calls for initializing the library, discovering boards, and controlling Ajinextek devices. These SDK files do not provide a virtual board or hardware simulator. A UI-only simulator should put the vendor calls behind an application-owned interface and provide a mock/simulation implementation; use the AXL implementation when connecting to supported hardware. Real hardware use may also require the matching Ajinextek device driver installed on the target machine.

Only the AXL SDK is copied here. The EzSoftware applications, driver installers, firmware images, and EtherCAT ESI device-description files remain in their original folders.