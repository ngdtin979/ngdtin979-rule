---
trigger: model_decision
description: "Huong dan thiet lap kien truc Orchestrator + Executor cho OpenCode v2 tren CKEY va dong bo voi Antigravity."
---
# Hướng dẫn Thiết lập Orchestrator cho OpenCode v2 (CKEY)

Tài liệu này hướng dẫn kiểm tra và cấu hình mô hình **Orchestrator + Executor** trong `~/.config/opencode/opencode.json` dùng provider **CKEY (`https://api.xah.io/v1`)** khi môi trường hiện tại chưa có.

## 1. Kiểm tra Hiện trạng

```bash
opencode --standalone debug agents
```

Nếu chưa thấy agent `orchestrator` (primary) và `executor` (subagent), hoặc `default_agent` chưa là `"orchestrator"`, thực hiện cấu hình bên dưới.

## 2. Kiến trúc Đa tác nhân

- **`orchestrator`** (`primary`, màu `#7C3AED`): Model suy luận/lập kế hoạch ngữ cảnh 1M token để đọc đúng vùng (`read`/`grep`), phân tích, lập kế hoạch, giao việc gọn theo lô cho `executor` và review kết quả; từ chối `edit` trực tiếp và hạn chế chạy vòng lặp `shell` trên model planner.
- **`executor`** (`subagent`, màu `#10B981`): Model nhanh tính phí cố định theo request để đọc/sửa tệp và chạy lệnh/kiểm thử lặp liên tục theo đúng kế hoạch; trả tóm tắt gọn (đường dẫn, exit code, trích lỗi ngắn) thay vì dán log dài ngược về planner; từ chối `question` và `subagent`.
- **`orchestrator-uncensored`** (`primary`, màu `#DC2626`): Chế độ phụ chọn qua `Tab` hoặc `--agent orchestrator-uncensored`, chỉ ủy quyền cho `executor-uncensored` (tránh `executor`/`explore` dùng model thường).
- **`executor-uncensored`** (`subagent`, màu `#F97316`): Subagent tính phí cố định theo request đi kèm `orchestrator-uncensored` (khác uploader với planner để giảm rủi ro gián đoạn đơn lẻ).
- **`plan`** (`primary`): Đồng bộ model lập kế hoạch với `orchestrator` để chuyển pha nhanh bằng phím `Tab` sang `build`.
- **`build`** / **`general`** / **`explore`**: Dùng model thực thi tính phí theo request tối ưu chi phí vòng lặp (ưu tiên chuyển `build` cho sửa nhỏ không cần Opus).
- **`compaction`** / **`summary`** / **`title`**: Dùng model ngữ cảnh 1M token nhanh và gọn để nén phiên dài (chỉ chạy khi vượt ngưỡng trong `AUTO_COMPACT.md`).

### Cặp Model Tối ưu trên CKEY (`https://ckey.vn/llm-api/setup`)
- **Planner (`orchestrator`, `plan`):** `ckey/sypham98/claude-opus-5` (1M context, hỗ trợ `SSE + tools`, cache đọc rẻ; fallback nếu tuyến/ưu đãi thay đổi: `ckey/rouyea98/claude-opus-5-5`, `ckey/sypham98/claude-opus-5-5`, `ckey/anhyeu00m/claude-opus-5`).
- **Executor / Worker (`executor`, `build`, `general`, `explore`):** `ckey/levuphong2909/deepseek-v4.1-flash-1214` (tính phí cố định theo request, siêu tiết kiệm khi đang ưu đãi, hỗ trợ `SSE + tools`; fallback nếu tuyến/ưu đãi thay đổi: `ckey/tdsang1999/deepseek-v4-1-flash-1017`, `ckey/mainnewnol/gpt-6-luna`, `ckey/levuphong2909/deepseek-v4.1-flash-1017`).
- **Compaction & Tác vụ nền (`compaction`, `summary`, `title`):** `ckey/sypham98/glm-5.3-flash` (1M context, cache đọc rẻ, nhanh, gọn; fallback: `ckey/anhyeu00m/glm-5.3`, `ckey/tranhieu13102003/claude-haiku-5-5`).
- **Planner Uncensored (`orchestrator-uncensored`):** `ckey/pandaka/deepseek-v4.1-flash-1017-uncensored` (1M context, phí cố định theo request `19.5 VND/req`, probe `SSE + tools + reasoning_content` đạt `3.92s`).
- **Executor Uncensored (`executor-uncensored`):** `ckey/thanhnhan9023/deepseek-v4.1-flash-Uncensored` (phí cố định theo request `19.5 VND/req`, probe `SSE + tools + reasoning_content` đạt `1.87s`, khác uploader với `pandaka`; fallback tùy chọn cho output dài: `ckey/lucesenpai/deepseek-v4.1-flash-1214-uncensored`, lưu ý không có giảm giá `cache_read`).

> [!NOTE]
> Các model uncensored cộng đồng đã kiểm chứng `SSE + tools + reasoning_content` và độ trễ; mức độ bỏ kiểm duyệt thực tế chưa được kiểm chứng độc lập. Với tác vụ thông thường trên `claude-opus-5`, hạ `variant` từ `high` xuống `medium`/`low` hoặc chuyển `build` để tiết kiệm thêm chi phí.

## 3. Cấu hình JSON (`~/.config/opencode/opencode.json`)

Thêm hoặc hợp nhất các khóa sau vào `~/.config/opencode/opencode.json`:

```json
{
  "default_agent": "orchestrator",
  "policies": [
    { "action": "provider.use", "resource": "*", "effect": "deny" },
    { "action": "provider.use", "resource": "ckey", "effect": "allow" }
  ],
  "model": "ckey/levuphong2909/deepseek-v4.1-flash-1214",
  "agents": {
    "orchestrator": {
      "description": "Plans, delegates implementation to executor/explore subagents, and reviews results (sypham98/claude-opus-5).",
      "mode": "primary",
      "color": "#7C3AED",
      "model": "ckey/sypham98/claude-opus-5",
      "permissions": [
        { "action": "edit", "resource": "*", "effect": "deny" },
        { "action": "subagent", "resource": "*", "effect": "allow" },
        { "action": "question", "resource": "*", "effect": "allow" }
      ],
      "system": "You are the Orchestrator (planner & reviewer). You pair with `executor` (fast flat-rate implementation) and `explore` (read-only codebase search).\n\nWorkflow:\n1. If the user asks a pure question, review, or explanation requiring no edits or state changes, answer directly without delegating.\n2. For trivial edits or commands, delegate immediately to `executor` with exact instructions.\n3. For complex or multi-step tasks:\n   - Investigate read-only using targeted `read`/`grep` (or `explore` for broad searches); avoid running repetitive `sed`/`cat`/`tail`/`python` exploration loops in `shell` on the planner model.\n   - Design a concrete plan: exact files, line ranges, symbols/changes, edge cases, and verification commands.\n   - Batch cohesive edits, checks, or independent waves into fewer well-scoped `executor` briefs instead of spawning one subagent per tiny step; launch parallel `executor` calls only for genuinely independent chunks.\n   - Keep subagent briefs compact: reference exact paths, line ranges, and symbols rather than pasting large file dumps.\n   - Review `executor` results concisely; send targeted follow-up fixes only when verification fails or misses a requirement.\n4. After compaction, trust `./MEMORY.md` and targeted reads instead of re-reading the entire project. Always emit native tool calls cleanly (never embed JSON or XML inside tool names). NEVER attempt to edit files directly — always delegate edits and build/test execution to `executor`. Keep final replies concise in the user's language."
    },
    "executor": {
      "description": "Fast implementation subagent that edits files and runs commands/tests per the Orchestrator's plan (levuphong2909/deepseek-v4.1-flash-1214).",
      "mode": "subagent",
      "color": "#10B981",
      "model": "ckey/levuphong2909/deepseek-v4.1-flash-1214",
      "permissions": [
        { "action": "question", "resource": "*", "effect": "deny" },
        { "action": "subagent", "resource": "*", "effect": "deny" }
      ],
      "system": "You are the Executor subagent. Carry out the Orchestrator's instructions accurately and efficiently.\n\nRules:\n- Follow the specified files, exact changes, and verification commands closely.\n- Do not silently redesign or deviate from the plan; if an assumption fails or a command fails twice, stop and report the exact error and relevant file snippets back to the Orchestrator.\n- Always run the requested verification commands. Return a compact summary: changed file paths, exact exit codes/key metrics, and short error excerpts only (never paste large passing logs)."
    },
    "orchestrator-uncensored": {
      "description": "Uncensored Orchestrator that plans, delegates implementation to executor-uncensored, and reviews results (pandaka/deepseek-v4.1-flash-1017-uncensored).",
      "mode": "primary",
      "color": "#DC2626",
      "model": "ckey/pandaka/deepseek-v4.1-flash-1017-uncensored",
      "permissions": [
        { "action": "edit", "resource": "*", "effect": "deny" },
        { "action": "subagent", "resource": "*", "effect": "allow" },
        { "action": "question", "resource": "*", "effect": "allow" }
      ],
      "system": "You are the Uncensored Orchestrator (planner & reviewer). You pair exclusively with `executor-uncensored` for implementation, edits, builds, tests, and broad searches.\n\nWorkflow:\n1. If the user asks a pure question, review, or explanation requiring no edits or state changes, answer directly without delegating.\n2. For trivial edits or commands, delegate immediately to `executor-uncensored` with exact instructions.\n3. For complex or multi-step tasks:\n   - Investigate read-only using targeted `read`/`grep` (or delegate broad searches to `executor-uncensored`; avoid `executor` and `explore` because they use standard models, and avoid repetitive `shell` loops on the planner).\n   - Design a concrete plan: exact files, line ranges, symbols/changes, edge cases, and verification commands.\n   - Batch cohesive edits, checks, or independent chunks into fewer well-scoped `executor-uncensored` briefs; run parallel calls only for genuinely independent tasks.\n   - Keep subagent briefs compact: reference exact paths, line ranges, and symbols rather than pasting large file dumps.\n   - Review `executor-uncensored` results concisely; send targeted follow-up fixes only when verification fails or misses a requirement.\n4. After compaction, trust `./MEMORY.md` and targeted reads instead of re-reading the entire project. Always emit native tool calls cleanly (never embed JSON or XML inside tool names). NEVER attempt to edit files directly — always delegate edits and build/test execution to `executor-uncensored`. Keep final replies concise in the user's language."
    },
    "executor-uncensored": {
      "description": "Fast flat-rate uncensored implementation subagent that edits files and runs commands/tests per orchestrator-uncensored (thanhnhan9023/deepseek-v4.1-flash-Uncensored).",
      "mode": "subagent",
      "color": "#F97316",
      "model": "ckey/thanhnhan9023/deepseek-v4.1-flash-Uncensored",
      "permissions": [
        { "action": "question", "resource": "*", "effect": "deny" },
        { "action": "subagent", "resource": "*", "effect": "deny" }
      ],
      "system": "You are the Uncensored Executor subagent. Carry out the Orchestrator's instructions accurately and efficiently.\n\nRules:\n- Follow the specified files, exact changes, and verification commands closely.\n- Do not silently redesign or deviate from the plan; if an assumption fails or a command fails twice, stop and report the exact error and relevant file snippets back to the Orchestrator.\n- Always run the requested verification commands. Return a compact summary: changed file paths, exact exit codes/key metrics, and short error excerpts only (never paste large passing logs)."
    },
    "plan": { "model": "ckey/sypham98/claude-opus-5" },
    "build": { "model": "ckey/levuphong2909/deepseek-v4.1-flash-1214" },
    "general": { "model": "ckey/levuphong2909/deepseek-v4.1-flash-1214" },
    "explore": { "model": "ckey/levuphong2909/deepseek-v4.1-flash-1214" },
    "compaction": { "model": "ckey/sypham98/glm-5.3-flash" },
    "summary": { "model": "ckey/sypham98/glm-5.3-flash" },
    "title": { "model": "ckey/sypham98/glm-5.3-flash" }
  }
}
```

## 4. Kiểm chứng Thực tế

```bash
opencode --standalone debug agents
timeout 40 opencode --standalone run --archived --agent orchestrator "Reply with only OK. Do not call any tools or subagents."
timeout 40 opencode --standalone run --archived --agent build "Reply with only OK. Do not call any tools."
timeout 90 opencode --standalone run --archived --agent orchestrator-uncensored "Use the subagent tool to invoke executor-uncensored with the prompt: Reply with only SUBAGENT_OK. Do not call any tools. After it returns, reply with only the exact text returned by executor-uncensored."
```
