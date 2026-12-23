# Kịch bản Tự động Khởi tạo Antigravity Root Rules & Multi-Provider Toolchain (`BOOTSTRAP.md`)

**Quy tắc thực thi:** Khi được gọi từ **Antigravity (`agy`)** (hoặc agent đang hoạt động), chạy thẳng từ **Bước 0 đến Bước 6** **không dừng hỏi xác nhận và không dừng hỏi API key**. Sau khi clone về `~/.config/ngdtin979-rule`, đọc mọi tệp hướng dẫn và sao chép script trực tiếp từ thư mục local đó. Tuyệt đối không ghi API key vào `./AGENTS.md`, `./MEMORY.md`, mã nguồn dự án, kho Git hay tin nhắn trả lời.

**Chuẩn tên gọi:** Lệnh thống nhất là `agy` (wrapper đa nhà cung cấp) cùng lệnh con `agy provider <command>` và skill `/agy-provider`.

## Bước 0: Kiểm tra trước (Preflight) — Bắt buộc, chạy trước mọi thao tác

Xác minh từng tệp nguồn thực sự tồn tại. Nếu thiếu một tệp, dừng ngay và báo rõ tên tệp thiếu, không chạy tiếp các bước sau:

```bash
RULE_REPO="${HOME}/.config/ngdtin979-rule"
for REQUIRED_FILE in \
  "${RULE_REPO}/AGENTS.md" \
  "${RULE_REPO}/ANTIGRAVITY_SETUP.md" \
  "${RULE_REPO}/AGY_PROVIDERS.md" \
  "${RULE_REPO}/MEMORY_TEMPLATE.md" \
  "${RULE_REPO}/skills/agy-provider/SKILL.md" \
  "${RULE_REPO}/skills/auto-compact/SKILL.md" \
  "${RULE_REPO}/hooks/hooks.json" \
  "${RULE_REPO}/hooks/auto_compact_guard.py" \
  "${RULE_REPO}/scripts/agy" \
  "${RULE_REPO}/scripts/agy.ps1" \
  "${RULE_REPO}/scripts/agy.cmd" \
  "${RULE_REPO}/scripts/agy_cli.py" \
  "${RULE_REPO}/scripts/agy_providers.py" \
  "${RULE_REPO}/scripts/agy_proxy.py" \
  "${RULE_REPO}/scripts/agy_models_filler.py" ; do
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
    "AGENTS.md", "ANTIGRAVITY_SETUP.md", "AGY_PROVIDERS.md", "MEMORY_TEMPLATE.md",
    "skills\agy-provider\SKILL.md", "skills\auto-compact\SKILL.md",
    "hooks\hooks.json", "hooks\auto_compact_guard.py",
    "scripts\agy", "scripts\agy.ps1", "scripts\agy.cmd",
    "scripts\agy_cli.py", "scripts\agy_providers.py",
    "scripts\agy_proxy.py", "scripts\agy_models_filler.py"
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

1. Chép quy tắc toàn cục, các tài liệu `trigger: model_decision`, global skills (`/agy-provider`, `/auto-compact`) và hook ngưỡng nén ngữ cảnh (`hooks.json` + `auto_compact_guard.py`) vào `~/.gemini/`:
   ```bash
   mkdir -p ~/.gemini/config/rules ~/.gemini/config/skills/agy-provider ~/.gemini/config/skills/auto-compact ~/.gemini/config/hooks
   cp ~/.config/ngdtin979-rule/AGENTS.md ~/.gemini/AGENTS.md
   cp ~/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md ~/.config/ngdtin979-rule/AGY_PROVIDERS.md ~/.config/ngdtin979-rule/MEMORY_TEMPLATE.md ~/.gemini/config/rules/
   cp ~/.config/ngdtin979-rule/skills/agy-provider/SKILL.md ~/.gemini/config/skills/agy-provider/SKILL.md
   cp ~/.config/ngdtin979-rule/skills/auto-compact/SKILL.md ~/.gemini/config/skills/auto-compact/SKILL.md
   cp ~/.config/ngdtin979-rule/hooks/auto_compact_guard.py ~/.gemini/config/hooks/auto_compact_guard.py
   cp ~/.config/ngdtin979-rule/hooks/hooks.json ~/.gemini/config/hooks.json
   wc -c ~/.gemini/AGENTS.md
   ```
   - Kiểm tra `wc -c ~/.gemini/AGENTS.md` phải `<= 24000` byte.
   ```powershell
   $RuleRepo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
   $GeminiDir = Join-Path $env:USERPROFILE ".gemini"
   New-Item -ItemType Directory -Force -Path (Join-Path $GeminiDir "config\rules"), (Join-Path $GeminiDir "config\skills\agy-provider"), (Join-Path $GeminiDir "config\skills\auto-compact"), (Join-Path $GeminiDir "config\hooks") | Out-Null
   Copy-Item (Join-Path $RuleRepo "AGENTS.md") (Join-Path $GeminiDir "AGENTS.md") -Force
   foreach ($RuleFile in @("ANTIGRAVITY_SETUP.md", "AGY_PROVIDERS.md", "MEMORY_TEMPLATE.md")) {
       Copy-Item (Join-Path $RuleRepo $RuleFile) (Join-Path $GeminiDir "config\rules") -Force
   }
   Copy-Item (Join-Path $RuleRepo "skills\agy-provider\SKILL.md") (Join-Path $GeminiDir "config\skills\agy-provider\SKILL.md") -Force
   Copy-Item (Join-Path $RuleRepo "skills\auto-compact\SKILL.md") (Join-Path $GeminiDir "config\skills\auto-compact\SKILL.md") -Force
   Copy-Item (Join-Path $RuleRepo "hooks\auto_compact_guard.py") (Join-Path $GeminiDir "config\hooks\auto_compact_guard.py") -Force
   $HookPython = Get-Command python -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch "WindowsApps" } | Select-Object -First 1 -ExpandProperty Source
   $HookCmd = if ($HookPython) { "`"$HookPython`" hooks/auto_compact_guard.py" } else { "python hooks/auto_compact_guard.py" }
   $HooksConfig = Get-Content (Join-Path $RuleRepo "hooks\hooks.json") -Raw -Encoding UTF8 | ConvertFrom-Json
   $HooksConfig.'auto-compact-guard'.PreInvocation[0].command = $HookCmd
   $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
   [System.IO.File]::WriteAllText((Join-Path $GeminiDir "config\hooks.json"), ($HooksConfig | ConvertTo-Json -Depth 6), $Utf8NoBom)
   $AgentsBytes = (Get-Item (Join-Path $GeminiDir "AGENTS.md")).Length
   Write-Output "AGENTS_BYTES=$AgentsBytes"
   if ($AgentsBytes -gt 24000) {
       Write-Error "AGENTS.md vuot 24000 byte: $AgentsBytes"
       exit 1
   }
   ```
2. Hợp nhất an toàn `"usageIndicators": ["context"]` vào `~/.gemini/antigravity-cli/settings.json` (giữ nguyên đăng nhập tài khoản Google, `model`, `orchestrator` và `trustedWorkspaces`, tuyệt đối không ghi đè `modelProvider` vào tệp gốc này).
3. **Không tự tạo `./AGENTS.md` cho từng dự án:** Root Rules tại `~/.gemini/AGENTS.md` + `~/.gemini/config/rules/` tự động áp dụng cho mọi thư mục làm việc. Chỉ tạo `./MEMORY.md` theo `MEMORY_TEMPLATE.md` khi bắt đầu làm việc thực tế trên một dự án có từ 2 tệp mã nguồn trở lên.

## Bước 3: Cài đặt Bộ `agy` Đa Nhà cung cấp từ `~/.config/ngdtin979-rule/scripts/`

Luôn bảo toàn binary `agy` gốc trước khi cài wrapper thống nhất vào `~/.local/bin/agy` (POSIX) hoặc `%USERPROFILE%\.local\bin\agy.cmd` (Windows).

1. Sao chép toolchain POSIX và bảo toàn binary `agy` gốc (lũy đẳng):
   ```bash
   mkdir -p ~/.local/share/agy-providers/native ~/.local/bin
   for PY_FILE in agy_providers.py agy_models_filler.py agy_proxy.py agy_cli.py; do
     cp ~/.config/ngdtin979-rule/scripts/"${PY_FILE}" ~/.local/share/agy-providers/"${PY_FILE}"
   done
   if [ -e ~/.local/bin/agy ] && ! head -c 256 ~/.local/bin/agy 2>/dev/null | grep -F "AGY_PROVIDER_WRAPPER" >/dev/null; then
     if [ -L ~/.local/bin/agy ]; then
       RESOLVED_AGY=$(python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' ~/.local/bin/agy 2>/dev/null || readlink ~/.local/bin/agy)
       if [ -n "${RESOLVED_AGY}" ] && [ -x "${RESOLVED_AGY}" ]; then
         ln -sf "${RESOLVED_AGY}" ~/.local/share/agy-providers/native/agy
       fi
       rm -f ~/.local/bin/agy
     else
       mv -f ~/.local/bin/agy ~/.local/share/agy-providers/native/agy
     fi
   fi
   cp ~/.config/ngdtin979-rule/scripts/agy ~/.local/bin/agy
   chmod 755 ~/.local/bin/agy
   ```
2. Bảo đảm `~/.local/bin` nằm trong `PATH` (`~/.bashrc` / `~/.zshrc` / `~/.profile`).
3. **Chuẩn hóa xuống dòng sau khi chép (bắt buộc, không bỏ qua).** Bản clone trên Windows với `core.autocrlf=true` để CRLF trong `scripts/agy`, khiến Linux báo `env: 'bash\r': No such file or directory` (exit 127) và `bash -n` báo exit 2. Dùng `tr` + `cat >` (giữ nguyên inode và mode `755`) cho cả wrapper lẫn các tệp Python:
   ```bash
   for TARGET_SCRIPT in ~/.local/bin/agy ~/.local/share/agy-providers/agy_providers.py ~/.local/share/agy-providers/agy_models_filler.py ~/.local/share/agy-providers/agy_proxy.py ~/.local/share/agy-providers/agy_cli.py; do
     CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
     if [ "${CARRIAGE_RETURN_COUNT}" -ne 0 ]; then
       tr -d '\r' < "${TARGET_SCRIPT}" > "${TARGET_SCRIPT}.lf"
       cat "${TARGET_SCRIPT}.lf" > "${TARGET_SCRIPT}"
       rm -f "${TARGET_SCRIPT}.lf"
       echo "NORMALIZED_CRLF_STRIPPED: ${TARGET_SCRIPT} (${CARRIAGE_RETURN_COUNT} CR truoc khi sua)"
     fi
     CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
     if [ "${CARRIAGE_RETURN_COUNT}" -ne 0 ]; then
       echo "FAIL: ${TARGET_SCRIPT} van con ${CARRIAGE_RETURN_COUNT} byte CR" >&2
       exit 1
     fi
   done
   bash -n ~/.local/bin/agy || { echo "FAIL: bash -n loi tren ~/.local/bin/agy" >&2; exit 1; }
   echo "LINE_ENDINGS_OK"
   ```
4. **Trên Windows (PowerShell 5.1) — bắt buộc, không được bỏ qua.** Chép các tệp `.py` + `agy.ps1` vào `%USERPROFILE%\.local\share\agy-providers` và `agy.cmd` vào `%USERPROFILE%\.local\bin`, đồng thời đặt `%USERPROFILE%\.local\bin` lên trước `%LOCALAPPDATA%\agy\bin` trong `PATH` người dùng để gọi `agy` đi qua wrapper (tự tìm `agy.exe` gốc mà không cần di chuyển):
   ```powershell
   $Repo = Join-Path $env:USERPROFILE ".config\ngdtin979-rule"
   $ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-providers"
   $BinDir = Join-Path $env:USERPROFILE ".local\bin"
   New-Item -ItemType Directory -Force -Path $ShareDir, $BinDir | Out-Null
   foreach ($ScriptFile in @("agy_providers.py", "agy_models_filler.py", "agy_proxy.py", "agy_cli.py", "agy.ps1")) {
       Copy-Item (Join-Path $Repo "scripts\$ScriptFile") $ShareDir -Force
   }
   Copy-Item (Join-Path $Repo "scripts\agy.cmd") $BinDir -Force
   $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
   $PathParts = @()
   if ($UserPath) {
       $PathParts = $UserPath -split ';' | Where-Object { $_ -and ($_.TrimEnd('\') -ne $BinDir.TrimEnd('\')) }
   }
   [Environment]::SetEnvironmentVariable("Path", ((@($BinDir) + $PathParts) -join ';'), "User")
   if (($env:Path -split ';')[0].TrimEnd('\') -ne $BinDir.TrimEnd('\')) {
       $env:Path = "$BinDir;$env:Path"
   }
   ```

## Tên lệnh theo nền tảng (áp dụng cho Bước 4 đến Bước 6)

Hai nền tảng gọi cùng một lệnh `agy provider ...` (trên Windows đặt `%USERPROFILE%\.local\bin` trước `%LOCALAPPDATA%\agy\bin` trong `PATH` để gọi `agy.cmd` thay vì `agy.exe` gốc):

- **Linux, macOS:** `~/.local/bin/agy provider <lệnh>` (hoặc `agy provider <lệnh>` khi `~/.local/bin` nằm trong `PATH`).
- **Windows PowerShell 5.1:** `agy provider <lệnh>` (`%USERPROFILE%\.local\bin\agy.cmd`).

## Bước 4: Tự động Cấu hình API Key (Không Hỏi Lại)

1. **Ưu tiên 1 — Key đi kèm ngay trong prompt (`sk-...`):** Lưu trực tiếp cho `vilao` qua stdin để không lộ trong `ps` hoặc lịch sử lệnh:
   ```bash
   printf '%s\n' '<KEY_FROM_PROMPT>' | ~/.local/bin/agy provider set-key vilao --no-sync
   ```
   ```powershell
   '<KEY_FROM_PROMPT>' | agy provider set-key vilao --no-sync
   ```
2. **Ưu tiên 2 — Biến môi trường `$VILAO_API_KEY` (hoặc `~/.config/agy-providers/state/vilao/env` đã cấu hình sẵn):**
   ```bash
   printf '%s\n' "$VILAO_API_KEY" | ~/.local/bin/agy provider set-key vilao --no-sync
   ```
   ```powershell
   $env:VILAO_API_KEY | agy provider set-key vilao --no-sync
   ```
3. **Ưu tiên 3 — Chưa có key ở cả hai nơi:** **KHÔNG dừng hỏi người dùng.** Đi tiếp sang Bước 5–6; người dùng có thể nhập key sau bằng `/agy-provider` trong `agy` hoặc `agy provider set-key vilao` ngoài terminal (hoặc chỉ dùng `google` mặc định).

## Bước 5: Kiểm chứng Thực tế

**Cổng PASS/FAIL thật là `MODELS_COUNT` trong `agy provider key-status <id>`** (không dùng `agy provider models` vì `agy` luôn trộn 25 model builtin).

- **Nếu đã có Vilao API key:**
  ```bash
  ~/.local/bin/agy provider sync vilao
  ~/.local/bin/agy provider key-status vilao
  ~/.local/bin/agy provider list
  ```
  ```powershell
  agy provider sync vilao
  agy provider key-status vilao
  agy provider list
  ```
  - `key-status` phải báo `KEY_STATUS: configured` và `MODELS_COUNT` lớn hơn 0 (`MODELS_COUNT: 0` là FAIL của bước sync — kiểm tra subscription trên Vilao Console hoặc HTTP 401/402/403).
- **Nếu chưa có Vilao API key:**
  ```bash
  ~/.local/bin/agy provider list
  ~/.local/bin/agy provider key-status vilao
  ~/.local/bin/agy provider help
  ls -la ~/.gemini/config/skills/agy-provider/SKILL.md ~/.gemini/config/skills/auto-compact/SKILL.md ~/.gemini/config/hooks.json ~/.gemini/config/hooks/auto_compact_guard.py
  ```
  ```powershell
  agy provider list
  agy provider key-status vilao
  agy provider help
  Get-Item (Join-Path $env:USERPROFILE ".gemini\config\skills\agy-provider\SKILL.md"), (Join-Path $env:USERPROFILE ".gemini\config\skills\auto-compact\SKILL.md"), (Join-Path $env:USERPROFILE ".gemini\config\hooks.json"), (Join-Path $env:USERPROFILE ".gemini\config\hooks\auto_compact_guard.py")
  ```

## Bước 6: Báo cáo Kết quả

Báo cáo ngắn gọn bằng văn bản thuần túy (không emoji, tuyệt đối không in lại API key):
- Root Rules đã cài tại `~/.gemini/AGENTS.md` và `~/.gemini/config/rules/`.
- Lệnh `/agy-provider` (`~/.gemini/config/skills/agy-provider/SKILL.md`), `/auto-compact` (`~/.gemini/config/skills/auto-compact/SKILL.md`) và hook `~/.gemini/config/hooks.json` đã cài đặt (nếu đang mở cùng phiên CLI, chạy `/skills reload`).
- `agy` thống nhất đã sẵn sàng: chạy `agy` trực tiếp để chọn `google` (mặc định) hoặc `vilao`, thêm nhà cung cấp mới bằng `agy provider add <id> --upstream <url>`, và nạp key sau bằng `agy provider set-key <id>` hoặc `/agy-provider`.
