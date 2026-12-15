$ErrorActionPreference = 'Stop'
$Host.UI.RawUI.WindowTitle = 'LinMint 1.0.2 — Linux Milyzer Thunder'
$registered = @(& wsl.exe --list --quiet 2>$null | ForEach-Object { ([string]$_).Replace([string][char]0,'').Trim() })
if ($LASTEXITCODE -ne 0 -or -not ($registered -contains 'LinMint')) {
    Write-Host 'LinMint is not installed. Run LinMint-1.0.2.exe first.' -ForegroundColor Yellow
    Read-Host 'Press Enter to exit'
    exit 1
}
& wsl.exe -d LinMint
exit $LASTEXITCODE
