---
trigger: model_decision
description: "Huong dan kien truc da nha cung cap cho Antigravity CLI (agy): google (mac dinh), vilao, va cach them nha cung cap OpenAI/Gemini moi qua proxy noi bo hoac ket noi truc tiep."
---
# Antigravity CLI Da Nha cung cap (`agy`) & Proxy Chuan hoa

Tai lieu nay mo ta cach van hanh **Antigravity CLI (`agy`)** voi co che chon nha cung cap thong nhat:
- Gọi truc tiep `agy` trong terminal tuong tac (TTY) se hien menu chon: **`google` (mac dinh)**, **`vilao`**, va bat ky nha cung cap nao duoc them vao `~/.config/agy-providers/providers.d/`.
- Goi qua co `--provider <id>` (`-P <id>`), bien moi truong `AGY_PROVIDER=<id>`, hoac khong co TTY (script/pipe) se tu dong chon thang nha cung cap chi dinh hoac mac dinh (`google`) ma khong chan stdin.
- Cac lenh quan tri noi bo cua `agy` (`conversations`, `usage`, `login`, `logout`, `update`, `server`, `mcp`, `plugin`, `acp`, `--version`, `--help`) duoc chuyen thang toi binary `agy` goc khong hoi chon.

## 1. Nguyen ly Hoat dong & Cach Them Nha cung cap Moi

1. **Loai `native` (`google`, mac dinh):**
   - Dung truc tiep tai khoan Google OAuth va `~/.gemini/antigravity-cli/settings.json`, khong qua proxy, khong ghi de bien moi truong.
2. **Loai `proxy` (`vilao` va cac cong OpenAI/Gemini tuy chon):**
   - `agy_models_filler.py` dong bo danh sach model tu `<upstream_base><models_path>` (mac dinh `/v1/models`) kem `EXTRA_MODELS` / `static_models`, ho tro loc theo mau glob (`AGY_INCLUDE_MODELS` / `AGY_EXCLUDE_MODELS` voi `*`, `?`), doc metadata (`context_length`, `top_provider`, `architecture`, `supported_parameters`), ton trong `AGY_SYNC_TIMEOUT_SECONDS`, dat model mac dinh (`AGY_DEFAULT_MODEL`), va ghi vao `~/.config/agy-providers/state/<id>/settings.json` (giu nguyen cau hinh Google goc).
   - `agy_proxy.py` chay tren loopback (`127.0.0.1:<port>`, mac dinh `18789` cho `vilao`, tu cap `18790+` cho provider moi), dich `Gemini /v1beta/models/...` <-> `OpenAI /v1/chat/completions` (hoac passthrough Gemini), ho tro `Authorization: Bearer`, custom `auth_header`/`auth_prefix`, connection pooling, anh xa `thinkingConfig` <-> `reasoning_effort` (`AGY_REASONING_EFFORT`), tran `AGY_MAX_OUTPUT_TOKENS`, strip tham so HTTP 400 (toi da 4 tang), retry co deadline cho `429`/`502`/`503`/`504`, cooldown va failover (`AGY_FALLBACK_MODELS`), alias tier (`AGY_TIER_LITE_MODEL`, `AGY_TIER_FLASH_MODEL`, `AGY_TIER_PRO_MODEL`) va strict stream termination.
   - `agy_cli.py` quan ly lease PID theo phien (`sessions/<pid>.pid`), cung cap `agy provider config` xem/tinh chinh bien an toan, tu bat proxy khi can va tu tat proxy khi phien cuoi cung thoat.
3. **Loai `direct_gemini`:**
   - Truyen thang `GEMINI_API_KEY` + `GOOGLE_GEMINI_BASE_URL` toi `agy` ma khong can proxy trung gian (phu hop endpoint Gemini thuan).

## 2. Luu Key & Cau hinh An toan (`chmod 600`)

API key va bien tinh chinh cua moi provider duoc luu rieng tai `~/.config/agy-providers/state/<id>/env` (`chmod 700` thu muc, `chmod 600` tep tren POSIX; owner-only ACL qua `icacls` tren Windows).

- **Bien moi truong chuan hoa:** Ho tro bien rieng theo nha cung cap (`VILAO_API_KEY`, `VILAO_UPSTREAM_BASE`, `AGY_<ID>_API_KEY`, `AGY_<ID>_UPSTREAM_BASE`) lan bien chung:
  - Ket noi & giao thuc: `AGY_PROVIDER_API_KEY`, `AGY_PROVIDER_UPSTREAM_BASE`, `AGY_PROXY_HOST`, `AGY_PROXY_PORT`, `AGY_PROXY_PROTOCOL` (`auto|openai|gemini`).
  - Model & dong bo: `AGY_MAX_CONTEXT` (`64000..1000000`, mac dinh `256000`), `AGY_MAX_OUTPUT_TOKENS` (`1024..131072`, mac dinh `65536`), `AGY_DEFAULT_MODEL`, `AGY_INCLUDE_MODELS`, `AGY_EXCLUDE_MODELS`, `AGY_EXTRA_MODELS`, `AGY_SYNC_TTL_SECONDS`, `AGY_SYNC_TIMEOUT_SECONDS`.
  - Do on dinh & reasoning: `AGY_UPSTREAM_TIMEOUT`, `AGY_MIN_INTERVAL_MS`, `AGY_FAILOVER` (`1`/`0`), `AGY_FALLBACK_MODELS`, `AGY_COOLDOWN_SECONDS`, `AGY_MAX_RETRY_WAIT`, `AGY_RETRY_DEADLINE_SECONDS`, `AGY_STRICT_STREAM_TERMINATION`, `AGY_REASONING_EFFORT` (`off|none|minimal|low|medium|high|xhigh`), `AGY_TIER_LITE_MODEL`, `AGY_TIER_FLASH_MODEL`, `AGY_TIER_PRO_MODEL`.
- **Vilao AI mac dinh:** `https://api.vilao.ai` (tai lieu `https://vilao.ai/vi/docs/quickstart`). Loi `401` la key sai/thieu, `402` la het so du, `403` la model chua duoc subscribe vao API key tren Vilao Console (`LLM -> API Keys -> Subscriptions`).
- **Loc & tinh chinh nhanh bang CLI:** Chay `agy provider config <id>` de xem cau hinh (an toan khong lo key), hoac `agy provider config <id> --set KEY=VALUE --unset KEY --model <model_id>` de cap nhat `env` (`chmod 600`), tu dong sync va khoi dong lai proxy neu dang chay.
- **Model ngoai `/v1/models` & loc glob:** Khai bao `AGY_EXTRA_MODELS` (JSON list, luu trong nhay don trong `env`), `AGY_INCLUDE_MODELS` va `AGY_EXCLUDE_MODELS` (chuoi tach bang dau phay hoac JSON list, ho tro ky tu dai dien `*`, `?`).

## 3. Lenh Quan tri Nha cung cap (`agy provider ...` & `/agy-provider`)

```bash
agy
agy --provider vilao -p "Reply OK"
agy --provider vilao --model opc/deepseek-v4.1-flash -p "Reply OK"
agy provider list
agy provider default google
agy provider set-key vilao
agy provider key-status vilao
agy provider sync vilao
agy provider config vilao
agy provider config vilao --set AGY_MAX_CONTEXT=128000 --set AGY_REASONING_EFFORT=medium --model opc/deepseek-v4.1-flash
agy provider add openrouter --upstream https://openrouter.ai/api/v1
agy provider set-key openrouter
agy provider remove openrouter
```

### 3.1 Phan biet `key-status` va `models` khi kiem chung

- **`agy provider key-status <id>` la cong kiem chung that.** `MODELS_COUNT: <n>` phan anh so model dong bo thanh cong tu endpoint vao `settings.json` cua `<id>`. `MODELS_COUNT: 0` nghia la sync loi hoac key chua co quyen truy cap model nao.
- **`agy provider models <id>` KHONG dung de kiem chung sync.** `agy` luon tron 25 model builtin cua chinh no vao ket qua in ra, nen danh sach khong bao gio rong ngay ca khi key sai hoac proxy tat.

### 3.2 Do gioi han context thuc te cua model

```bash
KEY=$(grep -E '^(VILAO_API_KEY|AGY_[A-Z0-9_]+_API_KEY)=' ~/.config/agy-providers/state/vilao/env | head -n1 | cut -d= -f2 | tr -d '"')
MODEL_ID="opc/custom-model"
N=262144
BODY=$(python3 -c "import json;print(json.dumps({'model':'$MODEL_ID','messages':[{'role':'user','content':'x'*$N}],'max_tokens':1}))")
printf '%s' "$BODY" | curl -sS -o /tmp/ctx_probe.json -w 'HTTP:%{http_code}\n' --max-time 300 -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' -d @- https://api.vilao.ai/v1/chat/completions
```

`HTTP 200` nghia la nguong `N` con trong cua so context; `HTTP 413` (`CONTEXT_LENGTH_EXCEEDED`) nghia la da vuot.
