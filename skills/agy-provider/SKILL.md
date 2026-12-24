---
name: agy-provider
description: Configure, add, inspect, switch, or remove Antigravity CLI providers (google, vilao, and custom OpenAI/Gemini endpoints) and manage API keys without exposing secrets. Use when the user invokes /agy-provider or asks to set, rotate, check, clear an API key, sync models, or add a new provider. Don't use for general Google OAuth login unless checking provider state.
---
# Antigravity Multi-Provider Manager (`/agy-provider`)

Use this skill to manage providers (`google` default, `vilao`, and custom OpenAI/Gemini providers) directly via `agy provider` without exposing API keys in chat logs, `MEMORY.md`, or Git.

## Platform Command Spelling

- Linux: `agy provider <command>` (or `~/.local/bin/agy provider <command>`)
- Windows: `agy provider <command>` (`%USERPROFILE%\.local\bin\agy.exe` ahead of native `agy.exe` in `PATH`)

## Instructions

1. **Inspect Providers or Status (`status`, `list`, no argument)**:
   - Run:
     ```bash
     agy provider list
     agy provider key-status
     ```
   - Report registered providers, default provider, key status (`configured` or `missing`), proxy state, and `MODELS_COUNT`.
   - Note: `MODELS_COUNT > 0` from `agy provider key-status <id>` is the real sync verification gate (unlike `agy provider models`, which always mixes `agy`'s builtin catalog). Under third-party proxies, built-in `gemini-*` names route to the active provider catalog rather than Google OAuth.
   - When selecting token-priced marketplace models (e.g., on Vilao), verify `supports_tools = true`, `last_test_score >= 80`, `success_rate >= 95%`, `cache_read < input`, and low `min_price_per_request`.

2. **Set or Rotate API Key (`<provider> <key>` or `set-key <provider>`)**:
   - Ensure the pure ASM binary `~/.local/bin/agy` (`%USERPROFILE%\.local\bin\agy.exe` on Windows) is installed. If missing, follow `~/.config/ngdtin979-rule/BOOTSTRAP.md`.
   - Save the key via stdin so it stays out of process listings:
     ```bash
     printf '%s\n' '<USER_KEY>' | agy provider set-key <provider>
     ```
     ```powershell
     '<USER_KEY>' | agy provider set-key <provider>
     ```
   - Verify with:
     ```bash
     agy provider key-status <provider>
     ```
   - If sync returns HTTP `401`, tell the user the provider rejected the key. If `MODELS_COUNT` is `0` or requests return `402`/`403` on Vilao, tell the user to check balance (`Console -> Nap tien`) or model subscriptions (`Console -> LLM -> API Keys -> Subscriptions`, docs: `https://vilao.ai/vi/docs/quickstart`).

3. **Add or Remove a Custom Provider (`add`, `remove`)**:
   - Register any OpenAI-compatible or Gemini-compatible gateway declaratively into `~/.config/agy-providers/providers.d/<id>.json`:
     ```bash
     agy provider add <id> --upstream <https://api.example.com/v1>
     printf '%s\n' '<USER_KEY>' | agy provider set-key <id>
     ```
   - Optional flags on `agy provider add`: `--kind proxy|direct_gemini`, `--protocol auto|openai|gemini`, `--models-path /v1/models`, `--chat-path /v1/chat/completions`, `--auth-header Authorization`, `--auth-prefix "Bearer "`, `--key-prefix ""`, `--port <port>`, `--static-models id1,id2`.
   - Remove custom provider: `agy provider remove <id>` (built-in `google` and `vilao` cannot be removed).

4. **Tune Proxy and Model Config (`config`)**:
   - Inspect effective settings safely (never prints API keys): `agy provider config <provider>`
   - Update tuning variables (`AGY_MAX_CONTEXT`, `AGY_MAX_OUTPUT_TOKENS`, `AGY_INCLUDE_MODELS`, `AGY_EXCLUDE_MODELS`, `AGY_EXTRA_MODELS`, `AGY_FAILOVER`, `AGY_FALLBACK_MODELS`, `AGY_REASONING_EFFORT`, `AGY_PROMPT_CACHE`, `AGY_CACHE_RETENTION`, `AGY_UPSTREAM_TIMEOUT`, `AGY_TIER_*_MODEL`, etc.) and default model without touching raw secrets:
     ```bash
     agy provider config <provider> --set AGY_MAX_CONTEXT=1000000 --set AGY_REASONING_EFFORT=max --model <model_id>
     agy provider config <provider> --unset AGY_INCLUDE_MODELS
     ```

5. **Change Default Provider (`default`), Sync (`sync`), Diagnose (`doctor`/`test`), or Clear Key (`clear-key`)**:
   - Default provider: `agy provider default google` (or `vilao`, or `<id>`).
   - Sync models: `agy provider sync <provider>` then `agy provider key-status <provider>`.
   - Diagnose & live probe: `agy provider doctor <provider>` and `agy provider test <provider>`.
   - Proxy control & version: `agy provider proxy <start|stop|restart|status|stats|logs> <provider>` and `agy provider version`.
   - Clear key: `agy provider clear-key <provider>`.

## Security Guardrails

- NEVER echo, log, or commit any raw API key (`sk-...`, `gsk_...`, etc.) in responses, files, `MEMORY.md`, or Git.
- NEVER modify `~/.gemini/antigravity-cli/settings.json` (`modelProvider` etc.) so Google Account sign-in remains intact.
