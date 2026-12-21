---
name: ckey-api
description: Configure, update, inspect, or remove the CKEY API key for agy-ckey and sync live CKEY deal models. Use when the user invokes /ckey-api or asks to set, rotate, check, or clear their CKEY API key. Don't use for Google Account login or general Antigravity settings.
---
# CKEY API Key Manager (`/ckey-api`)

Use this skill to manage the CKEY API key for `agy-ckey` without exposing the key in chat logs, `MEMORY.md`, `/sdcard/`, or Git.

## Instructions

Determine the user's intent from the arguments passed after `/ckey-api`:

1. **Key provided (`sk-...`)**:
   - Ensure `~/.local/bin/agy-ckey` is installed. If missing and `~/.config/ngdtin979-rule/scripts/agy-ckey` exists, install:
     ```bash
     mkdir -p ~/.local/share/agy-ckey-proxy ~/.local/bin
     cp ~/.config/ngdtin979-rule/scripts/ckey_deals_filler.py ~/.local/share/agy-ckey-proxy/ckey_deals_filler.py
     cp ~/.config/ngdtin979-rule/scripts/agy_ckey_proxy.py ~/.local/share/agy-ckey-proxy/agy_ckey_proxy.py
     cp ~/.config/ngdtin979-rule/scripts/agy-ckey ~/.local/bin/agy-ckey
     chmod 755 ~/.local/bin/agy-ckey
     ```
   - Save the key via stdin (never pass it as a CLI argument so it stays out of process listings):
     ```bash
     printf '%s\n' '<USER_KEY>' | ~/.local/bin/agy-ckey set-key
     ```
   - Verify filled models:
     ```bash
     ~/.local/bin/agy-ckey models | grep CKEY
     ```
   - If `sync` fails with HTTP 401 or 403, inform the user that the provider rejected the key and show `/ckey-api <valid-sk-...>` (obtain a key at `https://4gauto.fun`).

2. **No argument or `status`**:
   - Run `~/.local/bin/agy-ckey key-status` (if installed).
   - Report whether the key is configured or missing, and show concise usage:
     - `/ckey-api <sk-...>` to save or rotate the CKEY API key and sync deals
     - `agy-ckey set-key` in terminal for masked interactive input
     - `/ckey-api sync` to refresh CKEY deal models
     - `/ckey-api clear` to remove the saved key
     - Key portal: `https://4gauto.fun` (top-up docs: `https://combackg.fun/api-docs`)

3. **`sync` or `deals`**:
   - Run `~/.local/bin/agy-ckey sync` and `~/.local/bin/agy-ckey models | grep CKEY`.

4. **`clear` or `remove`**:
   - Run `~/.local/bin/agy-ckey clear-key` and confirm removal.

## Security Guardrails

- NEVER echo, log, or commit any raw `sk-...` key in responses, files, `MEMORY.md`, `/sdcard/`, or Git.
- NEVER modify `~/.gemini/antigravity-cli/settings.json` (preserves Google Account sign-in).
