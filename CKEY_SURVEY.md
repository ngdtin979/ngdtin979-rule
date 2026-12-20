# Bao cao Khao sat CKEY & Danh sach Uu dai Live

Cap nhat luc: `2026-12-20 17:13:22 UTC` | Tong model tren `/v1/models`: `711` | Model dang giam gia hop le: `35`

## 1. Kien truc Ket noi `agy` <-> CKEY

- Endpoint goc CKEY: `https://api.xah.io/v1beta/models/<provider>/<model>:streamGenerateContent?alt=sse` (xac thuc `Authorization: Bearer <CKEY_API_KEY>`).
- Ly do can proxy chuan hoa (`127.0.0.1:18789`): `agy 1.6.1` gui tool schema trong `parametersJsonSchema` (JSON Schema Draft 2020-12) va gui ket qua tool `functionResponse` voi `role: "model"`. Proxy noi bo chuyen `parametersJsonSchema` -> `parameters`, loai bo tu khoa khong tuong thich, chuan hoa `role: "user"` cho `functionResponse` va giu nguyen streaming SSE + prompt caching.
- Nguon du lieu live da xac minh:
  - `https://api.xah.io/v1/models` (JSON gia, `sale_percent`, `sale_ends_at`, `cache_read`, `context`)
  - `https://ckey.vn/ajax/llm-api-public-catalog` (card catalog, `supported-paths`, `uptime`, `success`, `identity_score`, `capabilities`)
  - `https://ckey.vn/ajax/llm-api-public-leaderboard?tab=models|providers` (bang xep hang 24h)
  - `https://ckey.vn/ajax/provider-capacity?model=<slug>` (do tre `p50`/`p95`, `peak_rps_1s` 7 ngay)
  - `wss://ckey.vn/ws/live` (live map WebSocket)

## 2. Cac Model Da Tu dong Dien vao `agy-ckey` (Uu tien `/req` tu be den lon, sau do uu dai `/1M`)

| Hang | Model | Giam gia | Gia (VND) | Cache doc | Success / Uptime | Latency p50 / p95 | Het han uu dai |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `dungcsnd113/hy4-flash` | -90% | 1.3d / req | - | 96.8% / 100.0% | 12103ms / 40334ms | 6d 23h |
| 2 | `levuphong2909/deepseek-v4.1-flash-1214` | -80% | 3.9d / req | - | 98.6% / 98.1% | 37212ms / 120634ms | 3d 9h |
| 3 | `dungcsnd113/deepseek-v4.1-flash-1214` | -80% | 5.2d / req | - | 99.7% / 99.9% | 21236ms / 93492ms | 23h 46m |
| 4 | `levuphong2909/glm-5.3-flash` | -60% | 7.8d / req | - | 99.3% / 100.0% | 11617ms / 74922ms | 5d 22h |
| 5 | `tdsang1999/deepseek-v4.1-flash-1214` | 0% | 10.4d / req | - | 100.0% / 100.0% | 10760ms / 29265ms | - |
| 6 | `tdsang1999/deepseek-v4-1-flash-1017` | 0% | 10.4d / req | - | 100.0% / 100.0% | 11507ms / 57800ms | - |
| 7 | `pandaka/deepseek-v4.1-flash-1017` | 0% | 13d / req | - | 99.5% / 99.8% | 6493ms / 20861ms | - |
| 8 | `pandaka/deepseek-v4.1-flash-1214` | 0% | 13d / req | - | 100.0% / 100.0% | 6224ms / 6224ms | - |
| 9 | `dungcsnd113/deepseek-v4.1-flash-1214-token` | -80% | 52d / 0d per 1M | - | 99.0% / 99.0% | 16243ms / 59432ms | 23h 46m |
| 10 | `doanlethanh1812/deepseek-v4.1-flash-1017` | -60% | 936d / 3744d per 1M | 18.7d / 1M | 100.0% / - | 9864ms / 22614ms | 1d 12h |
| 11 | `levuphong2909/gpt-6-luna` | -50% | 130d / 325d per 1M | 214.2d / 1M | 99.7% / 99.9% | 8666ms / 41612ms | 10d 1h |
| 12 | `sypham98/claude-opus-5` | -30% | 605.1d / 1133d per 1M | 211.1d / 1M | 100.0% / 99.9% | 6436ms / 26490ms | 16h 48m |
| 13 | `rouyea98/claude-opus-5-5` | -30% | 982.8d / 1638d per 1M | 391.3d / 1M | 99.0% / 97.1% | 10831ms / 68938ms | 17h 54m |
| 14 | `sypham98/claude-fable-5-2` | -30% | 1774d / 3094d per 1M | 384.9d / 1M | 99.4% / 99.5% | 10844ms / 106744ms | 16h 48m |

## 3. Top Bang xep hang 24h (`ckey.vn/leaderboard`)

### Top Models

| Hang | Model | Requests | Total Tokens | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `deepseek-v4.1-flash-1214` | 40409 | 3780873841 | 100% |
| 2 | `pandaka/deepseek-v4.1-flash-1017` | 19245 | 1976523328 | 99.8% |
| 3 | `levuphong2909/deepseek-v4.1-flash-1017` | 14345 | 1543129066 | 99.9% |
| 4 | `levuphong2909/deepseek-v4.1-flash-1214` | 9431 | 995640673 | 98.2% |
| 5 | `thanhnhan9023/deepseek-v4-pro` | 3064 | 990895644 | 100% |
| 6 | `dungcsnd113/dulaa-vn` | 8006 | 833380335 | 96.5% |
| 7 | `sypham98/deepseek-v4-pro` | 9641 | 697230832 | 99.8% |
| 8 | `deepseek-v4.1-flash` | 17421 | 686108730 | 100% |
| 9 | `thanhnhan9023/qwen3.8-flash` | 1650 | 583466160 | 100% |
| 10 | `sypham98/qwen4-max` | 3802 | 515798773 | 99.7% |

### Top Providers

| Hang | Provider | Active Models | Requests | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `CKEY` | 17 | 69100 | 98.1% |
| 2 | `thanhnhan9023` | 64 | 19341 | 99.2% |
| 3 | `levuphong2909` | 10 | 29908 | 98.7% |
| 4 | `sypham98` | 34 | 25937 | 99.7% |
| 5 | `pandaka` | 3 | 19799 | 99.8% |
| 6 | `dungcsnd113` | 28 | 16518 | 93.4% |
| 7 | `anhyeu00m` | 20 | 8414 | 99.5% |
| 8 | `tdsang1999` | 24 | 3221 | 99.9% |
| 9 | `huutantv1` | 3 | 6792 | 99.7% |
| 10 | `lucesenpai` | 4 | 1745 | 98.6% |
