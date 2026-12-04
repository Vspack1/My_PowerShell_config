# My PowerShell Config

A Windows PowerShell 7+ setup with a Linux-inspired, CLI-focused
workflow.

<figure>
<img
src="https://github.com/user-attachments/assets/0b0b9fde-e04c-4f43-876e-cfa236110870"
alt="Terminal preview" />
<figcaption aria-hidden="true">Terminal preview</figcaption>
</figure>

## Features

- Oh My Posh prompt with a custom theme
- Fastfetch system summary on startup (when installed)
- Handy aliases and helper functions
- `tools` command to list common CLI tools
- Optional Scoop-based CLI tool workflow
- Backup-first installer that asks before replacing an existing
  PowerShell profile

## Requirements

- Windows 10 or Windows 11
- PowerShell 7+
- Git (to clone this repository)
- Windows Terminal recommended
- A Nerd Font recommended for prompt icons (for example, CaskaydiaCove
  Nerd Font)

## Quick start

Open PowerShell 7 (not Windows PowerShell 5.1), then run:

``` powershell
git clone https://github.com/Vspack1/My_PowerShell_config.git
Set-Location .\My_PowerShell_config
.\install.ps1
```

The installer: 1. Checks the environment and detects an existing Oh My
Posh installation before attempting to install it. 2. Uses Winget for Oh
My Posh only if no existing executable or Winget package is detected. 3.
Copies the custom theme next to the PowerShell profile. 4. Backs up an
existing profile before offering to replace it. 5. Offers to install
optional CLI tools through Scoop.

Review `install.ps1` before running it. The script does not
intentionally remove an existing Oh My Posh installation, delete user
files, or silently overwrite an existing profile.

If script execution is blocked for this session, you can run:

``` powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

This changes the policy only for the current PowerShell process.

## What gets installed?

### Required for the custom prompt

- [Oh My Posh](https://ohmyposh.dev/) — installed through Winget if no
  existing installation is detected.
- `myprofile.omp.json` — copied into the same directory as `$PROFILE`.

### Optional CLI tools

If you accept the installer prompt, it can install Scoop (if missing)
and these tools:

- `fastfetch` — system information
- `fd` — friendlier file finder
- `ripgrep` (`rg`) — fast text search
- `fzf` — fuzzy finder
- `git` — version control
- `yazi` — terminal file manager
- `zoxide` — smarter directory navigation
- `jq` — JSON processor

Scoop installation is optional. If you decline, the profile still loads;
`fastfetch` runs only when available.

### PowerShell modules

The profile checks whether `Terminal-Icons` is available before
importing it. `PSReadLine` is normally included with modern PowerShell;
its options are applied only when the relevant commands are available.

## Installer behavior and safety

- If `$PROFILE` already exists, the installer creates a timestamped
  backup before asking whether to replace it.
- If you decline profile replacement, your existing profile is left
  untouched. The theme can still be copied, but the new configuration is
  not activated.
- Existing Oh My Posh executables or Winget registrations are detected
  to reduce the risk of duplicate installations. The installer does not
  automatically uninstall or migrate installations made by MSI, Scoop,
  Chocolatey, or other methods.
- If Oh My Posh is already installed but `winget upgrade` reports that
  the installer technology differs, resolve that installation
  separately; do not repeatedly run the installer or uninstall packages
  blindly.
- No administrator privileges should be needed for normal per-user
  profile configuration. Installing some packages may depend on the
  package manager and its current manifest.

## Usage

After installation, open a new PowerShell 7 session.

| Command             | Description                                                   |
|---------------------|---------------------------------------------------------------|
| `fastfetch`         | Show system information (if installed)                        |
| `tools`             | List common CLI tools found on `PATH`                         |
| `whereis <command>` | Show the resolved path for a command                          |
| `reload`            | Reload the current profile                                    |
| `config`            | Open the PowerShell profile in Neovim, if `nvim` is installed |

Aliases included in the profile:

- `ll` → `Get-ChildItem` / `ls`
- `tt` → `tree`
- `g` → `git`
- `vim` → `nvim`

If an alias target is not installed, that alias will not be useful until
the corresponding program is available.

## Update Oh My Posh

Use Winget for an installation that Winget manages:

``` powershell
winget upgrade --id JanDeDobbeleer.OhMyPosh --exact --source winget
```

Then restart PowerShell and verify:

``` powershell
oh-my-posh version
Get-Command oh-my-posh | Select-Object -ExpandProperty Source
```

If Winget says the install technology differs, multiple installation
methods may have been used over time. Check
`winget list --id JanDeDobbeleer.OhMyPosh --exact` and
`Get-Command oh-my-posh -All` before changing anything. This project
intentionally avoids automatic uninstalls to protect existing setups.

## Files

- `install.ps1` — interactive, backup-first setup script
- `Microsoft.PowerShell_profile.ps1` — profile configuration
- `myprofile.omp.json` — custom Oh My Posh theme
- `Modules/` — optional custom modules, if present

## Restore your previous profile

The installer prints the backup path when it creates one. To restore it,
close PowerShell, then copy the backup over the profile path shown by:

``` powershell
$PROFILE
```

Example (replace the paths with the actual paths shown on your machine):

``` powershell
Copy-Item "$PROFILE.backup-YYYYMMDD-HHMMSS" $PROFILE -Force
```

## Scope

This repository configures the shell and CLI tools. It does not install
or configure GUI applications or change Windows Terminal appearance
settings automatically.
