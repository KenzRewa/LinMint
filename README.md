# LinMint — Linux Milyzer Thunder

![LinMint logo](assets/linmint-logo.svg)

**Linux Milyzer Thunder** is a lightweight Debian-based Linux environment installed on Windows through WSL 2. It is a distinct LinMint distribution/root filesystem, not Ubuntu with a renamed prompt.

> LinMint is not a replacement Windows operating system. It runs as a WSL distribution; Windows remains unchanged.

## Target
- Windows 10 x64 build **19041 or newer**, or Windows 11 x64.
- Firmware virtualization enabled for WSL 2.
- Internet access and administrator permission for initial WSL setup.
- 4 GB RAM minimum; more is recommended.

## Download
Open [GitHub Releases](https://github.com/KenzRewa/LinMint/releases). Releases are intended to contain:
- `LinMint.wsl` — direct WSL distribution package.
- `LinMint-Setup.exe` — legacy guided installer for systems using WSL import.
- `LinMint-rootfs-amd64.tar.gz` — raw root filesystem archive.

A release is not ready until its GitHub Actions workflow succeeds and the assets appear on the Releases page.

## Install using the WSL package
The `.wsl` distribution format requires **WSL 2.4.4 or newer**. On Windows 10 build 19041, install/update the WSL package from Microsoft first if needed. Check the installed WSL version:

```cmd
wsl --version
```

If the version is 2.4.4 or newer, download `LinMint.wsl`, then run:

```cmd
wsl --install --from-file "%USERPROFILE%\\Downloads\\LinMint.wsl"
```

The package metadata registers the distribution with the default name **LinMint**. On first launch, LinMint asks you to create a Linux username and password. Then launch it with:

```cmd
wsl -d LinMint
```

You can also double-click `LinMint.wsl` in File Explorer on supported WSL versions.

## Legacy installation using the EXE
For systems that do not support the `.wsl` package format, use `LinMint-Setup.exe` if it is available in the release. Run it as Administrator. It enables required Windows features, imports the Debian root filesystem as `LinMint`, and starts first-run user setup. A Windows restart may be required.

The EXE route uses WSL import and is separate from the newer `.wsl` installation experience.

## Optional developer tools
After LinMint starts, install tools as needed:

```bash
sudo apt update
sudo apt install python3 python3-pip python3-venv nodejs npm default-jdk build-essential git curl wget nano
```

## Windows 10 build 19041 notes
Windows 10 build 19041 supports WSL 2 when the required Windows features, virtualization, and WSL 2 kernel are available. The newer `.wsl` package workflow additionally requires WSL 2.4.4 or newer. If `wsl --version` is unavailable or reports an older/inbox version, use the legacy EXE/import route or update WSL from Microsoft's official instructions.

LinMint cannot bypass firmware virtualization or Windows feature requirements.

## Build and publish
Use **Actions → Build and publish LinMint → Run workflow** on the `main` branch. The workflow builds a minimal Debian root filesystem, adds the WSL distribution metadata, creates `LinMint.wsl`, compiles the Windows EXE, and publishes the assets to the GitHub Release when run in release mode. Git is not required on the Windows target PC.

## Scope and status
LinMint targets **x86_64 Windows with WSL 2**. It is a Linux userspace environment, not a standalone kernel, Android APK, bootable ISO, or full desktop replacement. The `.wsl` package must be tested on Windows 10 build 19041 with a current WSL package before claiming compatibility.

## License
See [LICENSE](LICENSE) when available.
