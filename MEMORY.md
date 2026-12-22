# Project Memory

## 1. Tổng quan & Mục tiêu
- Nền tảng: Linux, macOS (POSIX bash) và Windows (PowerShell 5.1 / `.cmd`), Python 3 stdlib thuần.
- Mục tiêu: Cung cấp Root Rules toàn cục (`~/.gemini/AGENTS.md`, `~/.gemini/config/rules/`), global skills (`/vilao-api`, `/auto-compact`), hook ngưỡng nén ngữ cảnh (`hooks.json`), kịch bản tự cài (`BOOTSTRAP.md`) và proxy/wrapper `agy-vilao` tới `https://api.vilao.ai`.

## 2. Cấu trúc & Tệp Lõi
- `README.md` & `BOOTSTRAP.md`: Chỉ dẫn thực thi tức thì và cài đặt 7 bước (Bước 0–6).
- `AGENTS.md`: Bộ quy tắc toàn cục (`<= 24.000` byte, cài vào `~/.gemini/AGENTS.md`).
- `ANTIGRAVITY_SETUP.md` & `AGY_VILAO_PROXY.md`: Tối ưu `~/.gemini/`, đặc tả proxy `127.0.0.1:18789` và `AGY_VILAO_EXTRA_MODELS`/`AGY_VILAO_EXCLUDE_MODELS`.
- `MEMORY_TEMPLATE.md`: Mẫu 6 mục chuẩn cho `./MEMORY.md`.
- `skills/vilao-api/SKILL.md`: Global skill `/vilao-api` quản lý API key & sync `/v1/models`.
- `skills/auto-compact/SKILL.md`: Global skill `/auto-compact` lưu `MEMORY.md`, nén hội thoại nhàn rỗi (`agy conversations compact`) và tạo lệnh `/compact`.
- `hooks/hooks.json` & `hooks/auto_compact_guard.py`: Hook `PreInvocation` đọc token từ `transcript.jsonl` nhắc nén theo ngưỡng + cooldown.
- `scripts/agy-vilao`, `scripts/agy-vilao.cmd`, `scripts/agy-vilao.ps1`: Wrapper đa nền tảng quản lý key, proxy và `--model`.
- `scripts/agy_vilao_proxy.py`: Proxy HTTP/1.1 dịch Gemini `/v1beta/models/...` <-> OpenAI `/v1/chat/completions`, pool keep-alive an toàn, map alias `pro`/`flash`/`lite`, strip HTTP 400, retry & cooldown 429.
- `scripts/vilao_models_filler.py`: Đồng bộ `/v1/models` + `AGY_VILAO_EXTRA_MODELS` (lọc `AGY_VILAO_EXCLUDE_MODELS`, cache schema v8).
- `tests/test_bootstrap.sh` & `.github/workflows/bootstrap-guards.yml`: Kiểm thử đầu-cuối, integration loopback HTTP/hook và CI GitHub Actions.

## 3. Lệnh Build, Kiểm thử & Triển khai
- Kiểm tra cú pháp: `bash -n scripts/agy-vilao tests/test_bootstrap.sh && python3 -m py_compile scripts/agy_vilao_proxy.py scripts/vilao_models_filler.py hooks/auto_compact_guard.py`
- Kiểm thử toàn bộ: `bash tests/test_bootstrap.sh`
- Tiêu chí PASS: `ALL_CHECKS_PASSED` (exit 0), `0` CR trên tệp POSIX/Python, `0` dòng trắng trong mã nguồn, `AGENTS.md <= 24000` byte, `MEMORY.md <= 6000` byte, `MODELS_COUNT > 0` từ `agy-vilao key-status`.

## 4. Hợp đồng Kỹ thuật & Bất biến
- Không dòng trống trong mã nguồn (`.sh`, `.py`, `.ps1`, `.cmd`); POSIX dùng LF, `.ps1`/`.cmd` dùng CRLF.
- Wrapper luôn gắn `GEMINI_API_KEY="proxy-managed"` và `GOOGLE_GEMINI_BASE_URL=http://127.0.0.1:18789` với `--settings ~/.config/agy-vilao-proxy/settings.json`, không sửa `~/.gemini/antigravity-cli/settings.json` (giữ nguyên Google login).
- API key chỉ lưu trong `~/.config/agy-vilao-proxy/env` (`chmod 600` / ACL chủ sở hữu); tuyệt đối không ghi vào Git, log hay `MEMORY.md`.
- `AGY_VILAO_EXTRA_MODELS` lưu nháy đơn; `AGY_VILAO_EXCLUDE_MODELS` tách bằng dấu phẩy hoặc JSON list.

## 5. Quyết định Kiến trúc & Bẫy Kỹ thuật Đã gặp
- `agy-vilao models` luôn trộn 25 model builtin của `agy`, không dùng để kiểm chứng sync; cổng thật là `MODELS_COUNT` của `key-status`.
- Alias `pro` (kể cả trần `pro`/`flash`/`lite` hoặc `gemini-*`) ưu tiên nhánh `flash` trước fallback `last_text_id` để tránh trỏ nhầm model giá cao hoặc gửi tên alias thô gây HTTP 403.
- Chỉ trả socket về `UPSTREAM_IDLE_POOL` khi `!will_close` và `isclosed()`; tự thử lại 1 lần trên kết nối mới khi gặp `RemoteDisconnected` từ socket pool cũ.
- Cache schema v8 lưu `extra_models_signature` và `exclude_models` để đổi cấu hình trong `env` có hiệu lực ngay.
- Hook `auto_compact_guard.py` chỉ kiểm tra ở `invocationNum == 0`, ngưỡng mặc định `180K` token + cooldown `24` bước, tự reset khi token giảm dưới `60%` sau khi nén; tránh phá prompt cache.

## 6. Trạng thái Hiện tại & Đầu việc Mở
- Hệ thống chuẩn hóa cho Linux, macOS và Windows với `https://api.vilao.ai`; sẵn sàng phát hành `v2.2.0` và cập nhật VPS.
