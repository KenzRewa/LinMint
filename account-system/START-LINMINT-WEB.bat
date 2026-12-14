@echo off
setlocal
title LinMint Account
where wsl.exe >nul 2>nul
if errorlevel 1 (
  echo WSL tidak ditemukan. Instal WSL dan Ubuntu terlebih dahulu.
  pause
  exit /b 1
)
wsl.exe -d Ubuntu -- bash -lc "cd ~/linmint-account && chmod +x start.sh && ./start.sh"
if errorlevel 1 (
  echo Gagal menyalakan server LinMint di Ubuntu.
  pause
  exit /b 1
)
start "" http://localhost:8787
endlocal
