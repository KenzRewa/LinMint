#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
if ! command -v node >/dev/null 2>&1; then echo "Node.js belum terpasang."; exit 1; fi
mkdir -p "$HOME/.local/share/linmint"
if [ ! -d node_modules ]; then npm install --omit=dev; fi
if pgrep -f '[n]ode server.js' >/dev/null; then echo "LinMint Account sudah berjalan."; else nohup npm start > "$HOME/.local/share/linmint/account-server.log" 2>&1 & fi
for i in {1..30}; do
  if curl -fsS http://127.0.0.1:8787/api/health >/dev/null 2>&1; then
    echo "LinMint Account aktif: http://localhost:8787"
    exit 0
  fi
  sleep 1
done
echo "Server belum siap. Periksa ~/.local/share/linmint/account-server.log"
exit 1
