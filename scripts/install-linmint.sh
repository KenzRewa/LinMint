#!/usr/bin/env bash
set -Eeuo pipefail

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This installer currently supports Ubuntu/Debian WSL only." >&2
  exit 1
fi

echo "Updating Ubuntu packages..."
sudo apt-get update

echo "Installing Python, Java, C/C++, Node.js and common developer tools..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  python3 python3-pip python3-venv python-is-python3 \
  openjdk-17-jdk \
  build-essential gcc g++ make cmake pkg-config \
  nodejs npm \
  git curl wget ca-certificates unzip zip nano

echo
echo "Installed tool versions:"
python3 --version
python3 -m pip --version || true
java -version
javac -version
gcc --version | head -n 1
g++ --version | head -n 1
node --version
npm --version
echo
echo "LinMint developer environment is ready."
echo "Use standard commands: python, python3, pip, java, javac, gcc, g++, make, cmake, node, npm."
