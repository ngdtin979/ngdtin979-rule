---
trigger: model_decision
description: "Huong dan cau hinh OpenCode v2 (~/.config/opencode/opencode.json) dung provider CKEY (https://api.xah.io/v1), danh sach model toi uu va cau noi Termux."
---
# Hướng dẫn Cấu hình OpenCode v2 (CKEY API & Termux Bridge)

Tài liệu này hướng dẫn cấu hình `~/.config/opencode/opencode.json` (`chmod 600`) dùng **CKEY LLM API (`https://ckey.vn/llm-api/setup`)** và cầu nối Termux -> Ubuntu PRoot.

## 1. Nguyên tắc Bảo mật
- Chỉ lưu cấu hình chứa API key tại `~/.config/opencode/opencode.json` với quyền `chmod 600`.
- Không xuất bản sao cấu hình chứa API key (như `open.json`) ra `/sdcard` hay thư mục dùng chung, và không đưa API key thật vào kho lưu trữ Git; dùng biến môi trường `CKEY_API_KEY` hoặc điền trực tiếp trên máy cục bộ.

## 2. Cấu hình Provider CKEY (`https://api.xah.io/v1`) cho OpenCode v2

Lưu ý tương thích **OpenCode v2**:
- Trang web `ckey.vn/llm-api/setup` minh họa khóa cũ của OpenCode v1 (`provider`, `npm`, `options`, `agent`). Trên **OpenCode v2** (`https://opencode.ai/config.json`), sử dụng khóa chuẩn **`providers`**, **`agents`**, **`policies`**, **`package`: `"@opencode/ai/providers/openai-compatible"`**, **`settings`: `{ "baseURL": "https://api.xah.io/v1", "apiKey": "..." }`** và **`env`: `["CKEY_API_KEY"]`**.
- Khóa cứng toàn bộ OpenCode chỉ dùng duy nhất provider **`ckey`** (tắt provider mặc định `opencode/*` và mọi provider khác) bằng khối **`policies`**: đặt `provider.use` với `"*" -> "deny"` trước `"ckey" -> "allow"`.
- Thêm `"compatibility": { "reasoningField": "reasoning_content" }` để OpenCode v2 đọc đúng luồng suy luận của các model DeepSeek V4.1 Flash.
- Khai báo tường minh nhóm `models` đã kiểm chứng thực tế (`HTTP 200` + `tools`) thay vì `discovery` để lệnh `--standalone` có danh sách model tức thì, không kéo hơn 680 model cộng đồng từ `/v1/models` và tránh tuyến `404`/`503`/treo tool.
- Một số model trên `https://api.xah.io/v1/models` trả `context: 0` hoặc `null` (ví dụ `levuphong2909/deepseek-v4.1-flash-1017`, `levuphong2909/gemini-3.8-flash-high`, `levuphong2909/gpt-6-luna`). Bắt buộc gán giới hạn an toàn tối thiểu `context: 128000`, `output: 32768`; với các model công bố `1000000` (như `sypham98/claude-opus-5`, `sypham98/claude-opus-5-5`, `sypham98/glm-5.3-flash`, `sypham98/gpt-6-astra`, `daongocson12022004/gemini-3.8-flash-high`, `sypham98/qwen4-max`), đặt `context: 1000000`, `output: 65536`.
- Không điền `cost` bằng đơn vị VND vào `opencode.json` để tránh OpenCode TUI hiển thị nhầm đơn vị USD (`$`).

Mẫu cấu hình lõi trong `~/.config/opencode/opencode.json` (hợp nhất cùng khối `agents` trong `ORCHESTRATOR.md`):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "default_agent": "orchestrator",
  "policies": [
    { "action": "provider.use", "resource": "*", "effect": "deny" },
    { "action": "provider.use", "resource": "ckey", "effect": "allow" }
  ],
  "compaction": {
    "auto": true,
    "background": true
  },
  "model": "ckey/levuphong2909/deepseek-v4.1-flash-1017",
  "providers": {
    "ckey": {
      "name": "CKEY",
      "env": ["CKEY_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": {
        "baseURL": "https://api.xah.io/v1",
        "apiKey": "sk-YOUR_CKEY_API_KEY"
      },
      "compatibility": {
        "reasoningField": "reasoning_content"
      },
      "models": {
        "sypham98/claude-opus-5": {
          "name": "sypham98/claude-opus-5",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "sypham98/claude-opus-5-5": {
          "name": "sypham98/claude-opus-5-5",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "anhyeu00m/claude-opus-5": {
          "name": "anhyeu00m/claude-opus-5",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "sypham98/claude-sonnet-5": {
          "name": "sypham98/claude-sonnet-5",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "tranhieu13102003/claude-haiku-5-5": {
          "name": "tranhieu13102003/claude-haiku-5-5",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "levuphong2909/deepseek-v4.1-flash-1017": {
          "name": "levuphong2909/deepseek-v4.1-flash-1017",
          "limit": { "context": 128000, "output": 32768 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "sypham98/deepseek-v4-pro": {
          "name": "sypham98/deepseek-v4-pro",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "sypham98/glm-5.3-flash": {
          "name": "sypham98/glm-5.3-flash",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "sypham98/glm-5.3": {
          "name": "sypham98/glm-5.3",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "levuphong2909/gemini-3.8-flash-high": {
          "name": "levuphong2909/gemini-3.8-flash-high",
          "limit": { "context": 128000, "output": 32768 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "daongocson12022004/gemini-3.8-flash-high": {
          "name": "daongocson12022004/gemini-3.8-flash-high",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "sypham98/gpt-6-astra": {
          "name": "sypham98/gpt-6-astra",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "levuphong2909/gpt-6-luna": {
          "name": "levuphong2909/gpt-6-luna",
          "limit": { "context": 128000, "output": 32768 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "sypham98/qwen4-max": {
          "name": "sypham98/qwen4-max",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "sypham98/kimi-k3": {
          "name": "sypham98/kimi-k3",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        },
        "claude-opus-5": {
          "name": "claude-opus-5",
          "limit": { "context": 200000, "output": 32768 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "claude-sonnet-4.6": {
          "name": "claude-sonnet-4.6",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true }
        },
        "deepseek-v4.1-flash": {
          "name": "deepseek-v4.1-flash",
          "limit": { "context": 128000, "output": 32768 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true }
        }
      }
    }
  }
}
```

## 3. Cầu nối Termux -> Ubuntu PRoot (`~/bin/opencode`)

Vì binary chính thức của OpenCode dùng glibc (`linux-arm64`), trên Android chạy OpenCode bên trong `proot-distro login ubuntu` và tạo cầu nối tại `/data/data/com.termux/files/home/bin/opencode` (`chmod 755`, 0 dòng trắng, kèm symlink `opencode2 -> opencode`, chỉ chuyển tiếp `CKEY_API_KEY` cùng biến GitHub/proxy/`OPENCODE_*`):

```bash
#!/data/data/com.termux/files/usr/bin/bash
env_args=(--env "LANG=C.UTF-8" --env "LC_ALL=C.UTF-8")
for var in \
  CKEY_API_KEY \
  GITHUB_TOKEN GH_TOKEN HTTP_PROXY HTTPS_PROXY NO_PROXY http_proxy https_proxy no_proxy; do
  if [ -n "${!var:-}" ]; then
    env_args+=(--env "${var}=${!var}")
  fi
done
for var in $(compgen -v OPENCODE_ 2>/dev/null); do
  if [ -n "${!var:-}" ]; then
    env_args+=(--env "${var}=${!var}")
  fi
done
exec proot-distro login ubuntu --work-dir "$(pwd)" "${env_args[@]}" -- /root/.opencode/bin/opencode "$@"
```

## 4. Kiểm chứng

```bash
opencode --standalone debug config
opencode --standalone models | grep '^ckey/'
! opencode --standalone models | grep -qv '^ckey/'
```
