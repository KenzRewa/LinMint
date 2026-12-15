# LinMint — Linux Milyzer Thunder

**LinMint 1.0.2** is being built as an independent x86_64 Linux userspace for WSL2 using Buildroot source. It does not use Ubuntu, Debian, Alpine, or another distribution's root filesystem. WSL2 supplies the running Linux kernel; LinMint supplies its own userspace and root filesystem.

> LinMint runs inside WSL2. It is not a bootable replacement for Windows and does not ship its own WSL kernel.

## Build status

The 1.0.2 source build and Windows installer pipeline lives on the branch [feature/1.0.2-custom-linux](https://github.com/KenzRewa/LinMint/tree/feature/1.0.2-custom-linux). The workflow builds a rootfs archive and compiles `LinMint-1.0.2.exe`. Do not treat the installer as released until the Actions run succeeds and the artifact has been tested by importing it into WSL2.

[Open the 1.0.2 build workflow](https://github.com/KenzRewa/LinMint/actions/workflows/build-linmint-1.0.2.yml)

## Target system

- Windows 10 x64 build 19041 or newer / Windows 11 x64
- WSL2 and hardware virtualization enabled
- x86_64 CPU, baseline x86-64 instruction set
- 4 GB RAM minimum; CLI-only configuration

## Install when the build artifact is ready

1. Open the workflow link above and select the latest successful run.
2. Download the artifact named `LinMint-1.0.2-Windows-Installer`.
3. Extract the ZIP and run `LinMint-1.0.2.exe) as Administrator.
4. If the installer enables Windows features, restart Windows and run it again.
5. Create your Linux username and password at first launch.
6. Start LinMint from the Start menu or run:

```cmd
wsl -d LinMint
```

The installer registers a separate WSL distribution named LinMint. It does not unregister, replace, or modify an existing Ubuntu distribution.

## Included system

The build configuration selects a minimal CLI userspace, BusyBox utilities, Bash, networking tools, certificates, Git, Python 3, Node.js, Nginx, SQLite, and selected build tools. Exact package availability must be checked in the generated image. Buildroot is not an apt/dpkg package manager; the first 1.0.2 image does not promise `apt install`.

## Important compatibility notes

- WSL2 uses the Microsoft-managed Linux kernel. A normal WSL distro package cannot replace that kernel.
- The package is a custom root filesystem, not a bootable ISO or full desktop environment.
- A successful build does not prove runtime compatibility. Import and smoke tests on WSL2 are required before calling this release stable.
- No claim of “bug-free” software is made.

## Older release

LinMint 1.0.1 is an earlier Debian-based WSL environment. It is not the base of the 1.0.2 custom root filesystem.
