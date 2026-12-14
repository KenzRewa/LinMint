#!/usr/bin/env bash
set -Eeuo pipefail
command -v node >/dev/null 2>&1 || { echo "Node.js belum ada. Pasang Node.js terlebih dahulu."; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "npm belum ada."; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "Pasang curl: sudo apt install curl"; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "Perintah tar tidak tersedia."; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo "Mengunduh LinMint Account System..."
curl -fL "https://codeload.github.com/KenzRewa/LinMint/tar.gz/refs/heads/main" -o "$TMP/repo.tar.gz"
tar -xzf "$TMP/repo.tar.gz" -C "$TMP"
SRC="$(find "$TMP" -type d -path '*/account-system' -print -quit)"
[ -n "$SRC" ] || { echo "Folder account-system tidak ditemukan di arsip."; exit 1; }
mkdir -p "$HOME/linmint-account" "$HOME/.local/bin" "$HOME/.local/share/linmint"
cp -a "$SRC/." "$HOME/linmint-account/"
cd "$HOME/linmint-account"
npm install --omit=dev
chmod +x start.sh cli.js
ln -sfn "$HOME/linmint-account/cli.js" "$HOME/.local/bin/linmint-login"
PROFILE_LINE='export PATH="$HOME/.local/bin:$PATH"'
touch "$HOME/.bashrc"
grep -Fqx "$PROFILE_LINE" "$HOME/.bashrc" || printf '\n%s\n' "$PROFILE_LINE" >> "$HOME/.bashrc"
echo
echo "LinMint Account terpasang."
echo "Jalankan: source ~/.bashrc"
echo "Lalu: cd ~/linmint-account && ./start.sh"
echo "Login terminal: linmint-login"
