# LinMint 1.0.2 — Custom Linux Architecture

## Product definition

LinMint 1.0.2 is intended to be an independently assembled Linux distribution userspace for Windows Subsystem for Linux 2. It is not Ubuntu, Debian, Alpine, Fedora, Arch, or a renamed derivative of one of those distributions.

WSL2 supplies and manages the Linux kernel. A WSL distribution package supplies the Linux root filesystem and WSL distribution metadata. Therefore LinMint must not ship or replace a kernel/initramfs inside its WSL rootfs.

## Build approach

Use a reproducible Linux From Scratch (LFS)-style source build for the base userspace:
- GNU toolchain and glibc
- Linux API headers (headers only; WSL supplies the running kernel)
- bash, coreutils, findutils, grep, sed, gawk, tar, gzip, xz
- util-linux, procps-ng, iproute2, iputils
- shadow, passwd, sudo, ca-certificates
- OpenSSH client, curl, wget
- a LinMint-owned identity, release metadata, shell profile, and first-boot account setup

Do not use debootstrap, Ubuntu/Debian rootfs archives, Alpine minirootfs, or a container export from another distribution as the LinMint base.

## Developer toolchain

The Pro Builder layer should be built and tested as a separate layer over the base:
- Node.js and npm
- Python 3 and venv/pip
- Git
- PHP and Composer
- SQLite
- Nginx
- GCC/G++, make, CMake, pkg-config
- optional PostgreSQL client

Package versions must be pinned and checksummed. The build must fail closed if a source checksum or signature verification fails. Do not promise an online package manager until a signed repository format and upgrade/rollback behavior are implemented.

## WSL compatibility contract

The generated rootfs must:
- contain /etc/passwd with root UID 0 and no pre-populated password hashes in /etc/shadow;
- include /etc/wsl.conf and /etc/wsl-distribution.conf, owned by root:root with mode 0644;
- omit /etc/resolv.conf so WSL can generate it;
- omit a Linux kernel and initramfs;
- include a working default user and first-launch setup;
- be importable using wsl.exe --import LinMint <install-dir> <rootfs.tar> --version 2;
- pass smoke tests after import: shell startup, UID, DNS, networking, Windows interop, /mnt/c access, Node, Python, compiler, and Nginx configuration validation.

Microsoft's custom distribution guidance is the compatibility reference:
https://learn.microsoft.com/windows/wsl/build-custom-distro

## Release gates

A release must not be published until:
1. Source archives and signatures/checksums are verified.
2. The rootfs builds from a clean runner with pinned inputs.
3. WSL metadata and filesystem ownership/modes are validated.
4. The tar archive imports into a clean WSL2 instance.
5. Smoke tests pass for the base and developer toolchain.
6. The Windows installer parses and packages the exact tested rootfs.
7. The installer is tested on the minimum supported Windows/WSL version.

A successful compile alone is not proof of a bug-free WSL installation. The project must report known limitations and test coverage honestly.

## Size and hardware

The 150 MB figure is a minimum desired installer size, not a quality metric. A real compiler and multi-language developer environment can make the installed rootfs substantially larger. Keep build artifacts and installer compression measured separately. Target x86_64 WSL2; do not include GUI desktop stacks or Docker Engine by default on a 4 GB RAM machine.
