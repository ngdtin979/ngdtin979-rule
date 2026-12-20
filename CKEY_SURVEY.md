# Bao cao Khao sat CKEY & Danh sach Uu dai Live

Cap nhat luc: `2026-12-20 09:19:19 UTC` | Tong model tren `/v1/models`: `693` | Model dang giam gia hop le: `31`

## 1. Kien truc Ket noi `agy` <-> CKEY

- Endpoint goc CKEY: `https://api.xah.io/v1beta/models/<provider>/<model>:streamGenerateContent?alt=sse` (xac thuc `Authorization: Bearer <CKEY_API_KEY>`).
- Ly do can proxy chuan hoa (`127.0.0.1:18789`): `agy 1.6.1` gui tool schema trong `parametersJsonSchema` (JSON Schema Draft 2020-12) va gui ket qua tool `functionResponse` voi `role: "model"`. Proxy noi bo chuyen `parametersJsonSchema` -> `parameters`, loai bo tu khoa khong tuong thich, chuan hoa `role: "user"` cho `functionResponse` va giu nguyen streaming SSE + prompt caching.
- Nguon du lieu live da xac minh:
  - `https://api.xah.io/v1/models` (JSON gia, `sale_percent`, `sale_ends_at`, `cache_read`, `context`)
  - `https://ckey.vn/ajax/llm-api-public-catalog` (card catalog, `supported-paths`, `uptime`, `success`, `identity_score`, `capabilities`)
  - `https://ckey.vn/ajax/llm-api-public-leaderboard?tab=models|providers` (bang xep hang 24h)
  - `https://ckey.vn/ajax/provider-capacity?model=<slug>` (do tre `p50`/`p95`, `peak_rps_1s` 7 ngay)
  - `wss://ckey.vn/ws/live` (live map WebSocket)

## 2. Cac Model Da Tu dong Dien vao `agy-ckey` (Xep theo Uu dai Giam dan)

| Hang | Model | Giam gia | Gia (VND) | Cache doc | Success / Uptime | Latency p50 / p95 | Het han uu dai |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `dungcsnd113/deepseek-v4.1-flash-1214` | -90% | 2.6d / req | - | 99.7% / 99.9% | 11283ms / 56691ms | 8h 10m |
| 2 | `levuphong2909/deepseek-v4.1-flash-1214` | -80% | 3.9d / req | - | 98.8% / 98.1% | 37884ms / 110889ms | 3d 16h |
| 3 | `doanlethanh1812/deepseek-v4.1-flash-1017` | -60% | 936d / 3744d per 1M | 18.7d / 1M | 100.0% / - | 9864ms / 22614ms | 1d 20h |
| 4 | `levuphong2909/glm-5.3-flash` | -60% | 7.8d / req | - | 99.3% / 100.0% | 12241ms / 99945ms | 6d 6h |
| 5 | `levuphong2909/gpt-6-luna` | -50% | 130d / 325d per 1M | 214.2d / 1M | 99.7% / 99.8% | 8621ms / 41612ms | 10d 9h |
| 6 | `sypham98/gpt-6.2-astra` | -40% | 936d / 2808d per 1M | 405.6d / 1M | 99.8% / 100.0% | 41557ms / 144848ms | 1d 0h |
| 7 | `sypham98/claude-opus-5` | -30% | 605.1d / 1133d per 1M | 211.1d / 1M | 100.0% / 99.8% | 6329ms / 27684ms | 1d 0h |
| 8 | `rouyea98/claude-opus-5-5` | -30% | 982.8d / 1638d per 1M | 391.3d / 1M | 99.0% / 99.5% | 10907ms / 62808ms | 1d 1h |
| 9 | `aovyan73/deepseek-v4.1-flash-1214` | -30% | 91d / 91d per 1M | 182d / 1M | 100.0% / 100.0% | 13509ms / 50412ms | 2d 14h |
| 10 | `levuphong2909/deepseek-v4.1-flash-1017` | -30% | 11.8d / req | - | 99.8% / 99.9% | 7421ms / 33707ms | 10d 8h |
| 11 | `sypham98/claude-fable-5-2` | -30% | 1774d / 3094d per 1M | 384.9d / 1M | 99.4% / 99.2% | 11277ms / 109881ms | 1d 0h |
| 12 | `rouyea98/gpt-6-astra` | -30% | 655.2d / 1410d per 1M | 263.9d / 1M | 100.0% / - | 2130ms / 2130ms | 1d 1h |
| 13 | `aovyan73/glm-5.3-flash` | -30% | 91d / 91d per 1M | 182d / 1M | 97.9% / 97.9% | 12481ms / 106201ms | 2d 14h |
| 14 | `sypham98/glm-5.3-flash` | 0% | 117d / 351d per 1M | 37.7d / 1M | - / - | 25481ms / 55014ms | - |

## 3. Top Bang xep hang 24h (`ckey.vn/leaderboard`)

### Top Models

| Hang | Model | Requests | Total Tokens | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `dungcsnd113/deepseek-v4.1-flash-1214` | 12701 | 2198715186 | 99.9% |
| 2 | `deepseek-v4.1-flash-1214` | 23451 | 2133161190 | 99.9% |
| 3 | `levuphong2909/deepseek-v4.1-flash-1214` | 13784 | 1319206995 | 96.9% |
| 4 | `pandaka/deepseek-v4.1-flash-1017` | 14907 | 1306200972 | 99.8% |
| 5 | `thanhnhan9023/deepseek-v4-pro` | 3862 | 1228657472 | 99.9% |
| 6 | `levuphong2909/deepseek-v4.1-flash-1017` | 12633 | 1169797866 | 99.9% |
| 7 | `thanhnhan9023/qwen3.8-flash` | 1443 | 1118170457 | 100% |
| 8 | `deepseek-v4.1-flash` | 14677 | 831729992 | 100% |
| 9 | `sypham98/deepseek-v4-pro` | 7956 | 546048291 | 99.9% |
| 10 | `dungcsnd113/subq-savant-1.4` | 4305 | 450047125 | 99.9% |

### Top Providers

| Hang | Provider | Active Models | Requests | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `thanhnhan9023` | 64 | 18414 | 99.2% |
| 2 | `dungcsnd113` | 29 | 24858 | 96.4% |
| 3 | `CKEY` | 17 | 45982 | 96.7% |
| 4 | `levuphong2909` | 10 | 30721 | 98% |
| 5 | `sypham98` | 34 | 20928 | 99.8% |
| 6 | `pandaka` | 2 | 16812 | 99.8% |
| 7 | `anhyeu00m` | 20 | 9586 | 99.9% |
| 8 | `huutantv1` | 3 | 7027 | 99.9% |
| 9 | `lucesenpai` | 4 | 1926 | 98.5% |
| 10 | `chuitv1907` | 16 | 2256 | 97.6% |
