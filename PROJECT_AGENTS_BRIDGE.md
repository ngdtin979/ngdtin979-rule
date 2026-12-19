# Project Rules Bridge (`PROJECT_AGENTS_BRIDGE.md`)

Mỗi dự án dùng một tệp `./AGENTS.md` gọn nhẹ thay vì chép toàn văn quy tắc toàn cục (~22 KB), vì cả **Antigravity (`agy`)** và **OpenCode v2** đều tự động gộp quy tắc toàn cục (`~/.gemini/AGENTS.md` hoặc `~/.config/opencode/AGENTS.md`) với `./AGENTS.md` trong cùng phiên (chép toàn văn sẽ gây nạp trùng ~44 KB ngữ cảnh và làm cạn ngân sách quy tắc `20.000` token của Antigravity).

## Nội dung Mẫu cho `./AGENTS.md`

```markdown
# Project Rules Bridge (Antigravity + OpenCode)

Dự án này áp dụng toàn bộ quy tắc toàn cục từ `ngdtin979/ngdtin979-rule` tại `~/.gemini/AGENTS.md` + `~/.gemini/config/rules/` (cho Antigravity) và `~/.config/opencode/AGENTS.md` + `~/.config/opencode/rules/` (cho OpenCode v2 dùng CKEY API).

## Quy tắc Cấp Dự án

1. Đọc `./MEMORY.md` đầu phiên nếu tồn tại (`Mã nguồn & Runtime > MEMORY.md`), cập nhật tại chỗ (`<= 6.000` byte) khi thay đổi kiến trúc, tệp lõi, lệnh hoặc bất biến.
2. Không lặp lại toàn văn quy tắc toàn cục và không dùng `@MEMORY.md` tại đây để tránh nạp trùng ngữ cảnh khi Antigravity hoặc OpenCode kết hợp quy tắc toàn cục với `./AGENTS.md`.
3. Nếu môi trường mới chưa cấu hình đủ Antigravity (`~/.gemini/AGENTS.md`), OpenCode (`providers.ckey`, `orchestrator`/`executor`, `local.auto-compact`), đọc `~/.config/ngdtin979-rule/BOOTSTRAP.md` (hoặc `~/.config/opencode/rules/`) để thiết lập và kiểm chứng thực tế trước tác vụ lớn.
```
