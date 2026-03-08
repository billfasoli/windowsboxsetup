# Windows Box Setup

One-touch installer for my Windows terminal environment.

## Quick Install

```powershell
irm https://raw.githubusercontent.com/billfasoli/windowsboxsetup/main/install.ps1 | iex
```

## What It Does

- Installs **Windows Terminal** via winget (if not already installed)
- Installs **Oh My Posh** via winget (if not already installed)
- Installs **FuraMono Nerd Font** for terminal icon support
- Deploys a custom OMP theme (`theme.omp.json`)
- Configures the **PowerShell profile** with:
  - OMP prompt with cached init for fast startup
  - PSReadLine autosuggestions from history
  - Snazzy syntax highlighting colors

## Files

| File | Description |
|------|-------------|
| `theme.omp.json` | Oh My Posh theme (user@host, path, git status, execution time) |
| `Microsoft.PowerShell_profile.ps1` | PowerShell profile with OMP init and PSReadLine config |
| `Fura Mono Regular Nerd Font Complete.otf` | FuraMono Nerd Font |
| `install.ps1` | Automated setup script |

## Post-Install

- Restart PowerShell to activate
