#!/usr/bin/env bash
set -Eeuo pipefail
if ! command -v apt-get >/dev/null 2>&1; then
  echo "LinMint developer tools require a Debian-based LinMint environment." >&2
  exit 1
fi
echo "Updating LinMint package lists..."
sudo apt-get update
echo "Installing optional developer tools..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  python3 python3-pip python3-venv \
  openjdk-17-jdk-headless \
  build-essential gcc g++ make cmake pkg-config \
  nodejs npm git curl wget ca-certificates unzip zip nano
echo
echo "Installed tool versions:"
python3 --version
java -version
javac -version
gcc --version | head -n 1
g++ --version | head -n 1
node --version
npm --version
echo
echo "LinMint developer tools are ready."
