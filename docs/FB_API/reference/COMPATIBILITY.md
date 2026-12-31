# Compatibility — khi Facebook cập nhật version

Checklist đánh giá lại khi FB ra app version mới (hiện baseline FBAV 588).

| Hạng mục | Rủi ro khi FB update | Cách kiểm tra lại |
|---|---|---|
| Token first-party `EAAAAA` | FB đổi scope/định dạng token keychain | Chạy OP-01 `GET /me`; nếu `#190` liên tục → FarmKit đọc keychain lỗi, soi lại `farmkit/main.m`. |
| REST edges (comment/react/feed) | FB khoá thêm edge REST → đẩy hết sang Bloks | Re-run bucket `LIVE_PASS` (OP-10..35) bằng `testing/`; op nào chuyển `#100/#200` → cập nhật registry. |
| `me/accounts` bare | FB ép version | Nếu bare lỗi `#12` → thêm `/v19.0` (OP-06); cập nhật `SOURCE_MAPPING` + FarmKit backlog. |
| Comment moderation `/v7.0` | FB gỡ v7.0 | OP-08: thử `/v7.0`; nếu deprecated → không còn đọc `is_hidden` qua REST (chỉ GraphQL). |
| CARE / reaction mở rộng | FB mở/khoá thêm type | OP-16/47-50: thử set + verify `viewer_reaction`. |
| UA app-like | FB siết device check | Khớp `FBAV`/`FBDV` với app thật đang cài; cập nhật `API_VERSION.md`. |
| Tweak nghiên cứu | FB đổi lớp GraphQL | Chỉ bật trên máy test (không production) — xem `stability/`. |

**Nguyên tắc:** mọi thay đổi do FB update ⇒ append `history/<ngày>.md`, cập nhật `api_registry.json`,
chạy `tools/registry_tool.js check`. KHÔNG ghi đè kết quả cũ.
