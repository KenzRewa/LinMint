# LinMint Account System (local-first)

Node.js + SQLite account registration and terminal login for Ubuntu on WSL.

## Requirements
- Ubuntu on WSL
- Node.js 18+
- npm
- build tools for better-sqlite3 if a prebuilt binary is unavailable

## Install
From Ubuntu:
```bash
sudo apt update
sudo apt install -y nodejs npm build-essential python3 make g++ curl
mkdir -p ~/linmint-account
```
Copy this account-system folder into ~/linmint-account, then:
```bash
cd ~/linmint-account
npm install --omit=dev
chmod +x start.sh cli.js
./start.sh
```
Open http://localhost:8787 and register. Account database is stored at ~/.local/share/linmint/accounts.sqlite.

## Terminal login
Create a command in Ubuntu:
```bash
sudo ln -sf "$HOME/linmint-account/cli.js" /usr/local/bin/linmint-login
```
If the symlink does not execute with Node's shebang, use:
```bash
node ~/linmint-account/cli.js login
node ~/linmint-account/cli.js status
node ~/linmint-account/cli.js logout
```
The CLI token is stored with owner-only permissions in ~/.config/linmint/session.json.

## Security and limitations
- Server binds only to 127.0.0.1; it is not exposed to the LAN or internet.
- Passwords are hashed with Node.js scrypt and a random salt.
- Session tokens are random; only SHA-256 token hashes are stored in SQLite.
- This is a single-device local account system, not a cloud identity provider. Reinstalling or deleting the local database removes accounts.
- Do not reuse an important password. Back up the local database if you need to preserve accounts.
