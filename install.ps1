#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$packageId = 'JanDeDobbeleer.OhMyPosh'
$profilePath = $PROFILE
$profileDirectory = Split-Path -Parent $profilePath
$themeSource = Join-Path $PSScriptRoot 'myprofile.omp.json'
$profileSource = Join-Path $PSScriptRoot 'Microsoft.PowerShell_profile.ps1'

function Write-Info([string]$Message) { Write-Host "[INFO] $Message" -ForegroundColor Cyan }
function Write-Warn([string]$Message) { Write-Host "[WARN] $Message" -ForegroundColor Yellow }
function Write-Ok([string]$Message) { Write-Host "[ OK ] $Message" -ForegroundColor Green }
function Ask-YesNo([string]$Message) {
    $answer = Read-Host "$Message [y/N]"
    return $answer -match '^(y|yes)$'
}

if ($PSVersionTable.PSVersion.Major -lt 7) {
    throw 'PowerShell 7 or newer is required. Start pwsh and run this script again.'
}
if (-not $IsWindows) {
    throw 'This installer is intended for Windows.'
}
if (-not (Test-Path -LiteralPath $themeSource)) {
    throw "Theme file not found: $themeSource"
}
if (-not (Test-Path -LiteralPath $profileSource)) {
    throw "Profile template not found: $profileSource"
}

Write-Host "`nMy_PowerShell_config installer" -ForegroundColor Magenta
Write-Info "PowerShell: $($PSVersionTable.PSVersion)"
Write-Info "Profile: $profilePath"

# Detect Oh My Posh before attempting any install. Never auto-uninstall or force-reinstall.
$ompCommand = Get-Command oh-my-posh -ErrorAction SilentlyContinue
$wingetCommand = Get-Command winget -ErrorAction SilentlyContinue
$wingetListOutput = @()
$wingetHasPackage = $false

if ($wingetCommand) {
    try {
        $wingetListOutput = & winget list --id $packageId --exact --source winget 2>$null
        $wingetHasPackage = ($LASTEXITCODE -eq 0) -and (($wingetListOutput -join "`n") -match [regex]::Escape($packageId))
    } catch {
        Write-Warn "Could not query Winget registration: $($_.Exception.Message)"
    }
}

if ($ompCommand) {
    $ompVersion = (& oh-my-posh version 2>$null | Select-Object -First 1)
    $ompSource = if ($ompCommand.Source) { $ompCommand.Source } else { $ompCommand.Name }
    Write-Ok "Oh My Posh already exists: $ompSource (version $ompVersion). Skipping install to avoid duplicates."
} elseif ($wingetHasPackage) {
    Write-Warn "Winget lists Oh My Posh, but no executable is available on PATH. Skipping installation to avoid creating a duplicate."
    Write-Warn "Open a new terminal and check: winget list --id $packageId --exact"
} else {
    if (-not $wingetCommand) {
        Write-Warn 'Winget was not found. Install/repair App Installer or install Oh My Posh manually, then rerun this script.'
    } elseif (Ask-YesNo 'Oh My Posh was not detected. Install it with Winget now?') {
        Write-Info 'Installing Oh My Posh with Winget...'
        & winget install --id $packageId --exact --source winget
        if ($LASTEXITCODE -ne 0) {
            Write-Warn "Winget returned exit code $LASTEXITCODE. Review its output before retrying."
        } else {
            Write-Ok 'Winget installation command completed. You may need to restart the terminal for PATH changes.'
        }
    } else {
        Write-Warn 'Skipped Oh My Posh installation. The profile will still be installable, but the custom prompt will remain inactive until Oh My Posh is available.'
    }
}

# Copy theme next to the profile, using a backup if a file with the same name already exists.
New-Item -ItemType Directory -Path $profileDirectory -Force | Out-Null
$themeDestination = Join-Path $profileDirectory 'myprofile.omp.json'
if (Test-Path -LiteralPath $themeDestination) {
    $themeBackup = "$themeDestination.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -LiteralPath $themeDestination -Destination $themeBackup
    Write-Info "Existing theme backed up to: $themeBackup"
}
Copy-Item -LiteralPath $themeSource -Destination $themeDestination -Force
Write-Ok "Theme copied to: $themeDestination"

# Offer optional Scoop CLI tools.
if (Ask-YesNo 'Install the optional CLI tools (fastfetch, fd, ripgrep, fzf, git, yazi, zoxide, jq) with Scoop?') {
    $scoopCommand = Get-Command scoop -ErrorAction SilentlyContinue
    if (-not $scoopCommand) {
        if (Ask-YesNo 'Scoop is not installed. Install Scoop using its official bootstrap command?') {
            Write-Warn 'The official Scoop bootstrap downloads and executes a remote script. Review Scoop documentation if you want to inspect it first.'
            if (Ask-YesNo 'Proceed with Scoop bootstrap now?') {
                try {
                    Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
                    Invoke-RestMethod -Uri 'https://get.scoop.sh' | Invoke-Expression
                } catch {
                    Write-Warn "Scoop bootstrap failed: $($_.Exception.Message)"
                }
            }
        }
    }

    if (Get-Command scoop -ErrorAction SilentlyContinue) {
        $toolsToInstall = @('fastfetch','fd','ripgrep','fzf','git','yazi','zoxide','jq')
        foreach ($tool in $toolsToInstall) {
            Write-Info "Installing/checking Scoop package: $tool"
            & scoop install $tool
            if ($LASTEXITCODE -ne 0) {
                Write-Warn "Scoop could not install/check '$tool' (exit code $LASTEXITCODE). You can retry manually."
            }
        }
    } else {
        Write-Warn 'Scoop is not available. Skipped optional CLI tools.'
    }
} else {
    Write-Info 'Skipped optional Scoop tools.'
}

# Replace profile only after a timestamped backup and explicit confirmation.
$replaceProfile = $false
if (Test-Path -LiteralPath $profilePath) {
    $profileBackup = "$profilePath.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -LiteralPath $profilePath -Destination $profileBackup
    Write-Info "Existing profile backed up to: $profileBackup"
    $replaceProfile = Ask-YesNo 'Replace the existing profile with this repository profile? Your backup will remain available.'
} else {
    $replaceProfile = Ask-YesNo 'Create a new PowerShell profile using this repository configuration?'
}

if ($replaceProfile) {
    Copy-Item -LiteralPath $profileSource -Destination $profilePath -Force
    Write-Ok "Profile installed to: $profilePath"
} else {
    Write-Warn 'Profile was not changed. Your existing profile remains untouched; the theme was copied beside it.'
}

Write-Host ''
if ($replaceProfile) {
    Write-Ok 'Setup finished. Close and reopen PowerShell 7 to load the profile.'
} else {
    Write-Info 'Setup finished without changing the existing profile.'
}
Write-Info 'Verify Oh My Posh with: oh-my-posh version'
Write-Info 'Verify the selected executable with: Get-Command oh-my-posh -All'
