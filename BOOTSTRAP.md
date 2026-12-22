# Kịch bản Tự động Khởi tạo Antigravity Root Rules & Vilao Proxy (`BOOTSTRAP.md`)

**Quy tắc thực thi:** Khi được gọi từ **Antigravity (`agy`)** (hoặc agent đang hoạt động), chạy thẳng từ **Bước 0 đến Bước 6** **không dừng hỏi xác nhận và không dừng hỏi Vilao API key**. Sau khi clone về `~/.config/ngdtin979-rule`, đọc mọi tệp hướng dẫn và sao chép script trực tiếp từ thư mục local đó. Tuyệt đối không ghi API key vào `./AGENTS.md`, `./MEMORY.md`, mã nguồn dự án, kho Git hay tin nhắn trả lời.

**Chuẩn tên gọi:** Lệnh, skill và tệp dùng tên `agy-vilao` / `/vilao-api` / `agy_vilao_proxy.py`. Biến môi trường chính là `VILAO_API_KEY`, `VILAO_UPSTREAM_BASE`, `AGY_VILAO_PROXY_HOST`, `AGY_VILAO_PROXY_PORT`.

## Bước 0: Kiểm tra trước (Preflight) — Bắt buộc, chạy trước mọi thao tác

Xác minh từng tệp nguồn thực sự tồn tại. Nếu thiếu một tệp, dừng ngay và báo rõ tên tệp thiếu, không chạy tiếp các bước sau:

```bash
RULE_REPO="${HOME}/.config/ngdtin979-rule"
for REQUIRED_FILE in \
  "${RULE_REPO}/AGENTS.md" \
  "${RULE_REPO}/ANTIGRAVITY_SETUP.md" \
  "${RULE_REPO}/AGY_VILAO_PROXY.md" \
  "${RULE_REPO}/MEMORY_TEMPLATE.md" \
  "${RULE_REPO}/skills/vilao-api/SKILL.md" \
  "${RULE_REPO}/skills/auto-compact/SKILL.md" \
  "${RULE_REPO}/hooks/hooks.json" \
  "${RULE_REPO}/hooks/auto_compact_guard.py" \
  "${RULE_REPO}/scripts/agy-vilao" \
  "${RULE_REPO}/scripts/agy-vilao.ps1" \
  "${RULE_REPO}/scripts/agy-vilao.cmd" \
  "${RULE_REPO}/scripts/agy_vilao_proxy.py" \
  "${RULE_REPO}/scripts/vilao_models_filler.py" ; do
  if [ ! -f "${REQUIRED_FILE}" ]; then
    echo "PREFLIGHT_FAIL: thieu tep ${REQUIRED_FILE}" >&2
    exit 1
  fi
done
echo "PREFLIGHT_OK"
```

```powershell
$RuleRepo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
$RequiredFiles = @(
    "AGENTS.md", "ANTIGRAVITY_SETUP.md", "AGY_VILAO_PROXY.md", "MEMORY_TEMPLATE.md",
    "skills\vilao-api\SKILL.md", "skills\auto-compact\SKILL.md",
    "hooks\hooks.json", "hooks\auto_compact_guard.py",
    "scripts\agy-vilao", "scripts\agy-vilao.ps1",
    "scripts\agy-vilao.cmd", "scripts\agy_vilao_proxy.py",
    "scripts\vilao_models_filler.py"
)
$MissingFiles = @()
foreach ($RelativeFile in $RequiredFiles) {
    $FullPath = Join-Path $RuleRepo $RelativeFile
    if (-not (Test-Path $FullPath -PathType Leaf)) {
        $MissingFiles += $FullPath
    }
}
if ($MissingFiles.Count -gt 0) {
    foreach ($MissingFile in $MissingFiles) {
        Write-Error "PREFLIGHT_FAIL: thieu tep $MissingFile"
    }
    exit 1
}
Write-Output "PREFLIGHT_OK"
```

## Bước 1: Kéo Kho Lưu trữ về `~/.config/ngdtin979-rule`

```bash
if [ -d ~/.config/ngdtin979-rule/.git ]; then
  git -C ~/.config/ngdtin979-rule pull --ff-only
else
  mkdir -p ~/.config
  git clone https://github.com/ngdtin979/ngdtin979-rule.git ~/.config/ngdtin979-rule
fi
```

```powershell
$RuleRepo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
if (Test-Path (Join-Path $RuleRepo ".git")) {
    git -C $RuleRepo pull --ff-only
} else {
    New-Item -ItemType Directory -Force -Path (Split-Path $RuleRepo) | Out-Null
    git clone https://github.com/ngdtin979/ngdtin979-rule.git $RuleRepo
}
```

Chạy lại **Bước 0** sau khi clone hoặc pull xong.

## Bước 2: Cài đặt Root Rules, Skills & Hook Tự động Toàn cục (`~/.gemini/`)

1. Chép quy tắc toàn cục, các tài liệu `trigger: model_decision`, các global skill (`/vilao-api`, `/auto-compact`) và hook ngưỡng nén ngữ cảnh (`hooks.json` + `auto_compact_guard.py`) vào `~/.gemini/`:
   ```bash
   mkdir -p ~/.gemini/config/rules ~/.gemini/config/skills/vilao-api ~/.gemini/config/skills/auto-compact ~/.gemini/config/hooks
   cp ~/.config/ngdtin979-rule/AGENTS.md ~/.gemini/AGENTS.md
   cp ~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md ~/.config/ngdtin979-rule/AGY_VILAO_PROXY.md ~/.config/ngdtin979-rule/MEMORY_TEMPLATE.md ~/.gemini/config/rules/
   cp ~/.config/ngdtin979-rule/skills/vilao-api/SKILL.md ~/.gemini/config/skills/vilao-api/SKILL.md
   cp ~/.config/ngdtin979-rule/skills/auto-compact/SKILL.md ~/.gemini/config/skills/auto-compact/SKILL.md
   cp ~/.config/ngdtin979-rule/hooks/auto_compact_guard.py ~/.gemini/config/hooks/auto_compact_guard.py
   cp ~/.config/ngdtin979-rule/hooks/hooks.json ~/.gemini/config/hooks.json
   rm -f ~/.gemini/GEMINI.md ~/.gemini/config/GEMINI.md
   wc -c ~/.gemini/AGENTS.md
   ```
   - Kiểm tra `wc -c ~/.gemini/AGENTS.md` phải `<= 24000` byte.
   ```powershell
   $RuleRepo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
   $GeminiDir = Join-Path $env:USERPROFILE ".gemini"
   New-Item -ItemType Directory -Force -Path (Join-Path $GeminiDir "config\rules"), (Join-Path $GeminiDir "config\skills\vilao-api"), (Join-Path $GeminiDir "config\skills\auto-compact"), (Join-Path $GeminiDir "config\hooks") | Out-Null
   Copy-Item (Join-Path $RuleRepo "AGENTS.md") (Join-Path $GeminiDir "AGENTS.md") -Force
   foreach ($RuleFile in @("ANTIGRAVITY_SETUP.md", "AGY_VILAO_PROXY.md", "MEMORY_TEMPLATE.md")) {
       Copy-Item (Join-Path $RuleRepo $RuleFile) (Join-Path $GeminiDir "config\rules") -Force
   }
   Copy-Item (Join-Path $RuleRepo "skills\vilao-api\SKILL.md") (Join-Path $GeminiDir "config\skills\vilao-api\SKILL.md") -Force
   Copy-Item (Join-Path $RuleRepo "skills\auto-compact\SKILL.md") (Join-Path $GeminiDir "config\skills\auto-compact\SKILL.md") -Force
   Copy-Item (Join-Path $RuleRepo "hooks\auto_compact_guard.py") (Join-Path $GeminiDir "config\hooks\auto_compact_guard.py") -Force
   $HookPython = Get-Command python -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch "WindowsApps" } | Select-Object -First 1 -ExpandProperty Source
   $HookCmd = if ($HookPython) { "`"$HookPython`" hooks/auto_compact_guard.py" } else { "python hooks/auto_compact_guard.py" }
   $HooksConfig = Get-Content (Join-Path $RuleRepo "hooks\hooks.json") -Raw -Encoding UTF8 | ConvertFrom-Json
   $HooksConfig.'auto-compact-guard'.PreInvocation[0].command = $HookCmd
   $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
   [System.IO.File]::WriteAllText((Join-Path $GeminiDir "config\hooks.json"), ($HooksConfig | ConvertTo-Json -Depth 6), $Utf8NoBom)
   foreach ($LegacyFile in @("GEMINI.md", "config\GEMINI.md")) {
       Remove-Item (Join-Path $GeminiDir $LegacyFile) -Force -ErrorAction SilentlyContinue
   }
   $AgentsBytes = (Get-Item (Join-Path $GeminiDir "AGENTS.md")).Length
   Write-Output "AGENTS_BYTES=$AgentsBytes"
   if ($AgentsBytes -gt 24000) {
       Write-Error "AGENTS.md vuot 24000 byte: $AgentsBytes"
       exit 1
   }
   ```
2. Hợp nhất an toàn `"usageIndicators": ["context"]` vào `~/.gemini/antigravity-cli/settings.json` (giữ nguyên đăng nhập tài khoản Google, `model`, `orchestrator` và `trustedWorkspaces`, tuyệt đối không ghi đè `modelProvider` vào tệp gốc này).
3. **Không tự tạo `./AGENTS.md` cho từng dự án:** Root Rules tại `~/.gemini/AGENTS.md` + `~/.gemini/config/rules/` tự động áp dụng cho mọi thư mục làm việc. Chỉ tạo `./MEMORY.md` theo `MEMORY_TEMPLATE.md` khi bắt đầu làm việc thực tế trên một dự án có từ 2 tệp mã nguồn trở lên.

## Bước 3: Cài đặt `agy-vilao` Di động từ `~/.config/ngdtin979-rule/scripts/`

Luôn cài đặt đầy đủ bộ script di động (`$HOME`-based, 0 dòng trắng) ngay cả khi chưa có Vilao API key.

1. Sao chép bộ script POSIX:
   ```bash
   mkdir -p ~/.local/share/agy-vilao-proxy ~/.local/bin
   cp ~/.config/ngdtin979-rule/scripts/vilao_models_filler.py ~/.local/share/agy-vilao-proxy/vilao_models_filler.py
   cp ~/.config/ngdtin979-rule/scripts/agy_vilao_proxy.py ~/.local/share/agy-vilao-proxy/agy_vilao_proxy.py
   cp ~/.config/ngdtin979-rule/scripts/agy-vilao ~/.local/bin/agy-vilao
   chmod 755 ~/.local/bin/agy-vilao
   ```
2. Bảo đảm `~/.local/bin` nằm trong `PATH` (`~/.bashrc` / `~/.zshrc` nếu chưa có).
3. **Chuẩn hóa xuống dòng sau khi chép (bắt buộc, không bỏ qua).** Bản clone trên Windows với `core.autocrlf=true` để CRLF trong `scripts/agy-vilao`. Kernel Linux sau đó không tìm thấy interpreter (`env: 'bash\r': No such file or directory`, exit 127) và `bash -n` báo exit 2. `.gitattributes` đã ép `eol=lf`, nhưng vẫn phải kiểm tra thật sau khi chép:
   ```bash
   for TARGET_SCRIPT in ~/.local/bin/agy-vilao ; do
     CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
     if [ "${CARRIAGE_RETURN_COUNT}" -ne 0 ] ; then
       tr -d '\r' < "${TARGET_SCRIPT}" > "${TARGET_SCRIPT}.lf"
       cat "${TARGET_SCRIPT}.lf" > "${TARGET_SCRIPT}"
       rm -f "${TARGET_SCRIPT}.lf"
       echo "NORMALIZED_CRLF_STRIPPED: ${TARGET_SCRIPT} (${CARRIAGE_RETURN_COUNT} CR truoc khi sua)"
     fi
     CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
     if [ "${CARRIAGE_RETURN_COUNT}" -ne 0 ] ; then
       echo "FAIL: ${TARGET_SCRIPT} van con ${CARRIAGE_RETURN_COUNT} byte CR" >&2
       exit 1
     fi
     bash -n "${TARGET_SCRIPT}" || { echo "FAIL: bash -n loi tren ${TARGET_SCRIPT}" >&2; exit 1; }
   done
   echo "LINE_ENDINGS_OK"
   ```
   Dùng `tr` + `cat >` quen thuộc với POSIX, không dùng `sed -i` vì `sed -i` trên macOS/BSD đòi thêm tham số (`sed -i ''`), và không dùng `mv` vì `mv` sẽ đặt lại mode về 600 làm mất bit thực thi vừa `chmod`. `cat >` giữ nguyên inode và quyền của tệp. Dùng phép đếm byte CR (`tr -cd '\r' | wc -c`) chứ không dùng `grep $'\r'`, vì grep trên Git Bash mở tệp ở text mode, bỏ qua CR và luôn báo sạch giả tạo.
4. **Trên Windows (PowerShell 5.1) — bắt buộc, không được bỏ qua.** Bộ script POSIX ở mục 1 không chạy được trên Windows: `~/.local/bin/agy-vilao` là bash script, Windows không có `bash` trong `PATH` (đã kiểm tra: `bash NOT in PATH`) và `python3` trỏ vào Microsoft Store stub. Cài bằng các tệp `.py`, `.ps1`, `.cmd` vào đúng hai thư mục mà `agy-vilao.cmd` tìm kiếm:
   ```powershell
   $Repo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
   $ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-vilao-proxy"
   $BinDir = Join-Path $env:USERPROFILE ".local\bin"
   New-Item -ItemType Directory -Force -Path $ShareDir, $BinDir | Out-Null
   Copy-Item (Join-Path $Repo "scripts\vilao_models_filler.py") $ShareDir -Force
   Copy-Item (Join-Path $Repo "scripts\agy_vilao_proxy.py") $ShareDir -Force
   Copy-Item (Join-Path $Repo "scripts\agy-vilao.ps1") $ShareDir -Force
   Copy-Item (Join-Path $Repo "scripts\agy-vilao.cmd") $BinDir -Force
   ```
   - `agy-vilao.cmd` tự tìm `..\share\agy-vilao-proxy\agy-vilao.ps1`, nên hai thư mục đích phải đúng như trên.
   - Bảo đảm `%USERPROFILE%\.local\bin` nằm trong `PATH`, sau đó kiểm tra bằng `agy-vilao key-status`.

## Tên lệnh theo nền tảng (áp dụng cho Bước 4 đến Bước 6)

Hai nền tảng gọi cùng một lệnh bằng hai tệp khác nhau. Dùng đúng dòng của nền tảng đang chạy:

- **Linux, macOS:** `~/.local/bin/agy-vilao <lệnh>` (bash script, cài ở Bước 3 mục 1).
- **Windows PowerShell 5.1:** `agy-vilao <lệnh>` (`%USERPROFILE%\.local\bin\agy-vilao.cmd`, cài ở Bước 3 mục 4; `%USERPROFILE%\.local\bin` phải nằm trong `PATH`).

Trên Windows **không tồn tại** tệp `~/.local/bin/agy-vilao`, chỉ có `agy-vilao.cmd`. Chép nguyên dòng bash của Linux sang Windows sẽ lỗi `No such file or directory` với exit 127. Đã đo trên máy Windows thật ngày 2026-12-21: `posix_wrapper_present=no`, `step5_bash_exit=127`; cùng lệnh qua `.cmd` trả về `KEY_STATUS: configured` và `MODELS_COUNT` thực tế.

## Bước 4: Tự động Cấu hình Vilao API Key Nếu Đã Có (Không Hỏi Lại)

1. **Ưu tiên 1 — Key đi kèm ngay trong prompt (`sk-...`):** Lưu trực tiếp qua stdin để không lộ trong `ps` hoặc trong lịch sử lệnh:
   ```bash
   printf '%s\n' '<KEY_FROM_PROMPT>' | ~/.local/bin/agy-vilao set-key --no-sync
   ```
   ```powershell
   '<KEY_FROM_PROMPT>' | agy-vilao set-key --no-sync
   ```
   Windows PowerShell 5.1 không có `printf`; chuỗi trong dấu nháy đơn được ghi thẳng vào stdin của tệp `.cmd`, và `set-key` đọc stdin khi `[Console]::IsInputRedirected` đúng.
2. **Ưu tiên 2 — Key đã có sẵn trên máy:** Kiểm tra `~/.config/agy-vilao-proxy/env` (`VILAO_API_KEY`) hoặc biến môi trường `$VILAO_API_KEY`. Nếu có trong `$VILAO_API_KEY` mà chưa có tệp `env`, lưu lại:
   ```bash
   printf '%s\n' "$VILAO_API_KEY" | ~/.local/bin/agy-vilao set-key --no-sync
   ```
   ```powershell
   $env:VILAO_API_KEY | agy-vilao set-key --no-sync
   ```
3. **Ưu tiên 3 — Chưa có key ở cả hai nơi:** **KHÔNG dừng hỏi người dùng.** Bỏ qua bước đồng bộ live và đi tiếp sang Bước 5–6; người dùng có thể tự nhập key bất kỳ lúc nào bằng lệnh `/vilao-api <sk-...>` trong `agy` hoặc `agy-vilao set-key` ngoài terminal.

## Bước 5: Kiểm chứng Thực tế

**Cổng PASS/FAIL duy nhất là `MODELS_COUNT` trong `key-status`.** Đó là số model thật đã đồng bộ từ `<VILAO_UPSTREAM_BASE>/v1/models` và ghi vào `settings.json`.

- **Nếu đã có Vilao API key:**
  ```bash
  ~/.local/bin/agy-vilao sync
  ~/.local/bin/agy-vilao key-status
  ```
  ```powershell
  agy-vilao sync
  agy-vilao key-status
  ```
  - `agy-vilao sync` phải in ra bảng model. Nếu trả về `401`, báo rõ key không hợp lệ và hướng dẫn chạy `/vilao-api <valid-sk-...>`. Nếu `MODELS_COUNT` là `0`, báo rõ key chưa subscribe model nào trên Vilao Console (`Console -> LLM -> API Keys -> Subscriptions`).
  - `key-status` phải báo `KEY_STATUS: configured` và `MODELS_COUNT` lớn hơn 0. `MODELS_COUNT: 0` hoặc `KEY_STATUS: missing` là **FAIL** của bước sync, phải báo lại cho người dùng.
- **Tuyệt đối không dùng `agy-vilao models` làm cổng kiểm tra.** Lệnh này chỉ gọi `agy --no-server --settings <proxy settings> models`, và `agy` tự trộn 25 model builtin của chính nó (`gemini-4-neon-*`, `gemini-4-carbon-*`, `gemini-4-hydrogen-*`, `gemini-4-argon-*`, `gemini-3.8-flash-*`, `gemini-3.7-flash-*`, `gemini-3.6-flash-*`, `gemini-3.1-pro-*`) vào danh sách trả về. Vì vậy danh sách **không bao giờ rỗng** kể cả khi proxy chết và key sai; đếm dòng của `models` không chứng minh được gì. Chỉ dùng `models` để xem `agy` sẽ chào những model nào, hiểu rằng builtin luôn xuất hiện.
- **Nếu chưa có Vilao API key:**
  ```bash
  ~/.local/bin/agy-vilao key-status
  ~/.local/bin/agy-vilao help
  ls -la ~/.gemini/config/skills/vilao-api/SKILL.md ~/.gemini/config/skills/auto-compact/SKILL.md ~/.gemini/config/hooks.json ~/.gemini/config/hooks/auto_compact_guard.py
  ```
  ```powershell
  agy-vilao key-status
  agy-vilao help
  Get-Item (Join-Path $env:USERPROFILE ".gemini\config\skills\vilao-api\SKILL.md"), (Join-Path $env:USERPROFILE ".gemini\config\skills\auto-compact\SKILL.md"), (Join-Path $env:USERPROFILE ".gemini\config\hooks.json"), (Join-Path $env:USERPROFILE ".gemini\config\hooks\auto_compact_guard.py")
  ```

## Bước 6: Báo cáo Kết quả

Báo cáo ngắn gọn bằng văn bản thuần túy (không emoji, tuyệt đối không in lại API key):
- Root Rules đã cài tại `~/.gemini/AGENTS.md` và `~/.gemini/config/rules/`.
- Lệnh tùy biến `/vilao-api` (`~/.gemini/config/skills/vilao-api/SKILL.md`), `/auto-compact` (`~/.gemini/config/skills/auto-compact/SKILL.md`) và hook ngưỡng nén ngữ cảnh (`~/.gemini/config/hooks.json`) đã được cài đặt (nếu đang mở cùng phiên CLI, chạy `/skills reload` để nạp skill ngay).
- Trạng thái `agy-vilao` và model mặc định (nếu đã có key), hoặc hướng dẫn nhập key sau bằng `/vilao-api <sk-...>` (tài liệu `https://vilao.ai/vi/docs/quickstart`) hoặc `agy-vilao set-key` ngoài terminal.
