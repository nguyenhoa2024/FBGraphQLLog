# CLAUDE.md — FBGraphQLLog

## FACEBOOK API KNOWLEDGE BASE — MANDATORY
Repo này chứa **nguồn tài liệu DUY NHẤT** cho nghiên cứu Facebook Request API: [`docs/FB_API/`](docs/FB_API/).

Trước khi làm BẤT KỲ task FB API nào:
1. Đọc [`docs/FB_API/README.md`](docs/FB_API/README.md) → [`API_MASTER_INDEX.md`](docs/FB_API/API_MASTER_INDEX.md) → tra [`api_registry.json`](docs/FB_API/api_registry.json).
2. Đọc doc nhóm liên quan (`interaction/`, `page/`, `objects/`, `reference/`) + lịch sử lỗi (`stability/`, `reference/ERROR_CODES.md`).
3. KHÔNG nghiên cứu lại thứ đã có kết quả. KHÔNG test lại API đã biết `UNSUPPORTED` trừ khi có lý do kỹ thuật mới (vd FB update version — xem `reference/COMPATIBILITY.md`).
4. KHÔNG báo `LIVE_PASS` dựa trên bằng chứng lịch sử. KHÔNG ghi đè lịch sử (append vào `history/`).

Mỗi task API chỉ **xong** khi đã cập nhật `api_registry.json` + chạy `node docs/FB_API/tools/registry_tool.js check`.
- Thêm API mới → thêm OP vào registry. FIX API → cập nhật op + `render`. Phát hiện lỗi → lưu đầy đủ (status FAILED/UNSUPPORTED/PERMISSION_DENIED), không xoá API thất bại.

## BẢO MẬT
- KHÔNG commit token/cookie/password/session (token giữ ON-device, chỉ lộ độ dài/prefix). Chạy `registry_tool.js validate` (có secret scan) trước khi push.
- Email/tên/UID cá nhân người dùng là **riêng tư** — không đưa ra dịch vụ ngoài.

## KHÔNG TỰ Ý
- Sửa production (FarmKit đang chạy) — chỉ audit + ghi backlog (`docs/FB_API/testing/PENDING_TESTS.md`).
- Bật lại tweak nghiên cứu trên production. Restart máy farm.
- Merge main / đổi production server khi chưa được duyệt.
- Test ngoài tài nguyên được cấp quyền; vượt permission/rate-limit/bảo vệ FB.

## Repo liên quan
- `fb_api_interact.lua` ở đây = byte-identical với `FBTokenLogin/lua/fb_api_interact.lua` (sync khi sửa).
- FarmKit source: `FBTokenLogin/farmkit/main.m`. Mapping: `docs/FB_API/reference/SOURCE_MAPPING.md`.
