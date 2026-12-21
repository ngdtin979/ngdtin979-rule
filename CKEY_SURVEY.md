# Bao cao Khao sat CKEY & Danh sach Uu dai Live

Cap nhat luc: `2026-12-21 03:21:59 UTC` | Tong model tren `/v1/models`: `711` | Model dang giam gia hop le: `6`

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
| 1 | `thanhnhan9023/gemini-3.7-flash-high` | 0% | 39d / req | - | 98.1% / 100.0% | 3797ms / 39717ms | - |
| 2 | `levuphong2909/gemini-3.8-flash-high` | 0% | 260d / 390d per 1M | 253.5d / 1M | 99.1% / 94.1% | 5526ms / 12992ms | - |
| 3 | `thanhnhan9023/gemini-3.8-flash-high` | 0% | 26d / req | 507d / 1M | 99.1% / 98.5% | 4950ms / 180210ms | - |
| 4 | `daongocson12022004/gemini-3-flash` | 0% | 780d / 1950d per 1M | 171.4d / 1M | 99.8% / 99.8% | 3817ms / 7769ms | - |
| 5 | `daongocson12022004/gemini-3.5-flash-lite` | 0% | 780d / 2340d per 1M | 171.4d / 1M | 97.0% / 100.0% | 4716ms / 24852ms | - |
| 6 | `daongocson12022004/gemini-3.1-flash-lite` | 0% | 1040d / 2080d per 1M | 228.5d / 1M | 96.3% / 100.0% | 2070ms / 5434ms | - |
| 7 | `thanhnhan9023/gemini-3.1-pro-preview` | -12% | 22.9d / req | 1373d / 1M | 97.6% / - | 22213ms / 111681ms | 2d 7h |
| 8 | `dungcsnd113/gemini-4-carbon` | 0% | 1820d / 7280d per 1M | - | 95.5% / 90.3% | 57720ms / 205251ms | - |
| 9 | `tdsang1999/gemini-4-hydrogen` | 0% | 1950d / 5850d per 1M | 975d / 1M | 100.0% / 100.0% | 20593ms / 43596ms | - |
| 10 | `tranhieu13102003/gemini-4-helium` | 0% | 1950d / 9750d per 1M | 325d / 1M | 97.6% / 85.4% | 3074ms / 29102ms | - |
| 11 | `tdsang1999/gemini-3.1-pro-preview` | 0% | 2080d / 3640d per 1M | 1040d / 1M | 100.0% / 100.0% | 1842ms / 38179ms | - |
| 12 | `thanhnhan9023/gemini-4-argon` | -10% | 23.4d / req | 14625d / 1M | 98.3% / 93.3% | 29227ms / 284537ms | 2d 7h |
| 13 | `tdsang1999/gemini-4-carbon` | 0% | 3120d / 9360d per 1M | 1560d / 1M | 100.0% / 100.0% | 4358ms / 37691ms | - |
| 14 | `thanhnhan9023/gemini-4-hydrogen` | -15% | 3315d / 5525d per 1M | 2210d / 1M | 98.3% / 100.0% | 10082ms / 238153ms | 6d 12h |
| 15 | `thanhnhan9023/gemini-4-neon` | -30% | 3640d / 7280d per 1M | 2275d / 1M | 100.0% / 100.0% | 12901ms / 34477ms | 1d 15h |
| 16 | `hungdt/cp-gemini-4-argon` | -5% | 11115d / 55575d per 1M | 7225d / 1M | 97.8% / 100.0% | 2660ms / 24876ms | 1d 0h |
| 17 | `hungdt/cp-gemini-4-carbon` | -5% | 18525d / 92625d per 1M | 10436d / 1M | 95.1% / 100.0% | 5771ms / 73211ms | 1d 0h |

## 3. Top Bang xep hang 24h (`ckey.vn/leaderboard`)

### Top Models

| Hang | Model | Requests | Total Tokens | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `deepseek-v4.1-flash-1214` | 53984 | 5295894806 | 100% |
| 2 | `pandaka/deepseek-v4.1-flash-1017` | 18865 | 2062565391 | 99.8% |
| 3 | `levuphong2909/deepseek-v4.1-flash-1017` | 14390 | 1377570716 | 99.9% |
| 4 | `thanhnhan9023/deepseek-v4-pro` | 3130 | 926272109 | 100% |
| 5 | `levuphong2909/deepseek-v4.1-flash-1214` | 4929 | 811820804 | 94.2% |
| 6 | `dungcsnd113/dulaa-vn` | 7406 | 759608731 | 96.4% |
| 7 | `sypham98/qwen4-max` | 4632 | 614137375 | 99.7% |
| 8 | `sypham98/deepseek-v4-pro` | 6346 | 552009413 | 99.7% |
| 9 | `tdsang1999/deepseek-v4.1-flash-1214` | 3525 | 532776254 | 100% |
| 10 | `thanhnhan9023/glm-5.3-flash-Uncensored` | 2172 | 508574447 | 98.1% |

### Top Providers

| Hang | Provider | Active Models | Requests | Success |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `CKEY` | 17 | 81278 | 99.1% |
| 2 | `thanhnhan9023` | 64 | 19004 | 99.2% |
| 3 | `levuphong2909` | 10 | 27439 | 97.4% |
| 4 | `pandaka` | 3 | 19041 | 99.8% |
| 5 | `sypham98` | 34 | 22137 | 99.5% |
| 6 | `dungcsnd113` | 28 | 16902 | 93.7% |
| 7 | `anhyeu00m` | 20 | 6542 | 99.3% |
| 8 | `tdsang1999` | 24 | 3774 | 100% |
| 9 | `huutantv1` | 3 | 8220 | 99.7% |
| 10 | `lucesenpai` | 4 | 1759 | 99% |
