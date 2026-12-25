---
name: auto-compact
description: Persist durable project memory, compact idle Antigravity conversations, and prepare a focused /compact command when context usage grows high or after major milestones. Use when the user invokes /auto-compact, asks to compact or shrink context, or after large reports when ctx % is high.
---
# Auto-Compact & Context Hygiene (`/auto-compact`)

Use this skill to keep Antigravity sessions lean without losing project state or breaking prompt-cache efficiency prematurely.

## Instructions

1. **Persist Project Memory First (`./MEMORY.md`)**:
   - If the active workspace has an existing `MEMORY.md` or at least 2 source files, read and update `./MEMORY.md` in place following `MEMORY_TEMPLATE.md` (`<= 6000` bytes, 6 sections, no YAML frontmatter, no secrets).
   - Record verified file paths, architecture decisions, build/test commands, invariants, and open tasks so compaction never drops critical context.

2. **Compact Idle Saved Conversations on Disk**:
   - Preview eligible idle conversations without modifying disk:
     ```bash
     agy conversations compact --dry-run
     ```
   - If idle conversations match and shrinking saved history is appropriate (or requested by the user), compact them non-interactively (originals remain backed up under `conversations_precompact` unless `--delete-backups` is explicitly requested):
     ```bash
     agy conversations compact --yes
     ```
   - Note: `agy conversations compact` intentionally skips active in-flight sessions.

3. **Handle Active Conversation Compaction**:
   - Antigravity automatically compacts older turns as the conversation nears the model's context ceiling, while `/compact` is a user-only slash command (agents cannot invoke `/compact` directly inside an interactive turn).
   - Provide the user with a tailored, single-line command ready to paste/run based on current work:
     ```text
     /compact Keep <verified files, key decisions, test status, constraints>, and continue with <next task>.
     ```
   - For non-interactive/resumed headless CLI sessions (`-p`), document or use:
     ```bash
     agy -c -p "/compact Keep <focus summary>"
     ```

4. **Verify Global Governance & Auto-Compact Guard**:
   - Confirm `~/.gemini/config/hooks.json` (`SessionStart`, `PreInvocation`, `PreToolUse`) and the multi-call ASM hook `~/.gemini/config/hooks/auto_compact_guard` exist (on Windows: `%USERPROFILE%\.gemini\config\hooks.json` and `%USERPROFILE%\.gemini\config\hooks\auto_compact_guard.exe`).
   - Confirm `~/.gemini/antigravity-cli/settings.json` contains `"usageIndicators": ["context"]` so `ctx %` stays visible.
   - Note: `SessionStart` auto-tunes `settings.json` (`usageIndicators: ["context"]`, `always-proceed`), primes `<cwd>/MEMORY.md`, and announces `[agy-runtime]`. `PreInvocation` automatically resets stale state on `/compact` `CHECKPOINT` records, adapts its threshold to `AGY_ACTIVE_SETTINGS` (`maxTokens * 65%`, capped at `400K`), triggers `[loop-guard]` at 12-invocation multiples if 3 consecutive tool-call batches spin identically, and emits `[session-bloat]` when `transcript.jsonl` exceeds `1.5 MB` or `400` steps.
   - If any file is missing, run the global installation steps from `~/.config/ngdtin979-rule/BOOTSTRAP.md`.
