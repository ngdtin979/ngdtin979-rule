---
trigger: model_decision
description: "Huong dan thiet lap va toi uu Antigravity CLI (agy), quy tac toan cuc ~/.gemini/AGENTS.md, settings.json, Termux chong do IME va tuy chon Vilao AI BYOK."
---
# Hướng dẫn Thiết lập & Tối ưu Antigravity (`agy`)

Tài liệu này hướng dẫn tối ưu môi trường **Antigravity (`agy` CLI / App / IDE)** để vận hành ổn định, nạp quy tắc không tốn ngữ cảnh dư thừa và thiết lập proxy trực tiếp cho **Vilao AI** (`agy-vilao`).

## 1. Cấu trúc Root Rules Toàn cục (`~/.gemini/`)

Antigravity tự động nạp Root Rules từ hệ thống tệp theo giới hạn chặt (`24.000` byte mỗi tệp, tổng ngân sách quy tắc nền `20.000` token):
- **`~/.gemini/AGENTS.md`** (`always_on`, không cần YAML frontmatter): chép từ `~/.config/ngdtin979-rule/AGENTS.md`, giữ kích thước `<= 23.500` byte để Antigravity luôn nạp đủ 100% không bị cắt đuôi.
- **`~/.gemini/config/rules/*.md`** (`model_decision`): chỉ chép các tệp hướng dẫn Antigravity đang dùng có YAML frontmatter hợp lệ (`trigger: model_decision` và `description`), gồm `ANTIGRAVITY_SETUP.md`, `AGY_VILAO_PROXY.md`, `MEMORY_TEMPLATE.md`. Antigravity chỉ chèn mục lục mô tả vào prompt nền và đọc toàn văn khi tác vụ cần tới, giữ sạch ngân sách ngữ cảnh. Tuyệt đối không đặt tệp thiếu frontmatter `trigger` vào `~/.gemini/config/rules/` vì Antigravity sẽ âm thầm bỏ qua.
- **Không cần cấu hình rule thủ công cho từng dự án:** Root Rules tại `~/.gemini/` áp dụng trực tiếp cho mọi workspace. Xóa `~/.gemini/GEMINI.md` cũ nếu trùng nội dung với `~/.gemini/AGENTS.md`.
- **`~/.gemini/config/skills/vilao-api/SKILL.md`**: global skill tự động đăng ký lệnh `/vilao-api` trong `agy` để cấu hình, kiểm tra hoặc xóa Vilao API key mà không cần hỏi thủ công khi bootstrap.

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
- `"usageIndicators": ["context"]`: hiển thị mức chiếm dụng ngữ cảnh (`ctx XX%`) ngay cạnh ô nhập; cập nhật `./MEMORY.md` trước khi gọi `/compact [tập trung]` (hoặc `agy conversations compact`).
- Giữ mặc định `"altScreenMode": "default"` (inline rendering) trên Termux Android để tránh xung đột mouse tracking và resize liên tục (`SIGWINCH`) khi ẩn/hiện bàn phím ảo.
- Mặc định giữ Antigravity CLI dùng tài khoản Google đã đăng nhập (tách biệt với lệnh `agy-vilao` dùng Vilao AI API key).

## 3. Tối ưu Termux & Ubuntu PRoot (Android)

Để `agy` và `agy-vilao` không bị đơ input hoặc treo pipe khi chạy trên Termux + Ubuntu 26.04 PRoot:
- **Cầu nối `~/bin/agy`:** dùng `exec proot-distro login ubuntu --work-dir "$(pwd)" --env "LANG=C.UTF-8" --env "LC_ALL=C.UTF-8" -- env ANTIGRAVITY_API_KEY="$ANTIGRAVITY_API_KEY" GEMINI_API_KEY="$GEMINI_API_KEY" VILAO_API_KEY="$VILAO_API_KEY" VILAO_UPSTREAM_BASE="$VILAO_UPSTREAM_BASE" GOOGLE_GEMINI_BASE_URL="$GOOGLE_GEMINI_BASE_URL" /root/.local/bin/agy "$@"` (0 dòng trắng, `chmod 700` hoặc `755`).
- **`~/.bashrc` trong PRoot:** thêm `export LANG=C.UTF-8` và `export LC_ALL=C.UTF-8` để tránh rơi về locale `POSIX` khi xử lý tiếng Việt UTF-8 trên TUI raw-mode.
- **`~/.termux/termux.properties`:** bật `enforce-char-based-input = true` nếu bàn phím ảo Android bị kẹt composing/gợi ý từ; chạy `termux-reload-settings` ngoài Termux thuần. Nếu cần giữ bỏ dấu Telex tự động của bàn phím, đổi về `false` và tắt tự động sửa lỗi/thanh gợi ý trong cài đặt bàn phím.
- **Sửa lỗi treo pipe Ubuntu 26.04 (`uutils coreutils`):** nếu `/usr/bin/tail` trỏ tới `uutils/tail` và có `/usr/bin/gnutail`, tạo symlink `/usr/local/bin/tail -> /usr/bin/gnutail` để các lệnh pipe (`... | tail`) không treo vô thời hạn trong PRoot.
- **Ổn định nền Android:** cấp quyền pin không hạn chế cho Termux và dùng `termux-wake-lock` cho phiên chạy dài.

## 4. Tuy chon Proxy Vilao AI cho Antigravity CLI (`agy-vilao`)

Antigravity CLI (`agy`) co the dung API key **Vilao AI** (`https://api.vilao.ai`, tai lieu `https://vilao.ai/vi/docs/quickstart`) qua proxy dich giao thuc noi bo `127.0.0.1:18789` (`AGY_VILAO_PROXY.md`) ma khong lam mat dang nhap Google Account goc:
- Giu nguyen `~/.gemini/antigravity-cli/settings.json` cho tai khoan Google.
- Dung lenh `agy-vilao` (cau hinh tach biet tai `~/.config/agy-vilao-proxy/settings.json`, key luu `chmod 600` tai `~/.config/agy-vilao-proxy/env` qua `/vilao-api <sk-...>` hoac `agy-vilao set-key`).
- Chay `agy-vilao sync` de dong bo toan bo danh sach model ma `<VILAO_UPSTREAM_BASE>/v1/models` tra ve vao `agy-vilao` (khong loc, so luong do cac model da subscribe tren key Vilao quyet dinh; kiem chung bang `MODELS_COUNT` trong `agy-vilao key-status`, khong dung `agy-vilao models` vi lenh do luon tron them danh muc model tich hop cua `agy`).
