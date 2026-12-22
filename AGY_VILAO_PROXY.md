---
trigger: model_decision
description: "Huong dan thiet lap proxy cho Antigravity CLI (agy-vilao) ket noi Vilao AI (https://api.vilao.ai, OpenAI /v1/chat/completions) hoac endpoint tuong thich, dong bo toan bo /v1/models da dang ky tren key."
---
# Antigravity CLI (`agy-vilao`) + Proxy Noi bo (Vilao AI / OpenAI & Gemini)

Tai lieu nay huong dan thiet lap **Antigravity CLI (`agy`)** ket noi toi **Vilao AI** (`https://api.vilao.ai`, tai lieu chinh thuc tai `https://vilao.ai/vi/docs/quickstart`) thong qua proxy chuan hoa & dich giao thuc noi bo (`127.0.0.1:18789`), giu nguyen cau hinh tai khoan Google goc tai `~/.gemini/antigravity-cli/settings.json`.

## 1. Nguyen ly Hoat dong & Ly do Can Proxy Noi bo

- **Upstream mac dinh:** `https://api.vilao.ai` (tai lieu Vilao ghi Base URL la `https://api.vilao.ai/v1`; ca wrapper va proxy tu dong cat `/v1` thua de goi dung `/v1/models`, `/v1/chat/completions`, hoac `/v1beta/models/...`).
- **Van de khi tro `agy` thang:**
  1. Theo tai lieu Vilao (`https://vilao.ai/vi/docs/api-reference`), Vilao chi nhan `Authorization: Bearer sk-...` (hoac `x-api-key` cho Anthropic), **khong ho tro `x-goog-api-key` hay `?key=`** ma `agy` gui mac dinh o che do `GEMINI_API_KEY`.
  2. `agy` gui request dinh dang Gemini (`/v1beta/models/<model>:streamGenerateContent?alt=sse` va `:countTokens`) voi `parametersJsonSchema` (JSON Schema Draft 2020-12), trong khi Marketplace cua Vilao van hanh chuan OpenAI `/v1/chat/completions` cho da dang ho model (`gpt-*`, `claude-*`, `deepseek-*`, `gemini-*`, `qwen-*`, `o3`, `grok-*`).
  3. Vilao su dung ma model dang `prefix/model-id` (vd: `opc/deepseek-v4.1-flash`) tren `/v1/models` cho cac key chon model hoac Unlimited models; `agy` khong tu nhan ma co `/` hoac ten model tuy chinh neu khong nap vao `customModelsConfig` hoac truyen `gemini-api://...`.
- **Giai phap (`agy_vilao_proxy.py` + `vilao_models_filler.py` + `agy-vilao`):**
  1. **Dong bo toan bo `/v1/models` tren key, khong loc:** `vilao_models_filler.py` lay **tat ca** model ma `<VILAO_UPSTREAM_BASE>/v1/models` tra ve (bao gom `id` dang `prefix/model-id`, `provider_prefix`, `model_type`, `pricing_mode`, `model_options`), giu nguyen ten goc (`label = id`, `modelName = gemini-api://<id>`). So luong model phu thuoc truc tiep vao cac model da subscribe trong API key (hoac combo dinh tuyen) tren Vilao Console; neu key chua subscribe model nao thi `/v1/models` tra ve `0`.
  2. **Tu dong chen `gemini-api://` cho `--model`:** Wrapper `agy-vilao` tu dong truyen `--model` mac dinh khi khoi dong va tu dong them `gemini-api://` neu nguoi dung truyen `--model <ten-model>` bat ky.
  3. **Dich giao thuc Gemini <-> OpenAI (`/v1/chat/completions`):** Proxy noi bo `127.0.0.1:18789` chuyen `x-goog-api-key` -> `Authorization: Bearer <VILAO_API_KEY>`, xu ly `:countTokens` cuc bo, giai ma `%2F` cho model co dau `/`, chuyen `systemInstruction`, `contents`, `functionCall`/`functionResponse`, `tools` (`parametersJsonSchema` -> `parameters` chuan OpenAI), tu dong bo tham so khong tuong thich (`stream_options`, `response_format`, `max_tokens`, `temperature`, `top_p`) khi upstream bao HTTP 400, va stream SSE OpenAI (`delta.content`, `delta.tool_calls`, `reasoning_content`, `usage`) ve dung dinh dang Gemini SSE cho `agy`.
  4. **Chong ngat quang & phuc hoi ket noi:** Loc dong non-data tren luong SSE, connection pooling toi upstream, tu dong bo tham so khong tuong thich khi gap HTTP 400, retry co backoff & deadline cho `429`/`502`/`503`/`504`, cooldown `429` theo model, kiem tra ket thuc stream nghiem ngat, va thong ke chi tiet tai `/stats` va `agy-vilao stats`.

## 2. Luu & Quan ly API Key An toan (`chmod 600` & `/vilao-api`)

Dung lenh `/vilao-api <sk-...>` trong `agy` hoac `agy-vilao set-key` ngoai terminal (nhap an, tu dong ghi `~/.config/agy-vilao-proxy/env` voi `chmod 700` thu muc, `chmod 600` tep):

```bash
VILAO_API_KEY="sk-YOUR_VILAO_API_KEY"
VILAO_UPSTREAM_BASE="https://api.vilao.ai"
AGY_VILAO_PROXY_HOST="127.0.0.1"
AGY_VILAO_PROXY_PORT="18789"
```

- Doi endpoint tuy chon (neu dung reseller hoac endpoint rieng cua provider tren Vilao): `agy-vilao set-key --upstream https://api.vilao.ai` (hoac dat `VILAO_UPSTREAM_BASE`).
- Kiem tra trang thai key: `/vilao-api status` hoac `agy-vilao key-status`.
- Xoa key: `/vilao-api clear` hoac `agy-vilao clear-key`.
- Luu y loi tu Vilao: `401` (key sai/thieu), `402` (so du vi bang 0), `403` (model chua duoc subscribe vao key tren Vilao Console -> LLM -> API Keys -> Subscriptions).
- Model ngoai `/v1/models` va bo loc tuy chon:
  - Mot so model (vd `opc/custom-model`) goi duoc qua API nhung chua duoc subscribe nen khong xuat hien trong `/v1/models`, va `sync` se khong tu them. Khai bao chung bang `AGY_VILAO_EXTRA_MODELS` (JSON, giu trong `env`) de `sync` gop vao `settings.json` ma khong bi ghi de:

```bash
AGY_VILAO_EXTRA_MODELS='[{"id":"opc/custom-model","provider_prefix":"opc","model_id":"custom-model","model_type":"text","pricing_mode":"request","context":256000,"max_output":65536,"model_options":{"supports_vision":true,"supports_tools":true}}]'
```

  Moi phan tu la mot object voi `id` dang `prefix/model-id` (bat buoc); `context`, `max_output`, `model_options`, `provider_prefix`, `model_id`, `model_type`, `pricing_mode`, `pricing` la tuy chon. `context` phai la gia tri do duoc bang request that (xem muc 4.2), khong suy doan. Model bi trung `id` voi `/v1/models` thi ban upstream duoc uu tien.
  - Neu can loai bo mot model khoi danh sach dong bo du `/v1/models` van tra ve (mac dinh khong loc), khai bao `AGY_VILAO_EXCLUDE_MODELS` trong `env`, vi du `AGY_VILAO_EXCLUDE_MODELS="vendor/unwanted-model"`.

## 3. Cac Tep Thuc thi (Nguon chuan tai `~/.config/ngdtin979-rule/scripts/`)

- `~/.local/share/agy-vilao-proxy/vilao_models_filler.py`: Dong bo toan bo danh sach ma `<VILAO_UPSTREAM_BASE>/v1/models` tra ve vao `~/.config/agy-vilao-proxy/settings.json` (khong loc, giu nguyen ten model goc).
- `~/.local/share/agy-vilao-proxy/agy_vilao_proxy.py`: Proxy HTTP/1.1 chunked SSE chay tren `127.0.0.1:18789`, ho tro ca OpenAI `/v1/chat/completions` lan Gemini `/v1beta/models/...` voi `Authorization: Bearer`.
- `~/.local/bin/agy-vilao` (hoac `agy-vilao.cmd` + `agy-vilao.ps1` tren Windows): Wrapper di dong tu dong sync `/v1/models`, tu dong resolve `--model` sang `gemini-api://`, mac dinh them `--dangerously-skip-permissions`, va tu dong bat/tat proxy noi bo.

## 4. Lenh Su dung & Kiem chung

```bash
agy-vilao set-key
agy-vilao key-status
agy-vilao sync
agy-vilao models
agy-vilao
agy-vilao -p "Kiem tra trang thai repo"
agy-vilao --model opc/deepseek-v4.1-flash -p "Reply OK"
```

### 4.1 Phan biet `key-status` va `models` khi kiem chung

Hai lenh nay tra loi hai cau hoi khac nhau. Dung sai lenh se dan den ket luan sai ve trang thai dong bo:

- **`agy-vilao key-status` la cong kiem chung that.** Dong `MODELS_COUNT: <n>` la so model da dong bo tu `/v1/models` va ghi vao `settings.json`. `MODELS_COUNT: 0` la bang chung duy nhat cho thay buoc sync that bai hoac key chua subscribe model nao tren Vilao Console. Day la lenh phai dung khi can khang dinh "sync thanh cong hay khong".
- **`agy-vilao models` KHONG dung de kiem chung sync.** Lenh nay chay `agy --no-server --settings <file> models`, va `agy` luon tron **danh muc model tich hop cua chinh no** (`gemini-4-neon-*`, `gemini-4-carbon-*`, `gemini-4-hydrogen-*`, `gemini-4-argon-*`, `gemini-3.x-flash-*`, `gemini-3.1-pro-*`) vao ket qua truoc khi in ra. Danh muc tich hop nay khong phu thuoc proxy, khong phu thuoc API key va khong phu thuoc upstream, nen **danh sach khong bao gio rong** du proxy da chet va key da sai. Chi cac dong trung ten voi model upstream moi la model that su goi duoc qua proxy.

Ket luan thuc hanh: muon biet upstream that su co gi thi doc `MODELS_COUNT` trong `key-status`, hoac goi thang `/v1beta/models` tren proxy dang chay. Muon biet `agy` se chap nhan ten model nao thi dung `models`, nhung phai nho phan lon ket qua la model tich hop khong dat toi upstream.

### 4.2 Do gioi han context cua mot model (bang chung thuc te)

Khi can khai bao `context` cho `AGY_VILAO_EXTRA_MODELS`, do bang request that thay vi suy doan tu bang gia hay ten model. Gui mot prompt co do dai xap xi nguong can kiem tra voi `max_tokens` nho; `HTTP 200` la con trong cua so context, `HTTP 413` voi `CONTEXT_LENGTH_EXCEEDED` la da vuot:

```bash
KEY=$(grep VILAO_API_KEY ~/.config/agy-vilao-proxy/env | cut -d= -f2 | tr -d '"')
MODEL_ID="opc/custom-model"
N=262144
BODY=$(python3 -c "import json;print(json.dumps({'model':'$MODEL_ID','messages':[{'role':'user','content':'x'*$N}],'max_tokens':1}))")
printf '%s' "$BODY" | curl -sS -o /tmp/ctx_probe.json -w 'HTTP:%{http_code}\n' --max-time 300 -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' -d @- https://api.vilao.ai/v1/chat/completions
```

Neu tra ve `HTTP 200`, nguong `N` van nam trong cua so context cua model; neu tra ve `HTTP 413` kem `CONTEXT_LENGTH_EXCEEDED`, giam `N` de tim gioi han thuc te va dien vao `context` trong `AGY_VILAO_EXTRA_MODELS`.
