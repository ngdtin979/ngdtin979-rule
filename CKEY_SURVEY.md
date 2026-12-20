# Bao cao Khao sat CKEY & Danh sach Uu dai Live

Cap nhat luc: `2026-12-20 07:13:49 UTC` | Tong model tren `/v1/models`: `697` | Model dang giam gia hop le: `30`

## 1. Kien truc Ket noi `agy` <-> CKEY

- Endpoint goc CKEY: `https://api.xah.io/v1beta/models/<provider>/<model>:streamGenerateContent?alt=sse` (xac thuc `Authorization: Bearer <CKEY_API_KEY>`).
- Ly do can proxy chuan hoa (`127.0.0.1:18789`): `agy 1.6.1` gui tool schema trong `parametersJsonSchema` (JSON Schema Draft 2020-12) va gui ket qua tool `functionResponse` voi `role: "model"`. Proxy noi bo chuyen `parametersJsonSchema` -> `parameters`, loai bo tu khoa khong tuong thich, chuan hoa `role: "user"` cho `functionResponse` va giu nguyen streaming SSE + prompt caching.
- Nguon du lieu live da xac minh:
  - `https://api.xah.io/v1/models` (JSON gia, `sale_percent`, `sale_ends_at`, `cache_read`, `context`)
  - `https://ckey.vn/ajax/llm-api-public-catalog` (card catalog, `supported-paths`, `uptime`, `success`, `identity_score`, `capabilities`)
  - `https://ckey.vn/ajax/llm-api-public-leaderboard?tab=models|providers` (bang xep hang 24h)
  - `https://ckey.vn/ajax/provider-capacity?model=<slug>` (do tre `p50`/`p95`, `peak_rps_1s` 7 ngay)
  - `wss://ckey.vn/ws/live` (live map WebSocket)

## 2. Cac Model Da Tu dong Dien vao `agy-ckey`

| Model | Giam gia | Gia (VND) | Cache doc | Success / Uptime | Latency p50 / p95 | Het han uu dai |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `sypham98/claude-opus-5` | -30% | 605.1d / 1133d per 1M | 211.1d / 1M | 100.0% / 99.8% | 6287ms / 28044ms | 1d 2h |
| `rouyea98/claude-opus-5-5` | -30% | 982.8d / 1638d per 1M | 391.3d / 1M | 99.0% / 100.0% | 10831ms / 60977ms | 1d 3h |
| `sypham98/claude-fable-5-2` | -30% | 1774d / 3094d per 1M | 384.9d / 1M | 99.4% / 99.5% | 10999ms / 109881ms | 1d 2h |
| `dungcsnd113/deepseek-v4.1-flash-1214` | -90% | 2.60d / req | - | 99.7% / 99.9% | 8774ms / 52401ms | 10h 16m |
| `doanlethanh1812/deepseek-v4.1-flash-1017` | -60% | 936.0d / 3744d per 1M | 18.7d / 1M | 100.0% / - | 9864ms / 22614ms | 1d 22h |
| `aovyan73/deepseek-v4.1-flash-1214` | -30% | 91.0d / 91.0d per 1M | 182.0d / 1M | 100.0% / 100.0% | 13575ms / 50412ms | 2d 16h |
| `levuphong2909/gpt-6-luna` | -50% | 130.0d / 325.0d per 1M | 214.2d / 1M | 99.7% / 99.9% | 8625ms / 41643ms | 10d 11h |
| `sypham98/gpt-6.2-astra` | -40% | 936.0d / 2808d per 1M | 405.6d / 1M | 99.8% / 100.0% | 41557ms / 144848ms | 1d 2h |
| `levuphong2909/glm-5.3-flash` | -60% | 0.00d / 0.00d per 1M | - | 99.3% / 100.0% | 12241ms / 99945ms | 6d 8h |
| `rouyea98/gpt-6-astra` | -30% | 655.2d / 1410d per 1M | 263.9d / 1M | 100.0% / - | 2130ms / 2130ms | 1d 3h |
| `sypham98/glm-5.3-flash` | 0% | 117.0d / 351.0d per 1M | 37.7d / 1M | - / - | 25481ms / 55014ms | - |
| `levuphong2909/deepseek-v4.1-flash-1017` | -30% | 11.8d / req | - | 99.8% / 99.9% | 6605ms / 38658ms | 10d 10h |
| `aovyan73/glm-5.3-flash` | -30% | 91.0d / 91.0d per 1M | 182.0d / 1M | 99.4% / 99.4% | 4787ms / 42778ms | 2d 16h |
| `sypham98/gpt-6-sol` | -20% | 728.0d / 2496d per 1M | 208.0d / 1M | 100.0% / 100.0% | 1998ms / 804098ms | 1d 2h |

## 3. Top Bang xep hang 24h (`ckey.vn/leaderboard`)

### Top Models

| Hang | Model | Requests | Total Tokens | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `dungcsnd113/deepseek-v4.1-flash-1214` | 11922 | 1901368468 | 99.9% |
| 2 | `deepseek-v4.1-flash-1214` | 18888 | 1661563982 | 99.9% |
| 3 | `thanhnhan9023/qwen3.8-flash` | 2062 | 1631118816 | 100% |
| 4 | `thanhnhan9023/deepseek-v4-pro` | 4349 | 1426734718 | 100% |
| 5 | `pandaka/deepseek-v4.1-flash-1017` | 15034 | 1273561743 | 99.8% |
| 6 | `levuphong2909/deepseek-v4.1-flash-1017` | 12001 | 1020863627 | 99.9% |
| 7 | `deepseek-v4.1-flash` | 14850 | 920070739 | 100% |
| 8 | `sypham98/deepseek-v4-pro` | 8101 | 593002811 | 99.9% |
| 9 | `dungcsnd113/subq-savant-1.4` | 4597 | 480144670 | 99.9% |
| 10 | `dungcsnd113/qoder-efficient` | 4269 | 405654354 | 94.4% |

### Top Providers

| Hang | Provider | Active Models | Requests | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `thanhnhan9023` | 64 | 18944 | 99.2% |
| 2 | `dungcsnd113` | 28 | 23575 | 97% |
| 3 | `CKEY` | 17 | 41202 | 96.7% |
| 4 | `sypham98` | 34 | 20752 | 99.8% |
| 5 | `pandaka` | 2 | 17285 | 99.7% |
| 6 | `levuphong2909` | 9 | 15988 | 98.4% |
| 7 | `anhyeu00m` | 20 | 10149 | 99.9% |
| 8 | `huutantv1` | 3 | 7228 | 99.9% |
| 9 | `lucesenpai` | 4 | 1809 | 98.4% |
| 10 | `chuitv1907` | 16 | 2298 | 97.7% |
