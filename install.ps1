#Requires -Version 5.1
<#
.SYNOPSIS
    Windows box setup - installs Oh My Posh and configures PowerShell.
.DESCRIPTION
    Downloads config files from the windowsboxsetup repo and installs
    Oh My Posh with a custom theme and PowerShell profile.
.EXAMPLE
    irm https://raw.githubusercontent.com/billfasoli/windowsboxsetup/main/install.ps1 | iex
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoBase = 'https://raw.githubusercontent.com/billfasoli/windowsboxsetup/main'

# -- Windows Terminal --
Write-Host '==> Checking for Windows Terminal...' -ForegroundColor Cyan
$wtInstalled = Get-AppxPackage -Name Microsoft.WindowsTerminal -ErrorAction SilentlyContinue
if (-not $wtInstalled) {
    winget install --id Microsoft.WindowsTerminal -e --accept-source-agreements --accept-package-agreements
    Write-Host '    Windows Terminal installed.' -ForegroundColor Green
}
else {
    Write-Host '    Windows Terminal already installed, skipping.' -ForegroundColor DarkGray
}

# -- Oh My Posh --
Write-Host '==> Installing Oh My Posh...' -ForegroundColor Cyan
if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    winget install --id JanDeDobbeleer.OhMyPosh -e --accept-source-agreements --accept-package-agreements
    # Refresh PATH so oh-my-posh is available immediately
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [System.Environment]::GetEnvironmentVariable('Path', 'User')
}
else {
    Write-Host '    Oh My Posh already installed, skipping.' -ForegroundColor DarkGray
}

# -- Nerd Font --
Write-Host '==> Installing FuraMono Nerd Font...' -ForegroundColor Cyan
$fontName = 'FuraMono Nerd Font'
$installedFonts = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
if ($installedFonts -contains $fontName) {
    Write-Host "    $fontName already installed, skipping." -ForegroundColor DarkGray
}
else {
    $fontUrl = "$repoBase/FuraMono%20Regular%20Nerd%20Font%20Complete.otf"
    $fontTmp = Join-Path $env:TEMP 'FuraMono Regular Nerd Font Complete.otf'
    Invoke-WebRequest -Uri $fontUrl -OutFile $fontTmp -UseBasicParsing

    $fontsFolder = (New-Object -ComObject Shell.Application).Namespace(0x14)
    $fontsFolder.CopyHere($fontTmp, 0x10)
    Remove-Item $fontTmp -Force -ErrorAction SilentlyContinue
    Write-Host "    $fontName installed." -ForegroundColor Green
}

# -- Oh My Posh theme --
Write-Host '==> Installing OMP theme...' -ForegroundColor Cyan
$ompDir = "$HOME\.config\oh-my-posh"
if (-not (Test-Path $ompDir)) { New-Item -ItemType Directory -Path $ompDir -Force | Out-Null }

$themeDest = Join-Path $ompDir 'theme.omp.json'
if (Test-Path $themeDest) {
    $backup = "$themeDest.bak"
    Copy-Item $themeDest $backup -Force
    Write-Host "    Backed up existing theme to $backup" -ForegroundColor DarkGray
}
Invoke-WebRequest -Uri "$repoBase/theme.omp.json" -OutFile $themeDest -UseBasicParsing
Write-Host "    Installed to $themeDest" -ForegroundColor Green

# -- PowerShell profile --
Write-Host '==> Installing PowerShell profile...' -ForegroundColor Cyan
$profileDir = Split-Path $PROFILE -Parent
if (-not (Test-Path $profileDir)) { New-Item -ItemType Directory -Path $profileDir -Force | Out-Null }

if (Test-Path $PROFILE) {
    $backup = "$PROFILE.bak"
    Copy-Item $PROFILE $backup -Force
    Write-Host "    Backed up existing profile to $backup" -ForegroundColor DarkGray
}
Invoke-WebRequest -Uri "$repoBase/Microsoft.PowerShell_profile.ps1" -OutFile $PROFILE -UseBasicParsing
Write-Host "    Installed to $PROFILE" -ForegroundColor Green

# -- Regenerate OMP init cache --
Write-Host '==> Generating OMP init cache...' -ForegroundColor Cyan
$ompCache = Join-Path $ompDir 'init.ps1'
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config $themeDest | Set-Content $ompCache
    Write-Host '    Cache generated.' -ForegroundColor Green
}
else {
    Write-Host '    oh-my-posh not found in PATH. Restart your terminal and run:' -ForegroundColor Yellow
    Write-Host '    oh-my-posh init pwsh --config $ompConfig | Set-Content $ompCache' -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'Done! Restart PowerShell to activate the new configuration.' -ForegroundColor Cyan
