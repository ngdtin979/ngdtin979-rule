---
trigger: model_decision
description: "Huong dan bat tu dong nen ngu canh (/compact) trong OpenCode v2 qua plugin local.auto-compact va quan ly /compact tren Antigravity."
---
# Hướng dẫn Tự động Nén Ngữ cảnh (`/compact`) cho OpenCode v2 & Antigravity

Tài liệu này hướng dẫn kiểm tra và thiết lập cơ chế tự động nén ngữ cảnh sau khi hoàn tất báo cáo trong **OpenCode v2** (bằng plugin `local.auto-compact`), đồng thời chuẩn hóa việc nén ngữ cảnh trên **Antigravity (`agy`)**.

## 1. Kiểm tra Hiện trạng OpenCode v2

```bash
ls -la ~/.config/opencode/plugins/auto-compact.js
opencode --standalone debug config | grep -A 5 '"compaction"'
```

Nếu thiếu plugin hoặc chưa bật `compaction`, thực hiện các bước sau.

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

## 3. Tạo Plugin `~/.config/opencode/plugins/auto-compact.js`

Plugin lắng nghe `session.execution.succeeded` (đúng thư mục `context.location.directory`), bỏ qua subagent (`parentID`), phiên đã lưu trữ (`archived`), phiên lỗi (`outcome !== "succeeded"`), và dùng `lastCompactedAssistantIds` + kiểm tra tin nhắn cuối (bỏ qua `idle`, dừng nếu gặp `compaction`) để chống lặp vô hạn (giữ nguyên **0 dòng trắng**):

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
      let latestAssistantMessageId
      for (let messageIndex = contextMessages.length - 1; messageIndex >= 0; messageIndex -= 1) {
        const currentMessage = contextMessages[messageIndex]
        if (!currentMessage || currentMessage.type === "idle") {
          continue
        }
        if (currentMessage.type === "compaction") {
          return
        }
        if (currentMessage.type === "assistant" && typeof currentMessage.id === "string") {
          latestAssistantMessageId = currentMessage.id
          break
        }
        return
      }
      if (!latestAssistantMessageId || lastCompactedAssistantIds.get(sessionId) === latestAssistantMessageId) {
        return
      }
      lastCompactedAssistantIds.set(sessionId, latestAssistantMessageId)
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

## 4. Kiểm chứng Thực tế (Chứng minh 1 lần nén, không lặp)

```bash
opencode service start
timeout 40 opencode run --agent build --title "auto-compact-verify" "Reply with only OK. Do not call any tools."
SID=$(opencode session list | grep "auto-compact-verify" | awk '{print $1}' | head -n 1)
sleep 6
opencode session export "$SID" | grep -E '"type":[[:space:]]*"compaction"|"status":[[:space:]]*"completed"'
opencode session delete "$SID"
```

## 5. Quản lý Ngữ cảnh trên Antigravity (`agy`)

Antigravity tự động nén khi chạm ngưỡng ngữ cảnh và hỗ trợ lệnh `/compact [tập trung]` trực tiếp trong TUI (hoặc `agy conversations compact`). Để kiểm soát chủ động sau mỗi báo cáo lớn:
- Bật `"usageIndicators": ["context"]` trong `~/.gemini/antigravity-cli/settings.json` để theo dõi tỷ lệ `%` ngữ cảnh dưới ô nhập.
- Luôn cập nhật `./MEMORY.md` (`<= 6.000` byte) trước khi gọi `/compact` để không mất tri thức dự án qua các đợt nén.
