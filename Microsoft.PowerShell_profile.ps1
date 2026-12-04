# My_PowerShell_config profile
# This file is installed into the PowerShell profile directory.
# The installer copies myprofile.omp.json beside this file, so $PSScriptRoot is portable.

# Aliases (only define commands that make sense for this environment).
Set-Alias -Name tt -Value tree -ErrorAction SilentlyContinue
Set-Alias -Name ll -Value Get-ChildItem -ErrorAction SilentlyContinue
Set-Alias -Name g -Value git -ErrorAction SilentlyContinue
if (Get-Command nvim -ErrorAction SilentlyContinue) {
    Set-Alias -Name vim -Value nvim -ErrorAction SilentlyContinue
}

# Oh My Posh prompt. Keep startup usable if Oh My Posh or the theme is missing.
$omp = Get-Command oh-my-posh -ErrorAction SilentlyContinue
$ompTheme = Join-Path $PSScriptRoot 'myprofile.omp.json'
if ($omp -and (Test-Path -LiteralPath $ompTheme)) {
    oh-my-posh init pwsh --config $ompTheme | Invoke-Expression
}

function whereis {
    param([Parameter(Mandatory, Position=0)][string]$CommandName)
    Get-Command -Name $CommandName -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue
}

# Optional terminal icons module.
if (Get-Module -ListAvailable -Name Terminal-Icons) {
    Import-Module Terminal-Icons -ErrorAction SilentlyContinue
}

# PSReadLine is included with modern PowerShell, but guard optional settings.
if (Get-Module -ListAvailable -Name PSReadLine) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue
    if (Get-Command Set-PSReadLineKeyHandler -ErrorAction SilentlyContinue) {
        Set-PSReadLineKeyHandler -Key Tab -Function Complete -ErrorAction SilentlyContinue
    }
    if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
        Set-PSReadLineOption -PredictionViewStyle ListView -ErrorAction SilentlyContinue
    }
}

# Run Fastfetch only if installed.
if (Get-Command fastfetch -ErrorAction SilentlyContinue) {
    fastfetch
}

function tools {
    $patterns = 'fastfetch','fd','fdfind','rg','fzf','git','yazi','zoxide','jq','nvim','oh-my-posh'
    foreach ($name in $patterns) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) {
            [pscustomobject]@{ Name = $name; Path = $cmd.Source }
        }
    }
}

function reload {
    . $PROFILE
}

function config {
    if (Get-Command nvim -ErrorAction SilentlyContinue) {
        nvim $PROFILE
    } else {
        notepad $PROFILE
    }
}
