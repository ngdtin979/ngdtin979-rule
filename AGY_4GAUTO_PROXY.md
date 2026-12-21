---
trigger: model_decision
description: "Huong dan thiet lap proxy cho Antigravity CLI (agy-4gauto) ket noi 4gauto.fun (OpenAI /v1/chat/completions) hoac cac nha cung cap tuong thich, dong bo toan bo /v1/models ma upstream tra ve, khong loc va khong xep hang."
---
# Antigravity CLI (`agy-4gauto`) + Proxy Noi bo (`4gauto.fun` / OpenAI & Gemini)

Tai lieu nay huong dan thiet lap **Antigravity CLI (`agy`)** ket noi toi **`https://4gauto.fun`** (hoac nha cung cap tuong thich OpenAI/Gemini khac) thong qua proxy chuan hoa & dich giao thuc noi bo (`127.0.0.1:18789`), giu nguyen cau hinh tai khoan Google goc tai `~/.gemini/antigravity-cli/settings.json`.

## 1. Nguyen ly Hoat dong & Ly do Can Proxy Noi bo

- **Upstream mac dinh:** `https://4gauto.fun` (giao thuc OpenAI `/v1/chat/completions`, tham khao top-up/quan ly qua `https://combackg.fun/api-docs`).
- **Van de khi tro `agy` thang:** `agy 1.6.1` o che do `GEMINI_API_KEY` chi gui request dinh dang Gemini (`/v1beta/models/<model>:streamGenerateContent?alt=sse`) voi `parametersJsonSchema` (JSON Schema Draft 2020-12). Ngoai ra `agy` khong tu dong nhan ten model tran (`claude-opus-5-5`, `thanhnhan9023/gemini-4-argon`) neu khong khai bao truoc trong `customModelsConfig` hoac truyen qua `--model gemini-api://...`.
- **Giai phap (`agy_4gauto_proxy.py` + `fourgauto_models_filler.py` + `agy-4gauto`):**
  1. **Dong bo toan bo `/v1/models`, khong loc:** `fourgauto_models_filler.py` lay **tat ca** model ma `<CKEY_UPSTREAM_BASE>/v1/models` tra ve, giu nguyen ten goc (`label = id`, `modelName = gemini-api://<id>`), bo hoan toan `ckey-orchestrator` va moi bo loc/xep hang deal. Nho do trong TUI chi can go `/model <ten-model>` la set thang sang custom.

     **Hieu dung con so nay:** "khong loc" nghia la khong loai bo model nao, khong phai la upstream co nhieu model. So luong that do upstream quyet dinh. Tren `https://4gauto.fun` tai thoi diem kiem chung (2026-12-21), `/v1/models` chi tra ve **2 model** (`claude-fable-5-2`, `claude-opus-5-5`), nen `MODELS_COUNT` dung la `2`. Dung lay so luong lon hon lam ky vong.
  2. **Tu dong chen `gemini-api://` cho `--model`:** Wrapper `agy-4gauto` tu dong truyen `--model` mac dinh khi khoi dong (tranh loi `MODEL_GOOGLE_GEMINI_INTERNAL_BYOM` cua `agy`) va tu dong them `gemini-api://` neu nguoi dung truyen `--model <ten-model>` bat ky.
  3. **Dich giao thuc Gemini <-> OpenAI (`/v1/chat/completions`):** Proxy noi bo `127.0.0.1:18789` tu dong phat hien giao thuc (`AGY_CKEY_PROTOCOL=auto|openai|gemini`), chuyen `systemInstruction`, `contents`, `functionCall`/`functionResponse`, `tools` (`parametersJsonSchema` -> `parameters` chuan OpenAI) va stream SSE OpenAI (`delta.content`, `delta.tool_calls`, `reasoning_content`, `usage`) ve dung dinh dang Gemini SSE cho `agy`.
  4. **Chong ngat quang & loc SSE:** Loc `: keepalive` va cac dong non-data tren luong SSE, ho tro cooldown `429` va failover cung ho model trong `selected_models`, thong ke chi tiet tai `/stats` va `agy-4gauto stats`.

## 2. Luu & Quan ly API Key An toan (`chmod 600` & `/4gauto-api`)

Dung lenh `/4gauto-api <sk-...>` trong `agy` hoac `agy-4gauto set-key` ngoai terminal (nhap an, tu dong ghi `~/.config/agy-4gauto-proxy/env` voi `chmod 700` thu muc, `chmod 600` tep):

```bash
CKEY_API_KEY="sk-YOUR_CKEY_API_KEY"
CKEY_UPSTREAM_BASE="https://4gauto.fun"
AGY_CKEY_PROXY_HOST="127.0.0.1"
AGY_CKEY_PROXY_PORT="18789"
```

- Doi upstream tuy chon: `agy-4gauto set-key --upstream https://4gauto.fun` (hoac dat `CKEY_UPSTREAM_BASE`).
- Kiem tra trang thai key: `/4gauto-api status` hoac `agy-4gauto key-status`.
- Xoa key: `/4gauto-api clear` hoac `agy-4gauto clear-key`.

## 3. Cac Tep Thuc thi (Nguon chuan tai `~/.config/ngdtin979-rule/scripts/`)

- `~/.local/share/agy-4gauto-proxy/fourgauto_models_filler.py`: Dong bo toan bo danh sach ma `<CKEY_UPSTREAM_BASE>/v1/models` tra ve vao `~/.config/agy-4gauto-proxy/settings.json` (khong loc, khong orchestrator, giu nguyen ten model goc; so luong do upstream quyet dinh).
- `~/.local/share/agy-4gauto-proxy/agy_4gauto_proxy.py`: Proxy HTTP/1.1 chunked SSE chay tren `127.0.0.1:18789`, ho tro ca OpenAI `/v1/chat/completions` lan Gemini `/v1beta/models/...`.
- `~/.local/bin/agy-4gauto`: Wrapper di dong tu dong sync `/v1/models`, tu dong resolve `--model` sang `gemini-api://`, mac dinh them `--dangerously-skip-permissions`, va tu dong bat/tat proxy noi bo.
- `/sdcard/ngdtin979-rule/agy_4gauto_ctl.sh`: Script dieu khien dung chung cho ca Termux goc lan Ubuntu PRoot.

## 4. Lenh Su dung & Kiem chung

```bash
agy-4gauto set-key
agy-4gauto key-status
agy-4gauto sync
agy-4gauto models
agy-4gauto
agy-4gauto -p "Kiem tra trang thai repo"
agy-4gauto --model claude-opus-5-5 -p "Reply OK"
```

### 4.1 Phan biet `key-status` va `models` khi kiem chung

Hai lenh nay tra loi hai cau hoi khac nhau. Dung sai lenh se dan den ket luan sai ve trang thai dong bo:

- **`agy-4gauto key-status` la cong kiem chung that.** Dong `MODELS_COUNT: <n>` la so model da dong bo tu `/v1/models` va ghi vao `settings.json`. `MODELS_COUNT: 0` la bang chung duy nhat cho thay buoc sync that bai. Day la lenh phai dung khi can khang dinh "sync thanh cong hay khong".
- **`agy-4gauto models` KHONG dung de kiem chung sync.** Lenh nay chay `agy --no-server --settings <file> models`, va `agy` luon tron **danh muc model tich hop cua chinh no** (`gemini-4-neon-*`, `gemini-4-carbon-*`, `gemini-4-hydrogen-*`, `gemini-4-argon-*`, `gemini-3.x-flash-*`, `gemini-3.1-pro-*`) vao ket qua truoc khi in ra. Danh muc tich hop nay khong phu thuoc proxy, khong phu thuoc API key va khong phu thuoc upstream, nen **danh sach khong bao gio rong** du proxy da chet va key da sai. Chi cac dong trung ten voi model upstream moi la model that su goi duoc qua proxy.

Ket luan thuc hanh: muon biet upstream that su co gi thi doc `MODELS_COUNT` trong `key-status`, hoac goi thang `/v1beta/models` tren proxy dang chay. Muon biet `agy` se chap nhan ten model nao thi dung `models`, nhung phai nho phan lon ket qua la model tich hop khong dat toi upstream.
