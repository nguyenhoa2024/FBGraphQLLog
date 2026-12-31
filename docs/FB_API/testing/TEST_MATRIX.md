# Test matrix & cách chạy

## Ma trận
- Theo **trạng thái**: xem 7 bucket generated (`../API_SUPPORTED.md` … `../API_NOT_TESTED.md`).
- Theo **object**: `../API_CAPABILITIES_MATRIX.md` (generated) + `../objects/OBJECTS.md`.
- Toàn bộ: `../api_registry.json` (`operations[]`).

## Cách chạy test LIVE (on-device)
1. SSH máy test (vd 5.21 root/alpine). FarmKit app foreground (serve token 9090). FB đã login acc test.
2. Đẩy harness lua vào `/var/mobile/Media/1ferver/lua/scripts/` qua XXTouch HTTP 46952 `/write_file`.
3. `/spawn` chạy harness: `require('fb_api_interact')` → gọi wrapper → **verify đọc lại** (summary(true)/readback/gone).
4. Thao tác trên **content của chính acc** (post privacy=SELF → thao tác → xoá). Token ở trên máy, KHÔNG log.
5. Ghi kết quả → cập nhật `api_registry.json` (status + last_tested + verification) → `tools/registry_tool.js check`.

## Quy tắc trạng thái khi cập nhật
- `LIVE_PASS` CHỈ khi verify thực tế **trong phiên gần nhất** (ghi đúng `last_tested` + `account`).
- Bằng chứng cũ → `HISTORICAL_PASS` (đừng nâng LIVE nếu chưa re-run).
- HTTP 200 nhưng không đổi state → `FAILED` (accept-but-ignore). Lỗi tường minh/no-edge → `UNSUPPORTED`. `#10/#100` thiếu quyền → `PERMISSION_DENIED`.
- Thiếu tài nguyên hợp lệ → `BLOCKED` (KHÔNG bịa PASS).
