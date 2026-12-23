# Project Memory

## 1. Tổng quan & Mục tiêu
- Nền tảng: Linux, macOS (POSIX bash) và Windows (PowerShell 5.1 / `.cmd`), Python 3 stdlib thuần.
- Mục tiêu: Cung cấp Root Rules toàn cục (`~/.gemini/AGENTS.md`, `~/.gemini/config/rules/`), global skills (`/agy-provider`, `/auto-compact`), hook ngưỡng nén ngữ cảnh (`hooks.json`), kịch bản tự cài (`BOOTSTRAP.md`) và toolchain `agy` đa nhà cung cấp (`google` mặc định, `vilao`, cùng khả năng mở rộng qua `providers.d/*.json`).

## 2. Cấu trúc & Tệp Lõi
- `README.md` & `BOOTSTRAP.md`: Chỉ dẫn thực thi và quy trình cài đặt 7 bước (Bước 0–6) bảo toàn binary `agy` gốc.
- `AGENTS.md`: Bộ quy tắc toàn cục (`<= 24.000` byte, cài vào `~/.gemini/AGENTS.md`).
- `ANTIGRAVITY_SETUP.md` & `AGY_PROVIDERS.md`: Tối ưu `~/.gemini/`, đặc tả selector `agy`, proxy chuẩn hóa và cách thêm nhà cung cấp mới.
- `MEMORY_TEMPLATE.md`: Mẫu 6 mục chuẩn cho `./MEMORY.md`.
- `skills/agy-provider/SKILL.md`: Global skill `/agy-provider` quản lý key, sync model và thêm/xóa nhà cung cấp.
- `skills/auto-compact/SKILL.md`: Global skill `/auto-compact` lưu `MEMORY.md`, nén hội thoại nhàn rỗi (`agy conversations compact`) và tạo lệnh `/compact`.
- `hooks/hooks.json` & `hooks/auto_compact_guard.py`: Hook `PreInvocation` đọc token từ `transcript.jsonl` nhắc nén theo ngưỡng + cooldown.
- `scripts/agy_providers.py`: Registry nhà cung cấp (`google`, `vilao`, `providers.d/*.json`), lưu key/config (`chmod 600` / ACL) và chuẩn hóa biến `AGY_*`.
- `scripts/agy_models_filler.py`: Đồng bộ `/v1/models` + `EXTRA_MODELS` + `static_models` (lọc glob `INCLUDE`/`EXCLUDE_MODELS`, cache schema v10).
- `scripts/agy_proxy.py`: Proxy HTTP/1.1 dịch Gemini <-> OpenAI, pool keep-alive, ánh xạ `thinkingConfig`/`reasoning_effort`, failover `AGY_FALLBACK_MODELS`, strip HTTP 400 và retry/cooldown 429.
- `scripts/agy_cli.py`, `scripts/agy`, `scripts/agy.ps1`, `scripts/agy.cmd`: Bộ khởi chạy `agy` thống nhất, lệnh `agy provider config`, chọn nhà cung cấp TTY/non-TTY và fast-path lệnh native.
- `tests/test_bootstrap.sh` & `.github/workflows/bootstrap-guards.yml`: Kiểm thử đầu-cuối, PTY selector, migration, HTTP loopback/hook và CI.

## 3. Lệnh Build, Kiểm thử & Triển khai
- Kiểm tra cú pháp: `bash -n scripts/agy tests/test_bootstrap.sh && python3 -m py_compile scripts/agy_providers.py scripts/agy_models_filler.py scripts/agy_proxy.py scripts/agy_cli.py hooks/auto_compact_guard.py`
- Kiểm thử toàn bộ: `bash tests/test_bootstrap.sh`
- Tiêu chí PASS: `ALL_CHECKS_PASSED` (exit 0), `0` CR trên tệp POSIX/Python, `0` dòng trắng trong mã nguồn, `AGENTS.md <= 24000` byte, `MEMORY.md <= 6000` byte, `MODELS_COUNT > 0` từ `agy provider key-status <id>`.

## 4. Hợp đồng Kỹ thuật & Bất biến
- Không dòng trống trong mã nguồn (`.sh`, `.py`, `.ps1`, `.cmd`, `scripts/agy`); POSIX dùng LF, `.ps1`/`.cmd` dùng CRLF.
- `scripts/agy` phải mang dấu `# AGY_PROVIDER_WRAPPER` trong 256 byte đầu; bootstrap chỉ chuyển `~/.local/bin/agy` sang `~/.local/share/agy-providers/native/agy` khi chưa có dấu này (lũy đẳng).
- `google` mặc định `exec` thẳng binary gốc; `proxy` provider gắn `GEMINI_API_KEY="proxy-managed"` và `GOOGLE_GEMINI_BASE_URL` tới loopback riêng, không sửa `~/.gemini/antigravity-cli/settings.json`.
- API key chỉ lưu trong `~/.config/agy-providers/state/<id>/env` (`chmod 600` / ACL chủ sở hữu); không ghi vào Git, log hay `MEMORY.md`.

## 5. Quyết định Kiến trúc & Bẫy Kỹ thuật Đã gặp
- Gom toàn bộ logic quản lý provider/proxy/model vào Python 3 (`agy_cli.py` + `agy_providers.py`), rút `scripts/agy` & `scripts/agy.ps1` thành shim mỏng để loại bỏ trùng lặp Bash/PowerShell và tránh lệch tính năng.
- `scripts/agy` kiểm tra fast-path cho lệnh hệ thống (`--version`, `--help`, `conversations`, `update`, `usage`) và chỉ đọc 256 byte đầu bằng `head -c 256` để tránh quét nhầm 374 MB binary `agy`; không chặn `agy provider` trong subshell của `agy`.
- Kiến trúc hợp nhất hoàn toàn dùng biến cấu hình chuẩn `AGY_*` và hồ sơ provider khai báo tại `~/.config/agy-providers/`; không còn giữ mã di trú hay tương thích ngược của các trình bao cũ.
- `agy provider models` luôn trộn 25 model builtin của `agy`, nên cổng kiểm tra đồng bộ bắt buộc là `MODELS_COUNT` trong `agy provider key-status`.

## 6. Trạng thái Hiện tại & Đầu việc Mở
- Đã triển khai `agy` đa nhà cung cấp trên VPS (`google` mặc định, `vilao` cổng `18789`, `tokenrouter` cổng `18790`) và nâng cấp cấu hình proxy/model (`agy provider config`, lọc glob `INCLUDE`/`EXCLUDE_MODELS`, `reasoning_effort`, `AGY_FALLBACK_MODELS`, `AGY_MAX_OUTPUT_TOKENS`, schema v10).
- Kiểm thử `bash tests/test_bootstrap.sh` đạt `ALL_CHECKS_PASSED`.
