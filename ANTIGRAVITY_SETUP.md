---
trigger: model_decision
description: "Huong dan thiet lap va toi uu Antigravity CLI (agy), quy tac toan cuc ~/.gemini/AGENTS.md, settings.json va tuy chon Vilao AI BYOK."
---
# Hướng dẫn Thiết lập & Tối ưu Antigravity (`agy`)

Tài liệu này hướng dẫn tối ưu môi trường **Antigravity (`agy` CLI / App / IDE)** để vận hành ổn định, nạp quy tắc không tốn ngữ cảnh dư thừa và thiết lập proxy trực tiếp cho **Vilao AI** (`agy-vilao`).

## 1. Cấu trúc Root Rules Toàn cục (`~/.gemini/`)

Antigravity tự động nạp Root Rules từ hệ thống tệp theo giới hạn chặt (`24.000` byte mỗi tệp, tổng ngân sách quy tắc nền `20.000` token):
- **`~/.gemini/AGENTS.md`** (`always_on`, không cần YAML frontmatter): chép từ `~/.config/ngdtin979-rule/AGENTS.md`, giữ kích thước `<= 23.500` byte để Antigravity luôn nạp đủ 100% không bị cắt đuôi.
- **`~/.gemini/config/rules/*.md`** (`model_decision`): chỉ chép các tệp hướng dẫn Antigravity đang dùng có YAML frontmatter hợp lệ (`trigger: model_decision` và `description`), gồm `ANTIGRAVITY_SETUP.md`, `AGY_VILAO_PROXY.md`, `MEMORY_TEMPLATE.md`. Antigravity chỉ chèn mục lục mô tả vào prompt nền và đọc toàn văn khi tác vụ cần tới, giữ sạch ngân sách ngữ cảnh. Tuyệt đối không đặt tệp thiếu frontmatter `trigger` vào `~/.gemini/config/rules/` vì Antigravity sẽ âm thầm bỏ qua.
- **Không cần cấu hình rule thủ công cho từng dự án:** Root Rules tại `~/.gemini/` áp dụng trực tiếp cho mọi workspace. Xóa `~/.gemini/GEMINI.md` cũ nếu trùng nội dung với `~/.gemini/AGENTS.md`.
- **`~/.gemini/config/skills/vilao-api/SKILL.md`**: global skill tự động đăng ký lệnh `/vilao-api` trong `agy` để cấu hình, kiểm tra hoặc xóa Vilao API key mà không cần hỏi thủ công khi bootstrap.
- **`~/.gemini/config/skills/auto-compact/SKILL.md` và `~/.gemini/config/hooks.json`**: global skill `/auto-compact` kết hợp hook `PreInvocation` (`~/.gemini/config/hooks/auto_compact_guard.py`) theo dõi telemetry token thực tế từ `transcript.jsonl` theo ngưỡng (`180K` token + cooldown `24` bước) để nhắc lưu `./MEMORY.md`, thu gọn các hội thoại nhàn rỗi qua `agy conversations compact --yes` và gợi ý lệnh `/compact <trọng tâm>` đúng lúc mà không phá prompt cache ở ngữ cảnh nhỏ.

## 2. Tối ưu `~/.gemini/antigravity-cli/settings.json`

Khi cập nhật `~/.gemini/antigravity-cli/settings.json`, **luôn hợp nhất (merge) an toàn**, giữ nguyên đăng nhập tài khoản Google, `model`, `orchestrator` và danh sách `trustedWorkspaces` hiện có:

```json
{
  "usageIndicators": ["context"],
  "orchestrator": {
    "planner": "Gemini 4 Neon (XHigh)",
    "executor": "Gemini 4 Hydrogen (Low)"
  }
}
```

Lưu ý cấu hình thực tế:
- `"usageIndicators": ["context"]`: hiển thị mức chiếm dụng ngữ cảnh (`ctx XX%`) ngay cạnh ô nhập; dùng skill `/auto-compact` hoặc cập nhật `./MEMORY.md` trước khi chạy `/compact <trọng tâm>` (cho phiên hiện tại) hoặc `agy conversations compact --yes` (cho các hội thoại đã lưu ở trạng thái nhàn rỗi).
- Mặc định giữ Antigravity CLI dùng tài khoản Google đã đăng nhập (tách biệt với lệnh `agy-vilao` dùng Vilao AI API key).

## 3. Tuy chon Proxy Vilao AI cho Antigravity CLI (`agy-vilao`)

Antigravity CLI (`agy`) co the dung API key **Vilao AI** (`https://api.vilao.ai`, tai lieu `https://vilao.ai/vi/docs/quickstart`) qua proxy dich giao thuc noi bo `127.0.0.1:18789` (`AGY_VILAO_PROXY.md`) ma khong lam mat dang nhap Google Account goc:
- Giu nguyen `~/.gemini/antigravity-cli/settings.json` cho tai khoan Google.
- Dung lenh `agy-vilao` (cau hinh tach biet tai `~/.config/agy-vilao-proxy/settings.json`, key luu `chmod 600` tai `~/.config/agy-vilao-proxy/env` qua `/vilao-api <sk-...>` hoac `agy-vilao set-key`).
- Chay `agy-vilao sync` de dong bo toan bo danh sach model ma `<VILAO_UPSTREAM_BASE>/v1/models` tra ve vao `agy-vilao` (khong loc, so luong do cac model da subscribe tren key Vilao quyet dinh; kiem chung bang `MODELS_COUNT` trong `agy-vilao key-status`, khong dung `agy-vilao models` vi lenh do luon tron them danh muc model tich hop cua `agy`).
