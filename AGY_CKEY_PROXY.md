---
trigger: model_decision
description: "Huong dan thiet lap proxy CKEY truc tiep cho Antigravity CLI (agy-ckey) va cong cu tu dong dien uu dai CKEY."
---
# Antigravity CLI (`agy-ckey`) + Proxy CKEY & Tu dong Dien Uu dai

Tai lieu nay huong dan thiet lap **Antigravity CLI (`agy`)** ket noi truc tiep voi **CKEY (`https://api.xah.io`)** thong qua proxy chuan hoa noi bo (`127.0.0.1:18789`) va bo tu dong dien uu dai `ckey_deals_filler.py`, giu nguyen cau hinh tai khoan Google goc tai `~/.gemini/antigravity-cli/settings.json`.

## 1. Nguyen ly Hoat dong & Ly do Can Proxy Noi bo

- **Endpoint goc CKEY:** `https://api.xah.io/v1beta/models/<provider>/<model>:streamGenerateContent?alt=sse` (xac thuc `Authorization: Bearer <CKEY_API_KEY>`).
- **Van de khi tro `agy` thang:** `agy 1.6.1` gui dinh nghia tool trong `parametersJsonSchema` (JSON Schema Draft 2020-12) va gui ket qua tool `functionResponse` voi `role: "model"`. Endpoint `/v1beta` cua CKEY bo qua `parametersJsonSchema`, lam moi tool call bi rong tham so (`args: {}`).
- **Giai phap (`agy_ckey_proxy.py`):** Proxy HTTP/1.1 (`Connection: close` + `Transfer-Encoding: chunked`) chay tren `127.0.0.1:18789`:
  1. Chuan hoa URL neu co tien to `http(s):/.../models/`.
  2. Chuyen `parametersJsonSchema` -> `parameters` va loai bo cac tu khoa Draft 2020-12 khong tuong thich (`$schema`, `additionalProperties`, `exclusiveMinimum`, `exclusiveMaximum`, `propertyNames`, `examples`, `$id`, `$defs`, `const`).
  3. Chuyen `role` cua turn chua `functionResponse` sang `"user"`.
  4. Stream SSE tung dong ve `agy`, loc bo cac dong SSE comment/khong hop le voi `google.golang.org/genai` (`: keepalive`, `event:`, `id:`, `retry:`, `data: [DONE]`, ghi nhan trong `sse_comments_filtered`), giu nguyen `thought: true`, `cachedContentTokenCount` va thong ke chi phi `x_ckey.cost` tai `/stats`.
  5. **Anh xa model Google tran (`gemini-*`):** Tu dong route cac ten model khong co `<provider>/` (nhu `gemini-3.1-flash-lite` cho auto-title, hoac tier `flash_lite`/`flash`/`pro` cua `invoke_subagent`) sang model CKEY uu dai tuong ung; co the ghi de bang `AGY_CKEY_LITE_MODEL`, `AGY_CKEY_FLASH_MODEL`, `AGY_CKEY_PRO_MODEL`.
  6. **Chong ngat quang khi dinh HTTP `429` / `5xx` & Bao ve da phien:** Timeout upstream `300s` (`AGY_CKEY_UPSTREAM_TIMEOUT`), ton trong `Retry-After` (toi da `120s`) + backoff co jitter (`AGY_CKEY_MAX_RETRY_WAIT=45`), dat cooldown cho provider vua dinh `429` (`AGY_CKEY_COOLDOWN_SECONDS=60`), va tu dong **failover** uu tien cac model `/req` da kiem duyet tu gia be den lon qua cac provider doc lap trong `deals_cache.json` (tat bang `AGY_CKEY_FAILOVER=0`, tuy chinh bang `AGY_CKEY_FALLBACK_MODELS`, dieu tiet nhip gui bang `AGY_CKEY_MIN_INTERVAL_MS`). Ghi ro `failover_routes`, `rate_limit_waits`, `active_cooldowns` va `recent_errors` (an toan khong lo key) trong `/stats` va `agy-ckey logs`; chi tat proxy khi phien `agy-ckey` cuoi cung thoat.
  7. **Virtual Orchestrator (`CKEY 00 [ORCHESTRATOR]` -> `gemini-api://ckey-orchestrator`):** Cho phep chon 1 muc Orchestrator trong `/model` du o che do `GEMINI_API_KEY`: tu dong dinh tuyen luot prompt moi cua user, luot chua anh/PDF (`inlineData`/`fileData`), luot vung loi 2 lan lien tiep hoac moi `6` buoc tool call (`AGY_CKEY_ORCHESTRATOR_REPLAN_STEPS`) sang **Planner** (`AGY_CKEY_ORCHESTRATOR_PLANNER`, mac dinh `claude` top dau); con cac buoc tool-loop trung gian (`functionResponse`) sang **Executor** (`AGY_CKEY_ORCHESTRATOR_EXECUTOR`, mac dinh model `/req` re nhat, co san failover khi dinh 429). Proxy tu dong lam sach `thoughtSignature`/`thought: true` khi chuyen giua cac ho model khac nhau va thong ke tai `orchestrator_routes` trong `/stats`.
  8. **Gioi han ngu canh mac dinh:** `AGY_CKEY_MAX_CONTEXT` mac dinh `256000` (co the tang toi `1000000` qua env hoac `agy-ckey sync --max-context 1000000`) de tranh phinh payload va kich hoat auto-compact som hon.
- **Dinh dang `customModelsConfig` chuan cho `agy`:**
  - `"modelProvider": "gemini"`
  - `"modelName": "gemini-api://<ckey_model_id>"` (tuyet doi khong them `https://api.xah.io/models/`)
  - `"toolFormatterType": "TOOL_FORMATTER_TYPE_NONE"`
  - `GOOGLE_GEMINI_BASE_URL="http://127.0.0.1:18789"`, `GEMINI_API_KEY="proxy-managed"`.

## 2. Luu & Quan ly API Key An toan (`chmod 600` & `/ckey-api`)

Dung lenh `/ckey-api <sk-...>` ngay trong `agy` (qua global skill `~/.gemini/config/skills/ckey-api/SKILL.md`) hoac `agy-ckey set-key` ngoai terminal (nhap an, tu dong ghi `~/.config/agy-ckey-proxy/env` voi `chmod 700` thu muc, `chmod 600` tep, 0 dong trang, va dong bo uu dai):

```bash
CKEY_API_KEY="sk-YOUR_CKEY_API_KEY"
CKEY_UPSTREAM_BASE="https://api.xah.io"
AGY_CKEY_PROXY_HOST="127.0.0.1"
AGY_CKEY_PROXY_PORT="18789"
```

- Kiem tra trang thai key: `/ckey-api status` hoac `agy-ckey key-status`.
- Xoa key: `/ckey-api clear` hoac `agy-ckey clear-key`.

## 3. Cac Tep Thuc thi (Nguon chuan tai `~/.config/ngdtin979-rule/scripts/`)

- `~/.local/share/agy-ckey-proxy/ckey_deals_filler.py`: Tu dong quet song song `https://api.xah.io/v1/models`, `https://ckey.vn/ajax/llm-api-public-catalog`, `https://ckey.vn/ajax/llm-api-public-leaderboard`, `https://ckey.vn/ajax/provider-capacity`, loc bo model khong ho tro `gemini`/tool calling hoac chua tu khoa `uncensored`/`-jb`, chen `CKEY 00 [ORCHESTRATOR]` o dau menu `/model`, uu tien nhom model `/req` da kiem duyet xep gia **tu be den lon** (mac dinh chon `CKEY 01` `/req` re nhat, giu nguyen lua chon neu dang dung `CKEY 00 [ORCHESTRATOR]`), sau do la nhom model `/1M` uu dai giam dan (`claude`, `gpt`, `deepseek`), dien vao `~/.config/agy-ckey-proxy/settings.json` va xuat bao cao Markdown.
- `~/.local/share/agy-ckey-proxy/agy_ckey_proxy.py`: Proxy chuan hoa HTTP/1.1 chunked SSE + Virtual Orchestrator + failover da provider chay tren `127.0.0.1:18789`.
- `~/.local/bin/agy-ckey`: Wrapper di dong (`$HOME`) tu dong lam moi `/model` dong bo truoc khi mo khi cache qua han (`AGY_CKEY_SYNC_TTL_SECONDS=300`, `AGY_CKEY_SYNC_TIMEOUT_SECONDS=10`, che do `--fast-sync` ~2.5s; fallback ve `settings.json` cu neu mang loi), mac dinh them `--dangerously-skip-permissions`, ho tro lenh `run`, va tu dong bat/tat proxy noi bo.
- `/data/data/com.termux/files/home/bin/agy-ckey`: (Chi tren Android Termux) Cau noi Termux -> Ubuntu PRoot.
- `/sdcard/ngdtin979-rule/agy_ckey_ctl.sh`: Script dieu khien dung chung cho ca Termux goc lan Ubuntu PRoot (chay qua `sh /sdcard/ngdtin979-rule/agy_ckey_ctl.sh ...`).

## 4. Lenh Su dung & Kiem chung

```bash
agy-ckey set-key
agy-ckey key-status
agy-ckey sync
agy-ckey models
agy-ckey
agy-ckey -p "Kiem tra trang thai repo"
sh /sdcard/ngdtin979-rule/agy_ckey_ctl.sh run
sh /sdcard/ngdtin979-rule/agy_ckey_ctl.sh status
```

## 5. So sanh Che do Proxy vs Zero-Proxy (`TOOL_FORMATTER_TYPE_XML`)

- **Proxy chuan hoa (`TOOL_FORMATTER_TYPE_NONE`, khuyen dung):** Mac dinh `agentMode: "accept-edits"`, `toolPermission: "always-proceed"`, `allowNonWorkspaceAccess: true`, `artifactReviewPolicy: "always-proceed"`, goi tool JSON native nhanh va on dinh, co `/stats` do chi phi VND va tu dong cap nhat uu dai ngam.
- **Zero-Proxy (`TOOL_FORMATTER_TYPE_XML`):** Co the tro thang `GOOGLE_GEMINI_BASE_URL="https://api.xah.io"` va `GEMINI_API_KEY=<CKEY_KEY>` khong can `agy_ckey_proxy.py`, nhung mat tu dong cap nhat uu dai live (danh sach `customModelsConfig` tinh), mat `/stats`, va cham/de timeout hon khi goi nhieu tool lien tiep.

Kiem chung da dat thuc te:
- `agy-ckey sync` dien `CKEY 00 [ORCHESTRATOR]` + 14 model (uu tien `/req` tu be den lon, mac dinh `CKEY 01` `/req` re nhat).
- Auto-sync `--fast-sync` khi mo `agy-ckey` dat ~0.36s (cache tuoi) va ~2.44s (khi qua han 300s), giu nguyen lua chon `CKEY 00 [ORCHESTRATOR]` sau khi refresh.
- Virtual Orchestrator da kiem chung co lap 5 tinh huong: prompt moi -> Planner (da lam sach `thoughtSignature`), `functionResponse` -> Executor + failover 429 sang provider khac, 2 loi tool lien tiep -> Planner, buoc tool thu 6 -> Planner re-plan, va payload anh (`inlineData`) -> Planner.
- `/root/.gemini/antigravity-cli/settings.json` giu nguyen dang nhap Google Account goc.
