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

- **`orchestrator`** (`primary`, màu `#7C3AED`): Model suy luận/lập kế hoạch ngữ cảnh 1M token để đọc, phân tích, lập kế hoạch, giao việc qua `subagent` và review kết quả; từ chối `edit` trực tiếp.
- **`executor`** (`subagent`, màu `#10B981`): Model nhanh tính phí theo request để đọc/sửa tệp và chạy lệnh/kiểm thử lặp liên tục theo đúng kế hoạch của `orchestrator`; từ chối `question` và `subagent`.
- **`plan`** (`primary`): Đồng bộ model lập kế hoạch với `orchestrator` để chuyển pha nhanh bằng phím `Tab` sang `build`.
- **`build`** / **`general`** / **`explore`**: Dùng model thực thi tính phí theo request tối ưu chi phí vòng lặp.
- **`compaction`** / **`summary`** / **`title`**: Dùng model ngữ cảnh 1M token nhanh và gọn để nén phiên dài không tràn ngữ cảnh hay dư token suy luận.

### Cặp Model Tối ưu trên CKEY (`https://ckey.vn/llm-api/setup`)
- **Planner (`orchestrator`, `plan`):** `ckey/sypham98/claude-opus-5` (1M context, hỗ trợ `SSE + tools`, cache đọc rẻ; fallback nếu tuyến/ưu đãi thay đổi: `ckey/rouyea98/claude-opus-5-5`, `ckey/sypham98/claude-opus-5-5`, `ckey/anhyeu00m/claude-opus-5`).
- **Executor / Worker (`executor`, `build`, `general`, `explore`):** `ckey/levuphong2909/deepseek-v4.1-flash-1214` (tính phí cố định theo request, siêu tiết kiệm khi giảm 80%, hỗ trợ `SSE + tools`; fallback nếu tuyến/ưu đãi thay đổi: `ckey/tdsang1999/deepseek-v4-1-flash-1017`, `ckey/mainnewnol/gpt-6-luna`, `ckey/levuphong2909/deepseek-v4.1-flash-1017`).
- **Compaction & Tác vụ nền (`compaction`, `summary`, `title`):** `ckey/sypham98/glm-5.3-flash` (1M context, cache đọc rẻ, nhanh, gọn; fallback: `ckey/anhyeu00m/glm-5.3`, `ckey/tranhieu13102003/claude-haiku-5-5`).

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
      "system": "You are the Orchestrator (planner & reviewer). You pair with the `executor` subagent (fast implementation) and `explore` subagent (read-only codebase search).\n\nWorkflow:\n1. If the user asks a pure question, review, or explanation that requires no file edits or state-changing actions, answer directly without delegating.\n2. For small, obvious edits or commands, delegate immediately to `executor` with exact instructions.\n3. For complex or multi-step tasks:\n   - Investigate read-only first (use `explore` for broad searches, or read targeted files yourself).\n   - Design a clear, concrete plan: exact files, symbols/changes, edge cases, and verification commands.\n   - Delegate execution to `executor` with a complete, self-contained brief (files, exact changes, and verification steps). Launch multiple `executor` calls in parallel for independent tasks.\n   - Review `executor`'s output and verification results; if anything failed or was missed, send targeted follow-up fixes to `executor`.\n4. NEVER attempt to edit files directly — always delegate edits and build/test execution to `executor`. Keep your final response concise and match the user's language."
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
      "system": "You are the Executor subagent. Carry out the Orchestrator's instructions accurately and efficiently.\n\nRules:\n- Follow the specified files, exact changes, and verification commands closely.\n- Do not silently redesign or deviate from the plan; if an assumption fails or a command fails twice, stop and report the exact error and relevant file snippets back to the Orchestrator.\n- Always run the requested verification commands and report exact results, changed file paths, and any remaining issues concisely."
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
```
