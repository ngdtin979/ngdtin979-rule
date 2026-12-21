---
name: 4gauto-api
description: Configure, update, inspect, or remove the 4gauto.fun API key for agy-4gauto and sync /v1/models. Use when the user invokes /4gauto-api or asks to set, rotate, check, or clear their API key. Don't use for Google Account login or general Antigravity settings.
---
# 4gauto.fun API Key Manager (`/4gauto-api`)

Use this skill to manage the API key for `agy-4gauto` without exposing the key in chat logs, `MEMORY.md`, `/sdcard/`, or Git.

## Instructions

Determine the user's intent from the arguments passed after `/4gauto-api`:

**Command spelling by platform.** Every command in this skill has two spellings. Use the one that matches the running platform; mixing them fails with exit 127 on Windows.

- Linux, macOS, Termux: `~/.local/bin/agy-4gauto <command>`
- Windows PowerShell 5.1: `agy-4gauto <command>` (resolves `%USERPROFILE%\.local\bin\agy-4gauto.cmd`; that directory must be on `PATH`)

1. **Key provided (`sk-...`)**:
   - Ensure `~/.local/bin/agy-4gauto` is installed. If missing and `~/.config/ngdtin979-rule/scripts/agy-4gauto` exists, install it with the four commands below. On Windows use the `agy-4gauto.ps1` and `agy-4gauto.cmd` pair instead of the POSIX script:
     ```bash
     mkdir -p ~/.local/share/agy-4gauto-proxy ~/.local/bin
     cp ~/.config/ngdtin979-rule/scripts/fourgauto_models_filler.py ~/.local/share/agy-4gauto-proxy/fourgauto_models_filler.py
     cp ~/.config/ngdtin979-rule/scripts/agy_4gauto_proxy.py ~/.local/share/agy-4gauto-proxy/agy_4gauto_proxy.py
     cp ~/.config/ngdtin979-rule/scripts/agy-4gauto ~/.local/bin/agy-4gauto
     chmod 755 ~/.local/bin/agy-4gauto
     ```
     On Windows PowerShell 5.1 the equivalent install is:
     ```powershell
     $Repo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
     $ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-4gauto-proxy"
     $BinDir = Join-Path $env:USERPROFILE ".local\bin"
     New-Item -ItemType Directory -Force -Path $ShareDir, $BinDir | Out-Null
     Copy-Item (Join-Path $Repo "scripts\fourgauto_models_filler.py") $ShareDir -Force
     Copy-Item (Join-Path $Repo "scripts\agy_4gauto_proxy.py") $ShareDir -Force
     Copy-Item (Join-Path $Repo "scripts\agy-4gauto.ps1") $ShareDir -Force
     Copy-Item (Join-Path $Repo "scripts\agy-4gauto.cmd") $BinDir -Force
     ```
   - Save the key via stdin (never pass it as a CLI argument so it stays out of process listings):
     ```bash
     printf '%s\n' '<USER_KEY>' | ~/.local/bin/agy-4gauto set-key
     ```
     ```powershell
     '<USER_KEY>' | agy-4gauto set-key --no-sync
     ```
   - Verify filled models with the sync gate, not the model listing:
     ```bash
     ~/.local/bin/agy-4gauto key-status
     ```
     ```powershell
     agy-4gauto key-status
     ```
     `MODELS_COUNT` greater than 0 means the sync wrote real upstream models. `agy-4gauto models` also prints agy's own 25 builtin models, so a non-empty listing proves nothing about the sync.
   - If `sync` fails with HTTP 401 or 403, inform the user that the provider rejected the key and show `/4gauto-api <valid-sk-...>` (obtain a key at `https://4gauto.fun`).

2. **No argument or `status`**:
   - Run `~/.local/bin/agy-4gauto key-status` (`agy-4gauto key-status` on Windows), if installed.
   - Report whether the key is configured or missing, and show concise usage:
     - `/4gauto-api <sk-...>` to save or rotate the API key and sync models
     - `agy-4gauto set-key` in terminal for masked interactive input
     - `/4gauto-api sync` to refresh `/v1/models`
     - `/4gauto-api clear` to remove the saved key
     - Key portal: `https://4gauto.fun` (top-up docs: `https://combackg.fun/api-docs`)

3. **`sync` or `deals`**:
   - Run `~/.local/bin/agy-4gauto sync` then `~/.local/bin/agy-4gauto key-status` (`agy-4gauto sync` then `agy-4gauto key-status` on Windows) and report the `MODELS_COUNT` value.

4. **`clear` or `remove`**:
   - Run `~/.local/bin/agy-4gauto clear-key` (`agy-4gauto clear-key` on Windows) and confirm removal.

## Security Guardrails

- NEVER echo, log, or commit any raw `sk-...` key in responses, files, `MEMORY.md`, `/sdcard/`, or Git.
- NEVER modify `~/.gemini/antigravity-cli/settings.json` (preserves Google Account sign-in).
