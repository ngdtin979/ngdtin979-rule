---
trigger: model_decision
description: "Huong dan bat tu dong nen ngu canh (/compact) trong OpenCode v2 qua plugin local.auto-compact va quan ly /compact tren Antigravity."
---
# Hướng dẫn Tự động Nén Ngữ cảnh (`/compact`) cho OpenCode v2 & Antigravity

Tài liệu này hướng dẫn kiểm tra và thiết lập cơ chế tự động nén ngữ cảnh theo **ngưỡng token + cooldown** trong **OpenCode v2** (bằng plugin `local.auto-compact` v2), đồng thời chuẩn hóa việc nén ngữ cảnh trên **Antigravity (`agy`)**.

> [!IMPORTANT]
> **Vì sao không nén mù sau mọi lượt thành công?** Kiểm tra phiên thực tế (`754` message, `13` tin nhắn user, `claude-opus-5` `1M` context) cho thấy bản plugin cũ nén sau mọi `session.execution.succeeded` (kể cả `13K–26K` token), tạo `41/41` lần compaction (`~1.8M` input mới + `110K` output trên `glm-5.3-flash`, chỉ `4.8%` cache hit) và làm tỷ lệ mất cache của `claude-opus-5` tăng từ `15.4%` lên `64.9%` ngay sau compaction. Bản v2 dưới đây giảm mô phỏng từ `41` xuống `1` lần (`-97.6%`).

## 1. Kiểm tra Hiện trạng OpenCode v2

```bash
ls -la ~/.config/opencode/plugins/auto-compact.js
opencode --standalone debug config | grep -A 5 '"compaction"'
```

Nếu thiếu plugin hoặc đang dùng bản cũ không có ngưỡng `compactThreshold` / `messagesSinceCompaction`, thực hiện các bước sau.

## 2. Bật `compaction` trong `~/.config/opencode/opencode.json`

```json
{
  "compaction": {
    "auto": true,
    "background": true
  },
  "agents": {
    "compaction": {
      "model": "ckey/sypham98/glm-5.3-flash"
    }
  }
}
```

## 3. Tạo Plugin `~/.config/opencode/plugins/auto-compact.js` (v2 — Ngưỡng Token & Cooldown)

Plugin lắng nghe `session.execution.succeeded` (đúng thư mục `context.location.directory`), bỏ qua subagent (`parentID`), phiên đã lưu trữ (`archived`), phiên lỗi (`outcome !== "succeeded"`), dừng nếu thiếu telemetry `tokens`, chỉ nén khi:
- `input + cache.read + cache.write >= 120000` (model `1M` context) hoặc `>= 80000` (model `128K` context như `levuphong2909/deepseek-v4.1-flash-1214`, `thanhnhan9023/`), **và**
- có tối thiểu `12` message không phải `idle` kể từ lần nén trước.

Giữ nguyên **0 dòng trắng**:

```javascript
import { Plugin } from "@opencode/plugin"
export default Plugin.define({
  id: "local.auto-compact",
  setup(context) {
    const abortController = new AbortController()
    const activeCompactionSessionIds = new Set()
    const lastCompactedAssistantIds = new Map()
    const handleSessionSucceeded = async (sessionId) => {
      if (!sessionId || activeCompactionSessionIds.has(sessionId)) {
        return
      }
      const sessionInfo = await context.session.get({ sessionID: sessionId }).catch(() => undefined)
      if (!sessionInfo || sessionInfo.parentID || sessionInfo.time?.archived || sessionInfo.outcome !== "succeeded") {
        return
      }
      if (sessionInfo.location?.directory && sessionInfo.location.directory !== context.location.directory) {
        return
      }
      const contextMessages = await context.session.context({ sessionID: sessionId }).catch(() => undefined)
      if (!Array.isArray(contextMessages) || contextMessages.length === 0) {
        return
      }
      let latestAssistantMessage
      let messagesSinceCompaction = 0
      for (let messageIndex = contextMessages.length - 1; messageIndex >= 0; messageIndex -= 1) {
        const currentMessage = contextMessages[messageIndex]
        if (!currentMessage || currentMessage.type === "idle") {
          continue
        }
        if (currentMessage.type === "compaction") {
          if (!latestAssistantMessage) {
            return
          }
          break
        }
        if (!latestAssistantMessage) {
          if (currentMessage.type === "assistant" && typeof currentMessage.id === "string") {
            latestAssistantMessage = currentMessage
          } else {
            return
          }
        }
        messagesSinceCompaction += 1
      }
      if (!latestAssistantMessage || lastCompactedAssistantIds.get(sessionId) === latestAssistantMessage.id) {
        return
      }
      const tokenUsage = latestAssistantMessage.tokens
      const contextTokens = (Number(tokenUsage?.input) || 0) + (Number(tokenUsage?.cache?.read) || 0) + (Number(tokenUsage?.cache?.write) || 0)
      const modelId = String(latestAssistantMessage.model?.id || sessionInfo.model?.id || "")
      const compactThreshold = (modelId.includes("levuphong2909/deepseek-v4.1-flash-1214") || modelId.includes("thanhnhan9023/")) ? 80000 : 120000
      if (contextTokens < compactThreshold || messagesSinceCompaction < 12) {
        return
      }
      lastCompactedAssistantIds.set(sessionId, latestAssistantMessage.id)
      activeCompactionSessionIds.add(sessionId)
      try {
        await context.session.compact({ sessionID: sessionId, delivery: "queue" })
      } catch {
        activeCompactionSessionIds.delete(sessionId)
      }
    }
    void (async () => {
      try {
        for await (const runtimeEvent of context.event.subscribe({
          types: ["session.execution.succeeded", "session.compaction.started", "session.compaction.ended", "session.compaction.failed"],
          signal: abortController.signal,
        })) {
          if (runtimeEvent.location?.directory && runtimeEvent.location.directory !== context.location.directory) {
            continue
          }
          const sessionId = runtimeEvent.data?.sessionID
          if (!sessionId) {
            continue
          }
          if (runtimeEvent.type === "session.compaction.started") {
            activeCompactionSessionIds.add(sessionId)
            continue
          }
          if (runtimeEvent.type === "session.compaction.ended" || runtimeEvent.type === "session.compaction.failed") {
            activeCompactionSessionIds.delete(sessionId)
            continue
          }
          if (runtimeEvent.type === "session.execution.succeeded") {
            await handleSessionSucceeded(sessionId)
          }
        }
      } catch {
        return
      }
    })()
    return () => {
      abortController.abort()
    }
  },
})
```

## 4. Kiểm chứng Thực tế (Không nén phiên ngắn, chỉ nén khi vượt ngưỡng)

```bash
grep -c '^$' ~/.config/opencode/plugins/auto-compact.js
opencode service restart
```

Lưu ý: chỉ chạy `opencode service restart` khi không có phiên TUI đang bận. Kiểm chứng logic plugin bằng `node --input-type=module`:
- Phiên `13K` hoặc `55K` token (`20` message) trên `claude-opus-5` -> `compacted=0`.
- Phiên `125K` token nhưng mới `5` message sau lần nén trước -> `compacted=0`.
- Phiên `125K` token và `12` message sau lần nén trước trên `claude-opus-5` -> `compacted=1`.
- Phiên `85K` token và `12` message trên `levuphong2909/deepseek-v4.1-flash-1214` hoặc `thanhnhan9023/` -> `compacted=1`.
- Thiếu `tokens` hoặc message cuối đã là `compaction` -> `compacted=0`.

Kiểm tra nhanh trên CLI (phiên ngắn **không** được sinh `compaction`):

```bash
timeout 40 opencode run --agent build --title "auto-compact-verify" "Reply with only OK. Do not call any tools."
SID=$(opencode session list | grep "auto-compact-verify" | awk '{print $1}' | head -n 1)
sleep 4
! opencode session export "$SID" | grep -q '"type":[[:space:]]*"compaction"'
opencode session delete "$SID"
```

## 5. Quản lý Ngữ cảnh trên Antigravity (`agy`)

Antigravity tự động nén khi chạm ngưỡng ngữ cảnh và hỗ trợ lệnh `/compact [tập trung]` trực tiếp trong TUI (hoặc `agy conversations compact`). Để kiểm soát chủ động sau mỗi báo cáo lớn:
- Bật `"usageIndicators": ["context"]` trong `~/.gemini/antigravity-cli/settings.json` để theo dõi tỷ lệ `%` ngữ cảnh dưới ô nhập.
- Luôn cập nhật `./MEMORY.md` (`<= 6.000` byte) trước khi gọi `/compact` để không mất tri thức dự án qua các đợt nén.
