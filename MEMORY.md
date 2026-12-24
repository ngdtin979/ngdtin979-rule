# Project Memory

## 1. Tổng quan & Mục tiêu
- Kiến trúc thuần **NASM `x86_64` Assembly + GNU `ld`** (zero Python, zero wrapper shell): biên dịch thành một binary multi-call duy nhất cho **Linux `x86_64`** (`bin/agy` ELF64) và **Windows `x86_64`** (`bin/agy.exe` PE64), build + kiểm thử tự động trên GitHub Actions.
- Mục tiêu: Cung cấp Root Rules toàn cục (`~/.gemini/AGENTS.md`, `~/.gemini/config/rules/`), global skills (`/agy-provider`, `/auto-compact`, `/team`), subagents (`team-worker`, `team-critic`, `team-auditor`), hook `PreInvocation` đa vai trò (`auto_compact_guard`), proxy tối ưu prompt cache + reasoning `max`, và skip quyền mức runtime trong `settings.json`.

## 2. Cấu trúc & Tệp Lõi
- `Makefile` & `src/abi.inc`: Build dual-OS (`-f elf64` + `libc`/`libcurl` cho Linux; `-f win64 -DWIN64` với `%define wrt` / `%define ..plt` cho Windows).
- `src/sha256.asm`, `src/strbuf.asm`, `src/json.asm`: SHA-256, dynamic buffer, path ops (`\\` + `C:` trên Windows, `HOME=/...` -> `USERPROFILE` fallback), JSON arena parser/serializer.
- `src/http_client.asm`, `src/win64_rt.asm`, `src/win64_http.asm`: Transport HTTP đồng nhất (`libcurl` + POSIX trên Linux; UCRT/Kernel32/Winsock2 + `WinHTTP` trên Windows).
- `src/providers.asm`, `src/models_sync.asm`, `src/proxy_trans.asm`, `src/proxy.asm`: Registry provider, sync `/v1/models` (`AGY_MAX_CONTEXT=1000000`, `AGY_MAX_OUTPUT_TOKENS=131072`, `AGY_REASONING_EFFORT=max`), proxy đa luồng dịch Gemini <-> OpenAI, cache (`prompt_cache_key`, `cache_control`), step-down HTTP 400 (`max->xhigh->high->strip`), failover `429`/`5xx`.
- `src/cli.asm`, `src/hook_compact.asm`, `src/main.asm`: Dispatcher `_start`/`main` (`auto_compact_guard`, `__proxy`, `cli_main`), PTY/console selector, quản lý PID/session, đồng bộ `always-proceed` vào `settings.json` và tước `--dangerously-skip-permissions`.
- `tests/`: Bộ kiểm thử ASM + bash thuần (`test_unit.asm`, `stub_upstream.asm`, `stub_native_agy.asm`, `pty_run.asm`, `test_bootstrap.sh`, `test_win64.sh`).
- `.github/workflows/bootstrap-guards.yml` & `.gitattributes`: Matrix CI `ubuntu-latest` + `windows-latest` (MSYS2 UCRT64), kiểm tra LF / zero dòng trắng / retired refs, build + test và upload artifact `agy-linux-x86_64` + `agy-windows-x86_64`.

## 3. Lệnh Build, Kiểm thử & Triển khai
- Linux build & full E2E: `make clean && make test && make strip` (`ALL_CHECKS_PASSED`).
- Windows cross-assemble check trên Linux: `make win64-obj`.
- Windows native build & E2E (MSYS2 UCRT64): `make clean && make test-win64 && make strip-win64` (`ALL_WIN64_CHECKS_PASSED`).
- Cài Linux runtime: `make install` (cài `~/.local/bin/agy` và symlink `~/.gemini/config/hooks/auto_compact_guard` sau khi bảo toàn binary gốc).

## 4. Hợp đồng Kỹ thuật & Bất biến
- Tuyệt đối zero Python, zero dòng trắng trong `Makefile`, `src/*`, `tests/*`, giữ `AGENTS.md <= 24000` byte và `MEMORY.md <= 6000` byte.
- Wrapper marker `"AGY_PROVIDER_WRAPPER"` trong `.note.agy` (ELF offset sớm) và `.rdata` (PE64 trong 2MB đầu) để không ghi đè hoặc exec-loop chính mình.
- Runtime luôn đặt `agentMode: accept-edits`, `toolPermission: always-proceed`, `allowNonWorkspaceAccess: true`, `artifactReviewPolicy: always-proceed` trong `~/.gemini/antigravity-cli/settings.json` thay vì truyền `--dangerously-skip-permissions`.
- API key chỉ lưu trong `~/.config/agy-providers/state/<id>/env` (`chmod 600` trên POSIX), không xuất hiện trong Git, log hay `MEMORY.md`.

## 5. Quyết định Kiến trúc & Bẫy Kỹ thuật Đã gặp
- Chuẩn hóa toàn bộ codebase dùng SysV ABI nội bộ + `win64_rt.asm`/`win64_http.asm` adapter (`snprintf` đổi `%ld` -> `%lld` cho Win64 UCRT, `_O_BINARY` + mapping cờ `O_CREAT/TRUNC/APPEND`, `setsockopt` `SO_REUSEADDR`, `--allow-multiple-definition` trong `WIN_LDFLAGS`, và macro `ALLOC_STACK` trong `src/abi.inc` probe từng bước `3584` byte chống lỗi guard-page Windows với frame `>= 4096` byte).
- Trên Windows Git Bash (`HOME=/tmp/...`), POSIX path bị Win32 `CreateFileA` từ chối; `get_home_dir` và `cli_get_home` bỏ qua `HOME` bắt đầu bằng single `/` để rơi sang `USERPROFILE`.
- Ngưỡng hook `400K` token + cooldown `24` bước bảo toàn prefix prompt cache cho model `512K`–`1M`.

## 6. Trạng thái Hiện tại & Đầu việc Mở
- Cập nhật **v3.4.0**: truyền tải trọn vẹn 5 toán tử Phản tư Bậc 3 vào `AGENTS.md` + đồng bộ docs/skills; nâng cấp `src/proxy.asm` (`GET /health` phát `"version"`), `src/cli.asm` (`tune_agy_settings_at_path`, `auto_tune_agy_settings_if_present`, tự động hot-reload proxy cũ khi nhàn rỗi), và `src/hook_compact.asm` (`SessionStart` tự tối ưu `settings.json` + `[agy-runtime]`, `PreInvocation` `[loop-guard]` mỗi 12 bước qua `detect_consecutive_tool_spin`, `PreToolUse` bảo vệ chéo POSIX/Android/Windows `cmd`/`powershell`/`rd`/`Remove-Item`/`format`).
- Bộ kiểm thử: `14/14` unit tests (`test_unit.asm`), `test_bootstrap.sh`, `test_win64.sh`, và kiểm chứng thực tế qua `vilao` (`kazz/zai-org/glm-5.3-flash`).
