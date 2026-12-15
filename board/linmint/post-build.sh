#!/bin/sh
set -eu
TARGET="$1"
chmod 0755 "$TARGET/usr/local/sbin/linmint-first-run" "$TARGET/etc/linmint-wsl-boot"
chown -R 0:0 "$TARGET/etc" "$TARGET/usr/local/sbin"
chmod 0644 "$TARGET/etc/wsl.conf" "$TARGET/etc/wsl-distribution.conf" "$TARGET/etc/os-release" "$TARGET/etc/passwd" "$TARGET/etc/group"
chmod 0600 "$TARGET/etc/shadow"
echo "%wheel ALL=(ALL:ALL) ALL" > "$TARGET/etc/sudoers"
chmod 0440 "$TARGET/etc/sudoers"
rm -f "$TARGET/etc/resolv.conf"
mkdir -p "$TARGET/root" "$TARGET/var/lib/linmint" "$TARGET/tmp" "$TARGET/run"
chmod 1777 "$TARGET/tmp"
