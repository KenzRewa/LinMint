# LinMint 1.0.2 — Linux Milyzer Thunder

This branch builds an independent x86_64 Linux userspace for WSL2 from Buildroot source. It does not use an Ubuntu, Debian, Alpine, or other distribution root filesystem. WSL2 supplies the running Linux kernel; LinMint supplies its own root filesystem.

## Build

The GitHub Actions workflow downloads the pinned Buildroot 2026.11 release, applies `buildroot/linmint_x86_64_defconfig`, builds the root filesystem, validates WSL metadata, packages a tar archive, and compiles a Windows installer.

Buildroot is a source-based root filesystem build system, not a general-purpose apt replacement. The initial LinMint image has no apt/dpkg package manager. Package availability depends on the selected Buildroot configuration.

## Install

Download `LinMint-1.0.2.exe` from the workflow artifact or GitHub Release after CI succeeds. Run as Administrator. If Windows features need enabling, restart and run the installer again. The installer imports a separate WSL2 distro named LinMint and does not remove or modify Ubuntu.

First launch prompts for a Linux username and password. Launch later with:

```cmd
wsl -d LinMint
```

## Hardware

x86_64 Windows with WSL2. A 4 GB RAM system should use the CLI environment; no desktop GUI or Docker Engine is included.

## Status

A successful build does not by itself prove runtime compatibility. The WSL2 import and smoke tests must pass before publishing a stable release. This project does not claim to be bug-free.
