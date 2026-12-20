# Kịch bản Tự động Khởi tạo Antigravity Root Rules & CKEY Proxy (`BOOTSTRAP.md`)

**Quy tắc thực thi:** Khi được gọi từ **Antigravity (`agy`)** (hoặc agent đang hoạt động), chạy thẳng từ **Bước 1 đến Bước 6** không dừng hỏi xác nhận (chỉ dừng duy nhất ở Bước 3 nếu hoàn toàn không có CKEY API key trong prompt lẫn trên máy). Sau khi clone về `~/.config/ngdtin979-rule`, đọc mọi tệp hướng dẫn và sao chép script trực tiếp từ thư mục local đó. Tuyệt đối không ghi API key vào `./AGENTS.md`, `./MEMORY.md`, mã nguồn dự án, kho Git hay tin nhắn trả lời.

## Bước 1: Kéo Kho Lưu trữ về `~/.config/ngdtin979-rule`

```bash
if [ -d ~/.config/ngdtin979-rule/.git ]; then
  git -C ~/.config/ngdtin979-rule pull --ff-only
else
  mkdir -p ~/.config
  git clone https://github.com/ngdtin979/ngdtin979-rule.git ~/.config/ngdtin979-rule
fi
```

## Bước 2: Cài đặt Root Rules Toàn cục (`~/.gemini/`) — Không Tạo Rule Thủ công Từng Dự án

1. Chép quy tắc toàn cục và các tài liệu `trigger: model_decision` đang hoạt động của Antigravity vào `~/.gemini/`:
   ```bash
   mkdir -p ~/.gemini/config/rules
   cp ~/.config/ngdtin979-rule/AGENTS.md ~/.gemini/AGENTS.md
   cp ~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md ~/.config/ngdtin979-rule/AGY_CKEY_PROXY.md ~/.config/ngdtin979-rule/MEMORY_TEMPLATE.md ~/.config/ngdtin979-rule/AUTO_COMPACT.md ~/.gemini/config/rules/
   rm -f ~/.gemini/GEMINI.md ~/.gemini/config/GEMINI.md ~/.gemini/config/rules/OPENCODE_CONFIG.md ~/.gemini/config/rules/ORCHESTRATOR.md
   wc -c ~/.gemini/AGENTS.md
   ```
   - Kiểm tra `wc -c ~/.gemini/AGENTS.md` phải `<= 24000` byte.
2. Hợp nhất an toàn `"usageIndicators": ["context"]` vào `~/.gemini/antigravity-cli/settings.json` (giữ nguyên đăng nhập tài khoản Google, `model`, `orchestrator` và `trustedWorkspaces`, tuyệt đối không ghi đè `modelProvider` vào tệp gốc này).
3. **Không tự tạo `./AGENTS.md` cho từng dự án:** Root Rules tại `~/.gemini/AGENTS.md` + `~/.gemini/config/rules/` tự động áp dụng cho mọi thư mục làm việc. Chỉ tạo `./MEMORY.md` theo `MEMORY_TEMPLATE.md` khi bắt đầu làm việc thực tế trên một dự án có từ 2 tệp mã nguồn trở lên.

## Bước 3: Xác định CKEY API Key (`https://ckey.vn/llm-api/setup`)

1. **Ưu tiên 1 — Key đi kèm ngay trong prompt của người dùng:** Nếu tin nhắn của người dùng kèm chuỗi `sk-...`, dùng ngay key đó và đi tiếp sang Bước 4, **KHÔNG hỏi lại**.
2. **Ưu tiên 2 — Key đã có sẵn trên máy:** Kiểm tra theo thứ tự: `~/.config/agy-ckey-proxy/env` (`CKEY_API_KEY`), biến môi trường `$CKEY_API_KEY`, hoặc `~/.config/opencode/opencode.json` (`providers.ckey.settings.apiKey`). Nếu có key hợp lệ (không rỗng, không phải `sk-YOUR_CKEY_API_KEY`), tái sử dụng luôn và đi tiếp sang Bước 4.
3. **Ưu tiên 3 — Chưa có key ở cả hai nơi:** Dừng lại và hỏi người dùng đúng 1 câu ngắn gọn, rõ ràng: mời nhập CKEY API key (`sk-...`, lấy tại `https://ckey.vn/llm-api/setup`) để cấu hình `agy-ckey`, hoặc trả lời `skip` nếu chỉ muốn cài Root Rules cho `agy` mà chưa dùng CKEY.
4. Khi đã có key, lưu duy nhất vào `~/.config/agy-ckey-proxy/env` với quyền `chmod 700 ~/.config/agy-ckey-proxy && chmod 600 ~/.config/agy-ckey-proxy/env` (0 dòng trắng):
   ```bash
   CKEY_API_KEY="sk-YOUR_CKEY_API_KEY"
   CKEY_UPSTREAM_BASE="https://api.xah.io"
   AGY_CKEY_PROXY_HOST="127.0.0.1"
   AGY_CKEY_PROXY_PORT="18789"
   ```

## Bước 4: Cài đặt `agy-ckey` Di động từ `~/.config/ngdtin979-rule/scripts/`

(Bỏ qua Bước 4 và Bước 5 nếu người dùng chọn `skip` ở Bước 3.)

1. Sao chép các script chuẩn di động (`$HOME`-based, 0 dòng trắng):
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
   - Nếu `/sdcard` ghi được, đồng bộ tài liệu và `scripts/agy_ckey_ctl.sh` vào `/sdcard/ngdtin979-rule/` (tuyệt đối không chép `env` hay key ra `/sdcard`).

## Bước 5: Đồng bộ Ưu đãi & Kiểm chứng Thực tế

```bash
~/.local/bin/agy-ckey sync
~/.local/bin/agy-ckey models | grep 'CKEY'
```

- Nếu `agy-ckey sync` trả về `401` hoặc `403`, báo rõ key không hợp lệ và quay lại hỏi người dùng ở Bước 3.
- Chạy 1 bài test end-to-end trong thư mục tạm `/tmp/agy_ckey_boot_$$` (xóa sau khi xong) với model `CKEY` rẻ nhất (ví dụ `dungcsnd113/deepseek-v4.1-flash-1214` hoặc model đầu bảng), không truyền `--dangerously-skip-permissions` để xác nhận cờ mặc định tự bật, `EXIT 0`, và `~/.gemini/antigravity-cli/settings.json` gốc không bị thay đổi.

## Bước 6: Báo cáo Kết quả

Báo cáo ngắn gọn bằng văn bản thuần túy (không emoji, tuyệt đối không in lại API key):
- Root Rules đã cài tại `~/.gemini/AGENTS.md` và `~/.gemini/config/rules/`.
- Model CKEY mặc định đã điền sẵn cho `agy-ckey` (nếu có cài CKEY) và kết quả kiểm chứng thực tế.
- Cách dùng: `agy` (tài khoản Google gốc) và `agy-ckey` (CKEY proxy, mở `/model` tức thì, tự bỏ qua hỏi quyền).
