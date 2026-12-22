# Project Memory

## 1. Tổng quan & Mục tiêu
- Nền tảng hỗ trợ: Linux, macOS (POSIX bash) và Windows (PowerShell 5.1 / `.cmd`), Python 3 (`stdlib` thuần, không phụ thuộc gói ngoài).
- Mục tiêu cốt lõi: Cung cấp bộ Root Rules toàn cục cho Antigravity (`~/.gemini/AGENTS.md`, `~/.gemini/config/rules/`, skill `/vilao-api`), kịch bản tự động cài đặt (`BOOTSTRAP.md`) và wrapper/proxy `agy-vilao` kết nối `https://api.vilao.ai`.

## 2. Cấu trúc & Tệp Lõi
- `README.md`: Chỉ dẫn thực thi tức thì cho agent và bảng tổng quan kho lưu trữ.
- `BOOTSTRAP.md`: Kịch bản cài đặt 7 bước (Bước 0 đến Bước 6) cho Linux/macOS và Windows PowerShell 5.1.
- `AGENTS.md`: Bộ quy tắc kỹ thuật toàn cục (`<= 24.000` byte, cài vào `~/.gemini/AGENTS.md`).
- `ANTIGRAVITY_SETUP.md`: Hướng dẫn cấu trúc `~/.gemini/`, hợp nhất `settings.json` và tách biệt `agy-vilao`.
- `AGY_VILAO_PROXY.md`: Đặc tả hoạt động proxy `127.0.0.1:18789`, quản lý key và đo context cho `AGY_VILAO_EXTRA_MODELS`.
- `MEMORY_TEMPLATE.md`: Mẫu 6 mục chuẩn cho `./MEMORY.md`.
- `skills/vilao-api/SKILL.md`: Global skill `/vilao-api` cài tại `~/.gemini/config/skills/vilao-api/SKILL.md`.
- `scripts/agy-vilao`: Wrapper POSIX cho Linux/macOS (`~/.local/bin/agy-vilao`, LF bắt buộc).
- `scripts/agy-vilao.cmd` & `scripts/agy-vilao.ps1`: Wrapper Windows (`%USERPROFILE%\.local\bin\agy-vilao.cmd` gọi `..\share\agy-vilao-proxy\agy-vilao.ps1`, CRLF).
- `scripts/agy_vilao_proxy.py`: Proxy HTTP/1.1 dịch Gemini `/v1beta/models/...` sang OpenAI `/v1/chat/completions` (hoặc passthrough Gemini), pool keep-alive an toàn (tự thử lại kết nối mới nếu socket pool cũ đã đóng, không tái sử dụng kết nối chưa đọc hết hoặc `Connection: close`), map alias `pro`/`flash`/`lite`, strip tham số lỗi HTTP 400, retry & cooldown 429.
- `scripts/vilao_models_filler.py`: Đồng bộ `/v1/models` + `AGY_VILAO_EXTRA_MODELS` (kèm `extra_models_signature` trong cache schema v7) vào `~/.config/agy-vilao-proxy/settings.json` và `models_cache.json`.
- `tests/test_bootstrap.sh`: Kiểm thử đầu-cuối bootstrap, line endings, unit test proxy/filler và đối xứng lệnh Linux/Windows trong `BOOTSTRAP.md`.
- `.github/workflows/bootstrap-guards.yml`: Workflow GitHub Actions kiểm tra xuống dòng, cú pháp, kích thước `AGENTS.md`, negative control CRLF và chặn tham chiếu cũ.

## 3. Lệnh Build, Kiểm thử & Triển khai
- Kiểm tra cú pháp: `bash -n scripts/agy-vilao tests/test_bootstrap.sh && python3 -m py_compile scripts/agy_vilao_proxy.py scripts/vilao_models_filler.py`
- Kiểm thử toàn bộ trong `HOME` cô lập: `bash tests/test_bootstrap.sh`
- Tiêu chí PASS: `ALL_CHECKS_PASSED` (exit 0), `0` CR trên tệp POSIX/Python, `0` dòng trắng trong tệp mã nguồn, `AGENTS.md <= 24000` byte, không còn tham chiếu cũ ngoài phạm vi hiện hành.
- Kiểm chứng sync live trên máy: `MODELS_COUNT > 0` từ `~/.local/bin/agy-vilao key-status` (hoặc `agy-vilao key-status` trên Windows).

## 4. Hợp đồng Kỹ thuật & Bất biến
- Không chứa dòng trống trong mã nguồn (`.sh`, `.py`, `.ps1`, `.cmd`); tệp POSIX dùng LF, `.ps1`/`.cmd` dùng CRLF (`.gitattributes`).
- Wrapper luôn gắn `GEMINI_API_KEY="proxy-managed"` và `GOOGLE_GEMINI_BASE_URL=http://127.0.0.1:18789` cho tiến trình `agy --no-server --settings ~/.config/agy-vilao-proxy/settings.json`, không đụng `~/.gemini/antigravity-cli/settings.json` (giữ nguyên đăng nhập Google).
- Key chỉ lưu ở `~/.config/agy-vilao-proxy/env` (`chmod 600` trên POSIX, ACL chỉ chủ sở hữu trên Windows); tuyệt đối không ghi key vào Git, log hay `MEMORY.md`.
- `AGY_VILAO_EXTRA_MODELS` được lưu dạng JSON trong nháy đơn (`AGY_VILAO_EXTRA_MODELS='[...]'`) ở cả `agy-vilao` và `agy-vilao.ps1`.

## 5. Quyết định Kiến trúc & Bẫy Kỹ thuật Đã gặp
- Không dùng `agy-vilao models` làm cổng kiểm tra sync vì `agy` luôn trộn 25 model builtin vào đầu ra kể cả khi proxy hỏng; cổng chuẩn duy nhất là `MODELS_COUNT` của `key-status`.
- Trên catalog hỗn hợp (`opc/*` theo request và `bfly/*` theo token), alias `pro` (kể cả gọi trần `pro`/`flash`/`lite` hoặc `gemini-*`) ưu tiên nhánh `flash` trước fallback `last_text_id` để tránh trỏ nhầm sang model đắt hơn ở cuối danh sách hoặc gửi thẳng tên alias lên upstream gây HTTP 403.
- Khi client ngắt giữa luồng SSE hoặc upstream trả `Connection: close`, không trả socket vào `UPSTREAM_IDLE_POOL`; nếu socket pool cũ bị upstream đóng khi rảnh (`RemoteDisconnected`), proxy tự đóng và thử lại ngay trên kết nối mới.
- Cache đồng bộ (`SCHEMA_VERSION = 7`) lưu `extra_models_signature` để cập nhật `context`/`model_options` trong `AGY_VILAO_EXTRA_MODELS` có hiệu lực ngay khi `--refresh-if-stale`.

## 6. Trạng thái Hiện tại & Đầu việc Mở
- Hệ thống đã chuẩn hóa cho Linux, macOS và Windows trên `vilao` (`https://api.vilao.ai`).
- Đầu việc mở: theo dõi các thay đổi upstream từ `api.vilao.ai` và `agy` CLI để cập nhật bộ dịch schema/stream khi cần.
