# Kịch bản Tự động Khởi tạo Antigravity & OpenCode (`BOOTSTRAP.md`)

**Quy tắc thực thi:** Khi được gọi từ **Antigravity (`agy`)** (hoặc agent đang hoạt động), chạy thẳng từ **Bước 1 đến Bước 7** không dừng hỏi xác nhận (chỉ dừng duy nhất ở Bước 3 nếu hoàn toàn không có CKEY API key trong prompt lẫn trên máy). Sau khi clone về `~/.config/ngdtin979-rule`, đọc mọi tệp hướng dẫn trực tiếp từ thư mục local đó (không cần fetch web thêm). Tuyệt đối không ghi API key vào `./AGENTS.md`, `./MEMORY.md`, mã nguồn dự án, kho Git hay tin nhắn trả lời.

## Bước 1: Kéo Quy tắc cho Antigravity, OpenCode và Dự án Hiện tại

1. Kéo kho lưu trữ về `~/.config/ngdtin979-rule`:
   ```bash
   if [ -d ~/.config/ngdtin979-rule/.git ]; then
     git -C ~/.config/ngdtin979-rule pull --ff-only
   else
     mkdir -p ~/.config
     git clone https://github.com/ngdtin979/ngdtin979-rule.git ~/.config/ngdtin979-rule
   fi
   ```
2. Cài quy tắc toàn cục cho **Antigravity (`~/.gemini/`)** (chỉ chép các tệp có YAML frontmatter `trigger: model_decision` vào `~/.gemini/config/rules/` để không bị Antigravity loại bỏ hoặc ăn cạn ngân sách `20.000` token):
   ```bash
   mkdir -p ~/.gemini/config/rules
   cp ~/.config/ngdtin979-rule/AGENTS.md ~/.gemini/AGENTS.md
   cp ~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md ~/.config/ngdtin979-rule/OPENCODE_CONFIG.md ~/.config/ngdtin979-rule/ORCHESTRATOR.md ~/.config/ngdtin979-rule/AUTO_COMPACT.md ~/.config/ngdtin979-rule/MEMORY_TEMPLATE.md ~/.gemini/config/rules/
   rm -f ~/.gemini/GEMINI.md ~/.gemini/config/GEMINI.md
   ```
3. Cài quy tắc toàn cục và tài liệu tham chiếu cho **OpenCode (`~/.config/opencode/`)**:
   ```bash
   mkdir -p ~/.config/opencode/rules
   cp ~/.config/ngdtin979-rule/AGENTS.md ~/.config/opencode/AGENTS.md
   cp ~/.config/ngdtin979-rule/*.md ~/.config/opencode/rules/
   rm -f ~/.config/opencode/GEMINI.md
   ```
4. Tạo `./AGENTS.md` tại thư mục dự án hiện tại bằng công cụ ghi tệp theo đúng mẫu trong `~/.config/ngdtin979-rule/PROJECT_AGENTS_BRIDGE.md` (không chép toàn văn ~22 KB). Nếu tồn tại `./GEMINI.md` cầu nối cũ không chứa quy tắc riêng biệt ngoài cầu nối, xóa `./GEMINI.md` để tránh nạp đôi.
5. Kiểm tra `./MEMORY.md`: nếu chưa có và dự án đã có từ 2 tệp mã nguồn trở lên, khảo sát thực tế rồi khởi tạo `./MEMORY.md` theo mẫu bên trong `~/.config/ngdtin979-rule/MEMORY_TEMPLATE.md` (`<= 6.000` byte, không dùng YAML frontmatter trong `./MEMORY.md`).

## Bước 2: Tối ưu Cấu hình Antigravity (`agy`)

Theo `~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md`:
1. Kiểm tra `wc -c ~/.gemini/AGENTS.md` phải `<= 24000` byte.
2. Nếu tồn tại `~/.gemini/antigravity-cli/settings.json` (hoặc đang chạy trên Antigravity CLI), hợp nhất an toàn (giữ nguyên `model`, `orchestrator`, `trustedWorkspaces`, tuyệt đối không ghi đè đăng nhập Google bằng `modelProvider` trừ khi người dùng yêu cầu) để bảo đảm có `"usageIndicators": ["context"]` (hiển thị `%` ngữ cảnh nhắc `/compact`).

## Bước 3: Xác định CKEY API Key (`https://ckey.vn/llm-api/setup`, 3 Mức Ưu tiên)

1. **Ưu tiên 1 — Key đi kèm ngay trong prompt của người dùng:** Nếu tin nhắn của người dùng kèm chuỗi `sk-...` cạnh link repo, dùng ngay key đó và đi tiếp sang Bước 4, **KHÔNG hỏi lại**.
2. **Ưu tiên 2 — Key đã có sẵn trên máy:** Nếu prompt không kèm key nhưng `~/.config/opencode/opencode.json` đã có `providers.ckey.settings.apiKey` hợp lệ (không rỗng, không phải `sk-YOUR_CKEY_API_KEY`) hoặc biến môi trường `CKEY_API_KEY` đã được đặt, tái sử dụng luôn và đi tiếp sang Bước 4 (chỉ hỏi lại nếu Bước 4 trả về `401` hoặc `403`).
3. **Ưu tiên 3 — Chưa có key ở cả hai nơi:** Dừng lại hỏi đúng 1 câu ngắn xin CKEY API key từ `https://ckey.vn/llm-api/setup` (dạng `sk-...`); nhận xong chạy tiếp ngay từ Bước 4 đến Bước 7.

## Bước 4: Xác thực API Key, Quét `https://api.xah.io/v1/models` & Chọn Cặp Orchestrator Thực tế

1. Gọi danh sách model từ CKEY:
   ```bash
   curl -fsSL -H "Authorization: Bearer <API_KEY>" https://api.xah.io/v1/models
   ```
   - Xác định nhóm model đang tồn tại theo thứ tự ưu tiên từ `ORCHESTRATOR.md`:
     - Planner (`orchestrator`, `plan`): `sypham98/claude-opus-5` -> `rouyea98/claude-opus-5-5` -> `sypham98/claude-opus-5-5` -> `anhyeu00m/claude-opus-5` -> `sypham98/claude-sonnet-5`.
     - Executor (`executor`, `build`, `general`, `explore`): `levuphong2909/deepseek-v4.1-flash-1214` -> `tdsang1999/deepseek-v4-1-flash-1017` -> `levuphong2909/deepseek-v4.1-flash-1017` -> `mainnewnol/gpt-6-luna` -> `levuphong2909/gpt-6-luna` -> `deepseek-v4.1-flash`.
     - Compaction & Nền (`compaction`, `summary`, `title`): `sypham98/glm-5.3-flash` -> `anhyeu00m/glm-5.3` -> `tranhieu13102003/claude-haiku-5-5`.
     - Planner Uncensored (`orchestrator-uncensored`): `pandaka/deepseek-v4.1-flash-1017-uncensored` (phí cố định theo request, `ctx=1000000`).
     - Executor Uncensored (`executor-uncensored`): `thanhnhan9023/deepseek-v4.1-flash-Uncensored` (phí cố định theo request, `ctx=0`, khác uploader với `pandaka`); tùy chọn output dài: `lucesenpai/deepseek-v4.1-flash-1214-uncensored`.
2. Gửi thử `POST https://api.xah.io/v1/chat/completions` (`stream: true`, `max_tokens: 120`, kèm mảng `tools`) với ứng viên Planner, Executor, Compaction và cặp Uncensored để xác thực key, HTTP `200` và khả năng gọi công cụ qua SSE (không timeout, không rỗng `tool_calls`):
   - Nếu trả về `401`, báo lỗi key không hợp lệ và hỏi lại người dùng ở Bước 3.
   - Nếu một model ứng viên trả lỗi tạm thời hoặc không còn active, tự động chuyển sang model fallback kế tiếp trong danh sách đã trả về `200`.
3. Áp giới hạn an toàn cho từng model đưa vào `opencode.json`: nếu `/v1/models` trả `context == 0`, đặt `limit.context = 128000`, `limit.output = 32768`; nếu `context == 1000000` (hoặc lớn hơn) và `max_output == 0`, đặt `limit.output = 32768`, ngược lại đặt tối đa `65536`. Không ghi trường `cost` bằng số VND.

## Bước 5: Cấu hình `~/.config/opencode/opencode.json` & Plugin Tự động `/compact`

1. Dùng công cụ ghi tệp ghi/hợp nhất `~/.config/opencode/opencode.json` (loại bỏ hoàn toàn mọi provider cũ):
   - `"$schema": "https://opencode.ai/config.json"`
   - `"default_agent": "orchestrator"`
   - `"policies"`: `[{ "action": "provider.use", "resource": "*", "effect": "deny" }, { "action": "provider.use", "resource": "ckey", "effect": "allow" }]` (dồn 100% OpenCode về `ckey`, chặn provider mặc định `opencode/*`)
   - `"compaction": { "auto": true, "background": true }`
   - `"model"` = `ckey/<executor>` đã kiểm chứng ở Bước 4
   - `"agents"` đầy đủ từ `~/.config/ngdtin979-rule/ORCHESTRATOR.md` (`orchestrator`, `executor`, `orchestrator-uncensored`, `executor-uncensored`, `plan`, `build`, `general`, `explore`, `compaction`, `summary`, `title`) với các model đã chọn ở Bước 4
   - `"providers": { "ckey": ... }` từ `~/.config/ngdtin979-rule/OPENCODE_CONFIG.md` kèm `apiKey` thật (`package: "@opencode/ai/providers/openai-compatible"`, `baseURL: "https://api.xah.io/v1"`, `compatibility: { "reasoningField": "reasoning_content" }`), chỉ giữ đúng 6 model đã chọn và kiểm chứng ở Bước 4 trong `providers.ckey.models` (3 chuẩn + 3 uncensored; không thêm model thừa).
2. Đặt quyền bảo mật:
   ```bash
   chmod 600 ~/.config/opencode/opencode.json
   ```
3. Tạo thư mục `~/.config/opencode/plugins` và ghi nguyên văn mã nguồn `~/.config/opencode/plugins/auto-compact.js` (v2, ngưỡng `120K`/`80K` + cooldown `12` message) từ `~/.config/ngdtin979-rule/AUTO_COMPACT.md` (**0 dòng trắng**), kiểm tra `grep -c '^$' ~/.config/opencode/plugins/auto-compact.js` trả về `0`.

## Bước 6: Kiểm tra Cầu nối Termux & Chống Đơ PRoot (nếu chạy trên Android)

Nếu tồn tại `/data/data/com.termux/files/home`:
1. Kiểm tra `~/bin/opencode` và `~/bin/agy` đã truyền `LANG=C.UTF-8`, `LC_ALL=C.UTF-8`, `CKEY_API_KEY`, `OPENCODE_*`, không có dòng trống và qua `bash -n`.
2. Kiểm tra `~/.termux/termux.properties` và `/usr/local/bin/tail` theo Bước 3 của `~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md`.

## Bước 7: Kiểm chứng Thực tế & Báo cáo

1. Chạy lần lượt:
   ```bash
   wc -c ~/.gemini/AGENTS.md ~/.config/opencode/AGENTS.md
   opencode --standalone debug config
   opencode --standalone debug agents
   opencode --standalone models | grep '^ckey/'
   ! opencode --standalone models | grep -qv '^ckey/'
   timeout 40 opencode --standalone run --archived --agent orchestrator "Reply with only OK. Do not call any tools or subagents."
   timeout 40 opencode --standalone run --archived --agent build "Reply with only OK. Do not call any tools."
   timeout 90 opencode --standalone run --archived --agent orchestrator-uncensored "Use the subagent tool to invoke executor-uncensored with the prompt: Reply with only SUBAGENT_OK. Do not call any tools. After it returns, reply with only the exact text returned by executor-uncensored."
   ```
2. Kiểm chứng `auto-compact` v2 theo Bước 4 của `~/.config/ngdtin979-rule/AUTO_COMPACT.md` (unit test ngưỡng `120K`/`80K` + cooldown `12` message + kiểm phiên ngắn không bị nén thừa; nhắc chạy `opencode service restart` nếu đang có daemon nền và không có TUI đang bận).
3. Báo cáo ngắn gọn bằng văn bản thuần túy (không emoji, tuyệt đối không in lại API key): các tệp Antigravity + OpenCode + dự án đã thiết lập, cặp model CKEY Orchestrator đang hoạt động, kết quả kiểm chứng thực tế, và nhắc người dùng gõ `/compact` nếu ngữ cảnh Antigravity đã cao.
