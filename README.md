# LinMint — Linux Milyzer Thunder

![LinMint logo](assets/linmint-logo.svg)

**Linux Milyzer Thunder** is a lightweight Debian-based Linux environment installed on Windows through WSL 2. It is a distinct LinMint distribution/root filesystem, not Ubuntu with a renamed prompt.

> LinMint is not a replacement Windows operating system. The Windows installer imports a minimal Debian root filesystem as a WSL distribution named **LinMint**. Windows remains unchanged.

## Target
- Windows 10 x64 build **19041 or newer**, or Windows 11 x64.
- Firmware virtualization enabled.
- Internet access and administrator permission.
- 4 GB RAM minimum; more is recommended.

## What the installer does
1. Checks 64-bit Windows and build 19041+.
2. Enables Windows Subsystem for Linux and Virtual Machine Platform if needed.
3. Downloads the LinMint minimal Debian root filesystem from the project's GitHub Release.
4. Imports it as a WSL 2 distribution named **LinMint**.
5. Starts first-run setup to create your Linux user.

It does **not** install Ubuntu, repartition disks, replace Windows, or change the Windows bootloader.

## Download
Open [GitHub Releases](https://github.com/KenzRewa/LinMint/releases). Download `LinMint-Setup.exe`. The installer also downloads `LinMint-rootfs-amd64.tar.gz` from the same latest release. If no release exists yet, the installer is not published.

## Install
1. Run `LinMint-Setup.exe` as Administrator.
2. If Windows requests a restart after enabling WSL features, restart and run the installer again.
3. Complete the Linux username and password prompts.
4. Open LinMint from CMD or PowerShell:

```powershell
wsl -d LinMint
```

Install developer tools when needed:

```bash
sudo apt update
sudo apt install python3 python3-pip python3-venv nodejs npm openjdk-17-jdk build-essential git curl wget nano
```

## Windows 10 build 19041 notes
The installer attempts to install Microsoft's WSL 2 kernel update automatically when it is missing. A Windows restart may still be required after enabling Windows features. If setup still reports a missing kernel component, use Microsoft's official WSL documentation to update it, restart, and run the installer again. LinMint cannot bypass firmware virtualization or Windows feature requirements.

## Build and publish
Use **Actions → Build and publish LinMint → Run workflow** on the `main` branch to build and publish the first GitHub Release (`v0.1.0`). The workflow creates a Release containing `LinMint-Setup.exe` and `LinMint-rootfs-amd64.tar.gz`. Later version tags such as `v0.1.1` publish versioned releases. Git is not required on the Windows target PC.

## Scope and status
LinMint currently targets **x86_64 Windows with WSL 2**. It is a Linux userspace environment, not a standalone kernel, Android APK, bootable ISO, or full desktop replacement. A release is ready only after its Actions run succeeds and the installer is tested on Windows 10 build 19041.

## License
See [LICENSE](LICENSE) when available.
