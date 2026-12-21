---
name: vilao-api
description: Configure, update, inspect, or remove the Vilao AI API key for agy-vilao and sync /v1/models. Use when the user invokes /vilao-api or asks to set, rotate, check, or clear their API key. Don't use for Google Account login or general Antigravity settings.
---
# Vilao AI API Key Manager (`/vilao-api`)

Use this skill to manage the API key for `agy-vilao` without exposing the key in chat logs, `MEMORY.md`, `/sdcard/`, or Git.

## Instructions

Determine the user's intent from the arguments passed after `/vilao-api`:

**Command spelling by platform.** Every command in this skill has two spellings. Use the one that matches the running platform; mixing them fails with exit 127 on Windows.

- Linux, macOS, Termux: `~/.local/bin/agy-vilao <command>`
- Windows PowerShell 5.1: `agy-vilao <command>` (resolves `%USERPROFILE%\.local\bin\agy-vilao.cmd`; that directory must be on `PATH`)

1. **Key provided (`sk-...`)**:
   - Ensure `~/.local/bin/agy-vilao` is installed. If missing and `~/.config/ngdtin979-rule/scripts/agy-vilao` exists, install it with the four commands below. On Windows use the `agy-vilao.ps1` and `agy-vilao.cmd` pair instead of the POSIX script:
     ```bash
     mkdir -p ~/.local/share/agy-vilao-proxy ~/.local/bin
     cp ~/.config/ngdtin979-rule/scripts/vilao_models_filler.py ~/.local/share/agy-vilao-proxy/vilao_models_filler.py
     cp ~/.config/ngdtin979-rule/scripts/agy_vilao_proxy.py ~/.local/share/agy-vilao-proxy/agy_vilao_proxy.py
     cp ~/.config/ngdtin979-rule/scripts/agy-vilao ~/.local/bin/agy-vilao
     chmod 755 ~/.local/bin/agy-vilao
     ```
     On Windows PowerShell 5.1 the equivalent install is:
     ```powershell
     $Repo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
     $ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-vilao-proxy"
     $BinDir = Join-Path $env:USERPROFILE ".local\bin"
     New-Item -ItemType Directory -Force -Path $ShareDir, $BinDir | Out-Null
     Copy-Item (Join-Path $Repo "scripts\vilao_models_filler.py") $ShareDir -Force
     Copy-Item (Join-Path $Repo "scripts\agy_vilao_proxy.py") $ShareDir -Force
     Copy-Item (Join-Path $Repo "scripts\agy-vilao.ps1") $ShareDir -Force
     Copy-Item (Join-Path $Repo "scripts\agy-vilao.cmd") $BinDir -Force
     ```
   - Save the key via stdin (never pass it as a CLI argument so it stays out of process listings):
     ```bash
     printf '%s\n' '<USER_KEY>' | ~/.local/bin/agy-vilao set-key
     ```
     ```powershell
     '<USER_KEY>' | agy-vilao set-key
     ```
   - Verify filled models with the sync gate, not the model listing:
     ```bash
     ~/.local/bin/agy-vilao key-status
     ```
     ```powershell
     agy-vilao key-status
     ```
     `MODELS_COUNT` greater than 0 means the sync wrote real upstream models. `agy-vilao models` also prints agy's own 25 builtin models, so a non-empty listing proves nothing about the sync.
   - If `sync` fails with HTTP 401, inform the user that Vilao rejected the key and show `/vilao-api <valid-sk-...>` (docs: `https://vilao.ai/vi/docs/quickstart`). If `MODELS_COUNT` is `0` or requests return HTTP 402/403, tell the user to check balance (`Console -> Nap tien`) or subscribe models to that key in Vilao Marketplace (`Console -> LLM -> API Keys -> Subscriptions`).

2. **No argument or `status`**:
   - Run `~/.local/bin/agy-vilao key-status` (`agy-vilao key-status` on Windows), if installed.
   - Report whether the key is configured or missing, and show concise usage:
     - `/vilao-api <sk-...>` to save or rotate the API key and sync models
     - `agy-vilao set-key` in terminal for masked interactive input
     - `/vilao-api sync` to refresh `/v1/models`
     - `/vilao-api clear` to remove the saved key
     - Docs & portal: `https://vilao.ai/vi/docs/quickstart` (`https://api.vilao.ai/v1`)

3. **`sync` or `deals`**:
   - Run `~/.local/bin/agy-vilao sync` then `~/.local/bin/agy-vilao key-status` (`agy-vilao sync` then `agy-vilao key-status` on Windows) and report the `MODELS_COUNT` value.

4. **`clear` or `remove`**:
   - Run `~/.local/bin/agy-vilao clear-key` (`agy-vilao clear-key` on Windows) and confirm removal.

## Security Guardrails

- NEVER echo, log, or commit any raw `sk-...` key in responses, files, `MEMORY.md`, `/sdcard/`, or Git.
- NEVER modify `~/.gemini/antigravity-cli/settings.json` (preserves Google Account sign-in).
