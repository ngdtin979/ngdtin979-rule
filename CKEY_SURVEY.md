# Bao cao Khao sat CKEY & Danh sach Uu dai Live

Cap nhat luc: `2026-12-20 11:05:54 UTC` | Tong model tren `/v1/models`: `693` | Model dang giam gia hop le: `30`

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
| 1 | `dungcsnd113/deepseek-v4.1-flash-1214` | -90% | 2.6d / req | - | 99.7% / 99.9% | 11977ms / 56437ms | 6h 24m |
| 2 | `levuphong2909/glm-5.3-flash` | -60% | 7.8d / req | - | 99.3% / 100.0% | 11599ms / 73713ms | 6d 4h |
| 3 | `tdsang1999/deepseek-v4-1-flash-1017` | 0% | 10.4d / req | - | 100.0% / 100.0% | 11507ms / 57800ms | - |
| 4 | `tdsang1999/deepseek-v4.1-flash-1214` | 0% | 10.4d / req | - | 100.0% / 100.0% | 11554ms / 37051ms | - |
| 5 | `levuphong2909/deepseek-v4.1-flash-1017` | -30% | 11.8d / req | - | 99.8% / 99.9% | 8331ms / 35502ms | 10d 7h |
| 6 | `pandaka/deepseek-v4.1-flash-1017` | 0% | 13d / req | - | 99.5% / 99.8% | 6376ms / 25089ms | - |
| 7 | `thanhnhan9023/qwen3.8-flash` | 0% | 13d / req | - | 99.2% / 100.0% | 8060ms / 60986ms | - |
| 8 | `dungcsnd113/subq-savant-1.4` | 0% | 13d / req | - | 97.0% / 99.9% | 7066ms / 39287ms | - |
| 9 | `doanlethanh1812/deepseek-v4.1-flash-1017` | -60% | 936d / 3744d per 1M | 18.7d / 1M | 100.0% / - | 9864ms / 22614ms | 1d 18h |
| 10 | `levuphong2909/gpt-6-luna` | -50% | 130d / 325d per 1M | 214.2d / 1M | 99.7% / 99.8% | 8621ms / 41612ms | 10d 8h |
| 11 | `sypham98/gpt-6.2-astra` | -40% | 936d / 2808d per 1M | 405.6d / 1M | 99.8% / 100.0% | 41557ms / 144848ms | 22h 55m |
| 12 | `sypham98/claude-opus-5` | -30% | 605.1d / 1133d per 1M | 211.1d / 1M | 100.0% / 99.8% | 6374ms / 27670ms | 22h 56m |
| 13 | `rouyea98/claude-opus-5-5` | -30% | 982.8d / 1638d per 1M | 391.3d / 1M | 99.0% / 97.6% | 10909ms / 63110ms | 1d 0h |
| 14 | `sypham98/claude-fable-5-2` | -30% | 1774d / 3094d per 1M | 384.9d / 1M | 99.3% / 98.6% | 11280ms / 111618ms | 22h 56m |

## 3. Top Bang xep hang 24h (`ckey.vn/leaderboard`)

### Top Models

| Hang | Model | Requests | Total Tokens | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `deepseek-v4.1-flash-1214` | 27469 | 2584519841 | 99.9% |
| 2 | `dungcsnd113/deepseek-v4.1-flash-1214` | 14044 | 2329044387 | 99.9% |
| 3 | `pandaka/deepseek-v4.1-flash-1017` | 15468 | 1367385997 | 99.8% |
| 4 | `levuphong2909/deepseek-v4.1-flash-1017` | 13127 | 1307899512 | 99.9% |
| 5 | `thanhnhan9023/deepseek-v4-pro` | 3279 | 992791864 | 99.9% |
| 6 | `thanhnhan9023/qwen3.8-flash` | 1378 | 799774144 | 100% |
| 7 | `deepseek-v4.1-flash` | 14648 | 788792420 | 100% |
| 8 | `sypham98/deepseek-v4-pro` | 8277 | 598033397 | 99.9% |
| 9 | `dungcsnd113/qoder-efficient` | 4717 | 475062280 | 94.8% |
| 10 | `thanhnhan9023/glm-5.3-flash-Uncensored` | 1798 | 451520746 | 93.2% |

### Top Providers

| Hang | Provider | Active Models | Requests | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `CKEY` | 17 | 50352 | 96.8% |
| 2 | `dungcsnd113` | 25 | 25340 | 97.5% |
| 3 | `thanhnhan9023` | 64 | 17946 | 99.2% |
| 4 | `sypham98` | 34 | 21783 | 99.7% |
| 5 | `pandaka` | 2 | 17173 | 99.8% |
| 6 | `levuphong2909` | 9 | 17262 | 99% |
| 7 | `anhyeu00m` | 20 | 9153 | 99.8% |
| 8 | `huutantv1` | 3 | 6797 | 99.9% |
| 9 | `lucesenpai` | 4 | 1712 | 98.7% |
| 10 | `chuitv1907` | 16 | 2093 | 97.4% |
