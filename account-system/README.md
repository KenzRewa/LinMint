# LinMint Account System

Node.js + SQLite local account registration and terminal login for Ubuntu on WSL.

## Requirements
- Ubuntu on WSL
- Node.js 18+ and npm
- curl, tar, build-essential, Python 3 and make (needed if better-sqlite3 must compile locally)

## Install from Ubuntu
First ensure the LinMint developer tools are installed. Then run:
```bash
sudo apt update
sudo apt install -y curl tar build-essential python3 make g++
curl -fsSL https://raw.githubusercontent.com/KenzRewa/LinMint/main/account-system/install.sh | bash
source ~/.bashrc
```
The installer downloads the project archive without requiring Git, installs npm dependencies, and creates the `linmint-login` command.

## Start and register
```bash
cd ~/linmint-account
./start.sh
```
Open http://localhost:8787 in your browser and register. The account database is stored at ~/.local/share/linmint/accounts.sqlite.

## Terminal login
```bash
linmint-login
linmint-login status
linmint-login logout
```
The CLI token is stored with owner-only permissions in ~/.config/linmint/session.json.

## Windows launcher
After installation, copy `START-LINMINT-WEB.bat` from the repository's `account-system` folder to Windows and double-click it. It expects the WSL distribution name Ubuntu and the installed folder ~/linmint-account.

## Security and limitations
- Server binds only to 127.0.0.1; it is not exposed to the LAN or internet.
- Passwords are hashed with Node.js scrypt and a random salt.
- Session tokens are random; only SHA-256 token hashes are stored in SQLite.
- This is a single-device local account system, not a cloud identity provider. Reinstalling or deleting the local database removes accounts.
- Use a unique password; back up the local database if you need to preserve accounts.
