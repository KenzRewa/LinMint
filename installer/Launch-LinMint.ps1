$ErrorActionPreference = 'Stop'
$Host.UI.RawUI.WindowTitle = 'LinMint 1.0.0 — Linux Milyzer Thunder'
$registered = @(& wsl.exe --list --quiet 2>$null | ForEach-Object { ([string]$_).Replace([string][char]0,'').Trim() })
if ($LASTEXITCODE -ne 0 -or -not ($registered -contains 'LinMint')) {
    Write-Host 'LinMint belum terpasang.' -ForegroundColor Yellow
    Write-Host 'Jalankan LinMint-1.0.0.exe terlebih dahulu.'
    Read-Host 'Tekan Enter untuk keluar'
    exit 1
}
& wsl.exe -d LinMint
exit $LASTEXITCODE
