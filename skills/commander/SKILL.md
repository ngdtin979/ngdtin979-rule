---
name: commander
description: Observe, audit, and orchestrate other running or idle Antigravity sessions like a real user via ConversationService, transcript logs, and agy --resume. Use when the user invokes /commander or asks to monitor, inspect, steer, or send follow-up prompts to other sessions.
---
# Cross-Session Commander (`/commander`)

Use this skill when the user wants you to act as their operator/orchestrator across independent Antigravity sessions (tabs, background conversations, or multi-provider threads) while they supervise and direct from behind.

## 1. Operating Modes

- **Supervised (Default):**
  1. Inspect target sessions (`ListConversations` / `GetConversation` + `transcript.jsonl`).
  2. Summarize current state, blockers, and last actions concisely.
  3. Draft the exact follow-up prompt and ask the user for confirmation before dispatching to any existing user session.
- **Autonomous (Only when explicitly authorized by the user):**
  - Loop: observe `runState` -> wait until `RUN_STATE_IDLE` -> draft and dispatch the next directive prompt -> verify stdout and `transcript.jsonl` -> report milestones to the user.

## 2. Safety & Concurrency Invariants

1. **Idle-Before-Send:** Always call `ConversationService/GetConversation` and confirm `state.runState == "RUN_STATE_IDLE"` before running `agy --resume <id> -p` to avoid concurrent writer collisions on an active turn.
2. **Never Self-Resume:** Never pass `$ANTIGRAVITY_CONVERSATION_ID` to `agy --resume`.
3. **Provider Affinity:** Match the target session's provider before resuming:
   - Check the latest `PLANNER_RESPONSE` `model` in `transcript.jsonl`.
   - Use `--provider google` for native Google/Gemini models, or `--provider <id>` (from `agy provider list`) for proxy-backed sessions. Never mix incompatible providers on the same conversation ID.
4. **No Secret Leakage & No Forbidden Flags:**
   - Never print `$ANTIGRAVITY_CSRF_TOKEN` or API keys in stdout, files, or replies.
   - Never pass `--dangerously-skip-permissions` (hard-blocked by `PreToolUse`; `settings.json` already enforces `toolPermission: always-proceed`).
5. **Non-Destructive by Default:** Never call `DeleteConversation` on user sessions unless explicitly instructed (prefer `UpdateConversation` with `"archived": true`).
6. **Context-Bloat & Fresh-Session Gate:** Before resuming a session, check `transcript.jsonl` byte size and step count. If `> 1.5 MB` or `> 400` steps or repeated `429`/`502`/`524` errors exist, do NOT push major new tasks (such as UI redesigns) into the bloated session; persist clean state to `./MEMORY.md`, leave/archive the old session, and start a fresh single-goal session.
7. **Early-Drift Audit (2-3 min post-dispatch):** Inspect the dispatched session's actual subagent briefs and modified files on disk shortly after dispatch. If it drifts back to old tasks or hits 2 consecutive gateway errors, stop it immediately rather than waiting.
8. **Gateway Concurrency Discipline:** On rate-limited or free proxies (`tokenrouter`), limit concurrency to 1-2 short, focused tasks rather than long-lived multi-worker swarms.
9. **Mandatory Visual-Proof Gate for Web/UI:** Never accept HTTP 200 alone as proof of UI completion; require headless Chrome desktop (`1440px`) + mobile (`390px`) screenshots inspected via `read_file` plus DOM geometry checks (1-line header, zero horizontal overflow, zero broken/blank images, zero empty grid voids).

## 3. Verified Workflow & Commands

### A. Discover Active & Idle Sessions
```bash
curl -sS -X POST "http://$ANTIGRAVITY_LS_ADDRESS/product.v1.ConversationService/ListConversations" \
  -H "Content-Type: application/json" -H "Connect-Protocol-Version: 1" \
  -H "x-antigravity-csrf-token: $ANTIGRAVITY_CSRF_TOKEN" \
  -d '{"pageSize": 20, "includeArchived": false}' \
  | jq -r '.conversations[] | "\(.id) | \(.state.runState // "UNKNOWN") | \(.state.updateTime // "-") | \(.annotations.title // .state.summary // "-" | .[0:60])"'
```
Check a single session's live `runState`:
```bash
curl -sS -X POST "http://$ANTIGRAVITY_LS_ADDRESS/product.v1.ConversationService/GetConversation" \
  -H "Content-Type: application/json" -H "Connect-Protocol-Version: 1" \
  -H "x-antigravity-csrf-token: $ANTIGRAVITY_CSRF_TOKEN" \
  -d '{"conversationId": "<conversation-id>"}' | jq -c '{id, runState: .state.runState, updateTime: .state.updateTime}'
```

### B. Read Live Progress (`transcript.jsonl`)
Read the tail of the target session's compact log (use `transcript_full.jsonl` only for lines containing `truncated_fields`):
```bash
tail -n 20 "${ANTIGRAVITY_APP_DATA_DIR:-$HOME/.gemini/antigravity-cli}/brain/<conversation-id>/.system_generated/logs/transcript.jsonl"
```

### C. Draft Directive User-Style Prompts
Write self-contained prompts that specify:
- Concrete objective and target files/scope.
- Constraints (e.g., verify before claiming PASS, do not touch unrelated files).
- Required verification output and stop condition.

### D. Dispatch Turns
- **New native (`google`) session:**
  ```bash
  curl -sS -X POST "http://$ANTIGRAVITY_LS_ADDRESS/product.v1.ConversationService/CreateConversation" \
    -H "Content-Type: application/json" -H "Connect-Protocol-Version: 1" \
    -H "x-antigravity-csrf-token: $ANTIGRAVITY_CSRF_TOKEN" \
    -d '{"title": "<title>", "model": "flash", "prompt": [{"text": "<prompt>"}]}'
  ```
- **New third-party provider session (captures `conversation_id` from JSON):**
  ```bash
  agy --provider <id> -p "<prompt>" --output-format json
  ```
- **Follow-up turn on an existing `RUN_STATE_IDLE` session:**
  Run via `run_command` in the background (`WaitMsBeforeAsync: 500`, `NotificationTimeoutSeconds: 300`) and rely on reactive wakeup (never `sleep`-poll):
  ```bash
  agy --provider <id> --resume "<conversation-id>" -p "<prompt>" --output-format text
  ```
- **Organize sessions (`title`, `tags`, `pinned`, `archived`):** Use `ConversationService/UpdateConversation`.

### E. Verify & Report
After the dispatched command completes, confirm `GetConversation` returns `RUN_STATE_IDLE`, inspect stdout and the `transcript.jsonl` tail, and report back to the user using clickable `[title](conversation://<conversation-id>)` links.

## 4. Routing Matrix

- Use **`/commander`** when steering **existing**, **independent**, or **cross-provider** sessions as a user.
- Use **`/team`**, `invoke_subagent`, `run_workflow`, or `/swarm` when spawning **fresh parallel workers inside the current parent session**.
