---
name: team
description: Run a Teamwork-grade multi-agent orchestration pipeline (Architect, Explorers, Workers, Critic, Auditor) on ANY provider (google, vilao, tokenrouter, custom OpenAI/Gemini endpoints) using run_workflow, invoke_subagent, and swarm without forced-flash downgrade.
---
# Multi-Provider Agent Team Orchestrator (`/team`)

Use this skill when the user invokes `/team` or asks for a Teamwork-style multi-agent workflow across any provider (`vilao`, `tokenrouter`, custom OpenAI/Gemini gateways, or `google`), especially where native `/teamwork` is unavailable (`modelProvider: "gemini"`) or forces smaller flash models.

## Model & Concurrency Policy

1. **Preserve Maximum Reasoning (`inherit`)**:
   - Always pass `model="inherit"` (in `run_workflow`) or `Model="inherit"` (in `invoke_subagent`) and leave `model` unset in `swarm{action:"add"}` so every explorer, worker, critic, and auditor runs at the active conversation's full model and reasoning effort. Never downgrade workers to `flash` unless the user explicitly asks for cost/speed routing, and remember that under third-party API proxies, built-in `gemini-*` names route via `agy-proxy` to the active provider catalog rather than Google OAuth.
2. **Scale Parallelism Without Nesting Caps**:
   - When fanning out across many independent files, modules, candidates, or test suites (or running >10 nested stages), prefer `run_workflow` with `parallel()` and `pipeline()` (workflow agents run as independent top-level conversations without the 10-level subagent nesting cap and without an agent count cap unless `with_budget(max_agents=...)` is specified).
   - Use `swarm` (`native_swarm`) when workers need a shared message board to negotiate interfaces (`@name`, `@verifier`), using `workspace:"share"` for concurrent editors on overlapping files.
   - Use `invoke_subagent` (`research`, `team-worker`, `team-critic`, `team-auditor`, or `self`) for targeted background roles.
   - **Gateway Concurrency Discipline:** On rate-limited or free proxies (`tokenrouter`), cap concurrency at 1-2 short, focused sequential workers rather than long-lived multi-worker swarms.
3. **Truncation, Syntax & Visual-Proof Gates**:
   - After large file writes, verify file completeness (EOF) and run real syntax checks (`python3 -m py_compile`, `node --check`, etc.).
   - For Web/UI tasks, require headless Chrome desktop (`1440px`) + mobile (`390px`) screenshots inspected via `read_file` before reporting PASS.

## Execution Pipeline

1. **Explore & Scope (Parallel Read-Only)**:
   - Fan out `research` agents (or `run_workflow` `parallel()` phase `"Explore"`) across subsystems to collect exact file paths, interfaces, tests, and invariants.
   - Record concrete acceptance criteria and objective verification commands before modifying files.
2. **Implement (Disjoint Ownership)**:
   - Partition write targets strictly so no two concurrent workers edit the same file (or isolate via `workspace:"branch"` / `workspace:"share"` and merge/cherry-pick cleanly).
   - Dispatch `team-worker` subagents or `run_workflow` `parallel()` phase `"Implement"`.
3. **Adversarial Review & Audit Gates**:
   - Spawn `team-critic` (code quality, edge cases, contract conformance, concurrency/memory safety) and `team-auditor` (runs real build/test commands end-to-end and rejects mocked or skipped assertions).
   - Loop fixes back to owning `team-worker` until both `team-critic` (`APPROVE`) and `team-auditor` (`CLEAN`) pass after the final edit.
4. **Report Verified Output**:
   - Present only directly observed files, symbols, and post-edit verification command results, updating `./MEMORY.md` in place if project architecture or invariants changed.
