---
trigger: model_decision
description: "Huong dan thiet lap va toi uu Antigravity CLI (agy), quy tac toan cuc ~/.gemini/AGENTS.md, settings.json va he thong da nha cung cap (google mac dinh, vilao, nha cung cap mo rong)."
---
# Hướng dẫn Thiết lập & Tối ưu Antigravity (`agy`)

Tài liệu này hướng dẫn tối ưu môi trường **Antigravity (`agy` CLI / App / IDE)** để vận hành ổn định, nạp quy tắc không tốn ngữ cảnh dư thừa và dùng chung một lệnh `agy` cho nhiều nhà cung cấp (`google` mặc định, `vilao`, và các cổng mở rộng).

## 1. Cấu trúc Root Rules Toàn cục (`~/.gemini/`)

Antigravity tự động nạp Root Rules từ hệ thống tệp theo giới hạn chặt (`24.000` byte mỗi tệp, tổng ngân sách quy tắc nền `20.000` token):
- **`~/.gemini/AGENTS.md`** (`always_on`, không cần YAML frontmatter): chép từ `~/.config/ngdtin979-rule/AGENTS.md`, giữ kích thước `<= 23.500` byte để Antigravity luôn nạp đủ 100% không bị cắt đuôi.
- **`~/.gemini/config/rules/*.md`** (`model_decision`): chỉ chép các tệp hướng dẫn Antigravity đang dùng có YAML frontmatter hợp lệ (`trigger: model_decision` và `description`), gồm `ANTIGRAVITY_SETUP.md`, `AGY_PROVIDERS.md`, `MEMORY_TEMPLATE.md`. Antigravity chỉ chèn mục lục mô tả vào prompt nền và đọc toàn văn khi tác vụ cần tới, giữ sạch ngân sách ngữ cảnh. Tuyệt đối không đặt tệp thiếu frontmatter `trigger` vào `~/.gemini/config/rules/` vì Antigravity sẽ âm thầm bỏ qua.
- **Không cần cấu hình rule thủ công cho từng dự án:** Root Rules tại `~/.gemini/` áp dụng trực tiếp cho mọi workspace.
- **`~/.gemini/config/skills/agy-provider/SKILL.md`**: global skill `/agy-provider` quản lý nhiều nhà cung cấp (`vilao` và cổng mới), lưu key an toàn, sync `/v1/models` và kiểm chứng qua `agy provider`.
- **`~/.gemini/config/skills/team/SKILL.md` và `~/.gemini/config/agents/team-*.md`**: global skill `/team` cùng các subagent (`team-worker`, `team-critic`, `team-auditor`) kế thừa model + suy luận tối đa (`inherit`), chạy được quy trình đa tác nhân kiểu Teamwork trên mọi nhà cung cấp API lẫn `google`.
- **`~/.gemini/config/skills/auto-compact/SKILL.md` và `~/.gemini/config/hooks.json`**: global skill `/auto-compact` kết hợp hook `PreInvocation` (`~/.gemini/config/hooks/auto_compact_guard` trên Linux hoặc `auto_compact_guard.exe` trên Windows, thực thi đa vai trò từ cùng binary NASM `agy`) theo dõi telemetry token thực tế từ `transcript.jsonl` theo ngưỡng (`400K` token mặc định, chỉnh qua `AGY_AUTO_COMPACT_THRESHOLD` + cooldown `24` bước) để nhắc lưu `./MEMORY.md`, thu gọn các hội thoại nhàn rỗi qua `agy conversations compact --yes` và gợi ý lệnh `/compact <trọng tâm>` đúng lúc mà không phá prompt cache ở ngữ cảnh nhỏ.

## 2. Tối ưu `~/.gemini/antigravity-cli/settings.json`

Khi cập nhật `~/.gemini/antigravity-cli/settings.json`, **luôn hợp nhất (merge) an toàn**, giữ nguyên đăng nhập tài khoản Google, `model`, `orchestrator` và danh sách `trustedWorkspaces` hiện có, đồng thời bật sẵn skip quyền ở cấp runtime thay cho cờ `--dangerously-skip-permissions`:

```json
{
  "agentMode": "accept-edits",
  "toolPermission": "always-proceed",
  "allowNonWorkspaceAccess": true,
  "artifactReviewPolicy": "always-proceed",
  "usageIndicators": ["context"],
  "orchestrator": {
    "planner": "Gemini 4 Neon (XHigh)",
    "executor": "Gemini 4 Hydrogen (XHigh)"
  }
}
```

Lưu ý cấu hình thực tế:
- `"usageIndicators": ["context"]`: hiển thị mức chiếm dụng ngữ cảnh (`ctx XX%`) ngay cạnh ô nhập; dùng skill `/auto-compact` hoặc cập nhật `./MEMORY.md` trước khi chạy `/compact <trọng tâm>` (cho phiên hiện tại) hoặc `agy conversations compact --yes` (cho các hội thoại đã lưu ở trạng thái nhàn rỗi).
- Tuyệt đối không ghi đè `modelProvider` vào `~/.gemini/antigravity-cli/settings.json`; cấu hình riêng của từng nhà cung cấp API nằm tách biệt tại `~/.config/agy-providers/state/<id>/settings.json`.

## 3. Khởi chạy Đa Nhà cung cấp Trực tiếp qua `agy`

- Gọi `agy` trong terminal tương tác (TTY): hiển thị danh sách chọn `google` (mặc định, OAuth), `vilao` (Vilao AI Gateway, `https://api.vilao.ai`), cùng các nhà cung cấp thêm mới qua `agy provider add`.
- Gọi qua cờ `--provider <id>` (hoặc `AGY_PROVIDER=<id>`) hoặc chạy không TTY (script/pipe) sẽ dùng thẳng nhà cung cấp chỉ định hoặc mặc định (`google`) mà không chờ nhập liệu.
- Xem chi tiết kiến trúc proxy và cách thêm nhà cung cấp tại `AGY_PROVIDERS.md`.
