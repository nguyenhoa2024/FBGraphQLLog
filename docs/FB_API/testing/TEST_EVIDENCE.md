# Test evidence

Bằng chứng kiểm thử (đã ẩn thông tin xác thực — chỉ giữ uid công khai + mã lỗi + verify).

## Thiết bị / tài khoản
| Phiên | Device | iOS | FB | Account |
|---|---|---|---|---|
| **2026-12-31 (LIVE)** | 5.21 iPhone8,1 (6s) | 15.8.8 | FBAV 588.1.0.66.71 | uid 61597203621998 + 2 page quản trị |
| 2026-12-03 (HISTORICAL) | 5.248 (SE2) | iOS16 | 588 | uid 61587587302602 / 61587570983423 |

Token: lấy từ FarmKit `127.0.0.1:9090`, chạy ON-device (token KHÔNG rời máy, KHÔNG log). FB crash = 0 suốt phiên 31/12.

## Phương pháp verify (không chỉ HTTP 200)
- **React:** `GET /{obj}?fields=reactions.summary(true).limit(0)` → `viewer_reaction` + typecount. (summary(total_count) KHÔNG đủ.)
- **Comment/post:** trả `id`; **edit:** đọc lại `message` đã đổi; **delete:** GET lại `subcode 33 gone`.
- **Page update:** đọc lại field đã đổi → **restore** giá trị cũ.
- **Follow:** `/me/subscribedto` `total_count` tăng/giảm.
- **Tạo page/cover:** verify KHÔNG áp dụng (không bịa PASS từ `true`).

## Kết quả cốt lõi (LIVE 31/12)
- READ: OP-01..09 PASS.
- Own post: react 6 cổ điển + CARE (viewer đổi đúng, typecount=1), change/unreact, like, comment/reply/edit/delete, post/public/share, upload+publish ảnh, avatar+caption — PASS.
- Page: đọc/cập nhật(+restore)/đăng/comment/xoá/react-user — PASS; roles+unreact-page `#10`; tạo page `#100`.
- UNSUPPORTED verify LIVE: THANKFUL `#200`, react-comment `#100`, tạo page `#100`.
- Test content đều **tự dọn** (xoá sau verify) — không ảnh hưởng dữ liệu sống.

## Giới hạn đo lường (không có tool trên device)
Device tối giản: KHÔNG có ps/top/vmmap/footprint/leaks/lsof. Đo gián tiếp qua `sysctl vm.*` + JetsamEvent +
crash `.ips` + FB-liveness. Thread/socket/CPU **không đo trực tiếp** → chưa coi là audit memory-leak hoàn chỉnh (cần profiling).
