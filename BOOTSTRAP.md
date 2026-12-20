# Kịch bản Tự động Khởi tạo Antigravity Root Rules & CKEY Proxy (`BOOTSTRAP.md`)

**Quy tắc thực thi:** Khi được gọi từ **Antigravity (`agy`)** (hoặc agent đang hoạt động), chạy thẳng từ **Bước 1 đến Bước 6** **không dừng hỏi xác nhận và không dừng hỏi CKEY API key**. Sau khi clone về `~/.config/ngdtin979-rule`, đọc mọi tệp hướng dẫn và sao chép script trực tiếp từ thư mục local đó. Tuyệt đối không ghi API key vào `./AGENTS.md`, `./MEMORY.md`, mã nguồn dự án, kho Git hay tin nhắn trả lời.

## Bước 1: Kéo Kho Lưu trữ về `~/.config/ngdtin979-rule`

```bash
if [ -d ~/.config/ngdtin979-rule/.git ]; then
  git -C ~/.config/ngdtin979-rule pull --ff-only
else
  mkdir -p ~/.config
  git clone https://github.com/ngdtin979/ngdtin979-rule.git ~/.config/ngdtin979-rule
fi
```

## Bước 2: Cài đặt Root Rules & Skill `/ckey-api` Toàn cục (`~/.gemini/`)

1. Chép quy tắc toàn cục, các tài liệu `trigger: model_decision` và global skill `/ckey-api` vào `~/.gemini/`:
   ```bash
   mkdir -p ~/.gemini/config/rules ~/.gemini/config/skills/ckey-api
   cp ~/.config/ngdtin979-rule/AGENTS.md ~/.gemini/AGENTS.md
   cp ~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md ~/.config/ngdtin979-rule/AGY_CKEY_PROXY.md ~/.config/ngdtin979-rule/MEMORY_TEMPLATE.md ~/.gemini/config/rules/
   cp ~/.config/ngdtin979-rule/skills/ckey-api/SKILL.md ~/.gemini/config/skills/ckey-api/SKILL.md
   rm -f ~/.gemini/GEMINI.md ~/.gemini/config/GEMINI.md
   wc -c ~/.gemini/AGENTS.md
   ```
   - Kiểm tra `wc -c ~/.gemini/AGENTS.md` phải `<= 24000` byte.
2. Hợp nhất an toàn `"usageIndicators": ["context"]` vào `~/.gemini/antigravity-cli/settings.json` (giữ nguyên đăng nhập tài khoản Google, `model`, `orchestrator` và `trustedWorkspaces`, tuyệt đối không ghi đè `modelProvider` vào tệp gốc này).
3. **Không tự tạo `./AGENTS.md` cho từng dự án:** Root Rules tại `~/.gemini/AGENTS.md` + `~/.gemini/config/rules/` tự động áp dụng cho mọi thư mục làm việc. Chỉ tạo `./MEMORY.md` theo `MEMORY_TEMPLATE.md` khi bắt đầu làm việc thực tế trên một dự án có từ 2 tệp mã nguồn trở lên.

## Bước 3: Cài đặt `agy-ckey` Di động từ `~/.config/ngdtin979-rule/scripts/`

Luôn cài đặt đầy đủ bộ script di động (`$HOME`-based, 0 dòng trắng) ngay cả khi chưa có CKEY API key:

1. Sao chép các script chuẩn di động:
   ```bash
   mkdir -p ~/.local/share/agy-ckey-proxy ~/.local/bin
   cp ~/.config/ngdtin979-rule/scripts/ckey_deals_filler.py ~/.local/share/agy-ckey-proxy/ckey_deals_filler.py
   cp ~/.config/ngdtin979-rule/scripts/agy_ckey_proxy.py ~/.local/share/agy-ckey-proxy/agy_ckey_proxy.py
   cp ~/.config/ngdtin979-rule/scripts/agy-ckey ~/.local/bin/agy-ckey
   chmod 755 ~/.local/bin/agy-ckey
   ```
2. Bảo đảm `~/.local/bin` nằm trong `PATH` (`~/.bashrc` / `~/.zshrc` nếu chưa có).
3. Nếu chạy trên Android Termux + Ubuntu PRoot (`/data/data/com.termux/files/home` tồn tại):
   - Tạo cầu nối `/data/data/com.termux/files/home/bin/agy-ckey` (`chmod 755`, 0 dòng trắng) theo `ANTIGRAVITY_SETUP.md`.
   - Nếu `/sdcard` ghi được, đồng bộ tài liệu, `skills/ckey-api/SKILL.md` và `scripts/agy_ckey_ctl.sh` vào `/sdcard/ngdtin979-rule/` (tuyệt đối không chép `env` hay key ra `/sdcard`).

## Bước 4: Tự động Cấu hình CKEY API Key Nếu Đã Có (Không Hỏi Lại)

1. **Ưu tiên 1 — Key đi kèm ngay trong prompt (`sk-...`):** Lưu trực tiếp qua stdin để không lộ trong `ps`:
   ```bash
   printf '%s\n' '<KEY_FROM_PROMPT>' | ~/.local/bin/agy-ckey set-key --no-sync
   ```
2. **Ưu tiên 2 — Key đã có sẵn trên máy:** Kiểm tra `~/.config/agy-ckey-proxy/env` (`CKEY_API_KEY`) hoặc biến môi trường `$CKEY_API_KEY`. Nếu có trong `$CKEY_API_KEY` mà chưa có tệp `env`, lưu qua `printf '%s\n' "$CKEY_API_KEY" | ~/.local/bin/agy-ckey set-key --no-sync`.
3. **Ưu tiên 3 — Chưa có key ở cả hai nơi:** **KHÔNG dừng hỏi người dùng.** Bỏ qua bước đồng bộ CKEY live và đi tiếp sang Bước 5–6; người dùng có thể tự nhập key bất kỳ lúc nào bằng lệnh `/ckey-api <sk-...>` trong `agy` hoặc `agy-ckey set-key` ngoài terminal.

## Bước 5: Kiểm chứng Thực tế

- **Nếu đã có CKEY API key:**
  ```bash
  ~/.local/bin/agy-ckey sync
  ~/.local/bin/agy-ckey models | grep 'CKEY'
  ```
  - Nếu `agy-ckey sync` trả về `401` hoặc `403`, báo rõ key không hợp lệ và hướng dẫn chạy `/ckey-api <valid-sk-...>`.
  - Chạy 1 bài test end-to-end trong thư mục tạm `/tmp/agy_ckey_boot_$$` (xóa sau khi xong) với model `CKEY` đầu bảng, không truyền `--dangerously-skip-permissions` để xác nhận cờ mặc định tự bật, `EXIT 0`, và `~/.gemini/antigravity-cli/settings.json` gốc không bị thay đổi.
- **Nếu chưa có CKEY API key:**
  ```bash
  ~/.local/bin/agy-ckey key-status
  ~/.local/bin/agy-ckey help
  ls -la ~/.gemini/config/skills/ckey-api/SKILL.md
  ```

## Bước 6: Báo cáo Kết quả

Báo cáo ngắn gọn bằng văn bản thuần túy (không emoji, tuyệt đối không in lại API key):
- Root Rules đã cài tại `~/.gemini/AGENTS.md` và `~/.gemini/config/rules/`.
- Lệnh tùy biến `/ckey-api` đã cài tại `~/.gemini/config/skills/ckey-api/SKILL.md` (nếu đang mở cùng phiên CLI, chạy `/skills reload` để nạp ngay).
- Trạng thái `agy-ckey` và model mặc định (nếu đã có key), hoặc hướng dẫn nhập key sau bằng `/ckey-api <sk-...>` (lấy key tại `https://ckey.vn/llm-api/setup`) hoặc `agy-ckey set-key` ngoài terminal.
