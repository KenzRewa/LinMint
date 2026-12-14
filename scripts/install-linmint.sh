#!/usr/bin/env bash
set -Eeuo pipefail
REPO_URL="https://github.com/KenzRewa/LinMint.git"
INSTALL_DIR="${HOME}/.local/share/linmint"
BIN_DIR="${HOME}/.local/bin"
mkdir -p "$INSTALL_DIR" "$BIN_DIR"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "https://raw.githubusercontent.com/KenzRewa/LinMint/main/linmint" -o "$INSTALL_DIR/linmint"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$INSTALL_DIR/linmint" "https://raw.githubusercontent.com/KenzRewa/LinMint/main/linmint"
else
  echo "Install curl or wget first: sudo apt-get update && sudo apt-get install -y curl" >&2
  exit 1
fi
chmod 0755 "$INSTALL_DIR/linmint"
ln -sfn "$INSTALL_DIR/linmint" "$BIN_DIR/linmint"
PROFILE_LINE='export PATH="$HOME/.local/bin:$PATH"'
for profile in "$HOME/.bashrc" "$HOME/.profile"; do
  touch "$profile"
  grep -Fqx "$PROFILE_LINE" "$profile" || printf '\n%s\n' "$PROFILE_LINE" >> "$profile"
done
export PATH="$BIN_DIR:$PATH"
echo "LinMint installed. Open a new shell or run: source ~/.bashrc"
linmint help
