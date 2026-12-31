# Pending tests / backlog

Chỉ test trên **tài nguyên được cấp quyền** (acc/page/group của mình). Không vượt permission/rate-limit/bảo vệ FB.

| # | Hạng mục | OP | Chặn vì | Cần gì để test |
|---|---|---|---|---|
| 1 | Tương tác Video/Reel SỞ HỮU (react/comment/share) | OP-64 | thiếu video/reel own | acc có video/reel đăng bởi chính mình |
| 2 | Tương tác GROUP khi acc LÀ thành viên | OP-65 | acc chưa join group kiểm soát | group của mình + acc là thành viên |
| 3 | Re-verify tương tác bài NGƯỜI KHÁC | OP-67 | tự áp đặt không nhắm người lạ | acc thứ 2 của mình làm target |
| 4 | Re-run `/me/subscribedto` trên acc 31/12 | OP-07 | chỉ có bằng chứng 03/12 | chạy lại trên uid 61597203621998 → nâng lên LIVE_PASS |
| 5 | Re-run comment moderation `/v7.0` trên acc 31/12 | OP-08 | chỉ có bằng chứng 03/12 | chạy lại → nâng lên LIVE_PASS |
| 6 | Page: đổi avatar | OP-66 | tránh đổi asset hiển thị | page nháp |
| 7 | Reaction COMMENT qua GraphQL doc_id | OP-68 | doc_id không bắt được (Tigon/QUIC) | capture frida máy JB |
| 8 | Thêm admin page classic (chia sẻ quyền) | OP-63 | NPE chặn; cần classic page | classic page + acc nhận lời mời |

## Backlog SOURCE (không phải test — sửa code, optional, KHÔNG tự sửa production)
- ✅ **FarmKit 1.0.1:** đã BỎ chip "Care" khỏi Farm Job (farm = link khách = CARE `#200` → vô dụng). Giữ guard `#200` defensive.
- FarmKit toggle "Reaction/Like vào BÌNH LUẬN": react-comment = `#100` (fail). Chờ quyết bỏ hay giữ (like-vào-comment chưa verify).
- `edit_comment` / CARE-on-own: **KHÔNG phải nhu cầu farm** (farm không nhắm bài mình). Chỉ cần nếu làm tool thủ công / warm acc của mình.

## Memory / audit stability chưa hoàn chỉnh
- Chưa profiling memory/thread/socket/CPU (device thiếu tool). Chỉ có `sysctl vm.*` + jetsam + `.ips` + liveness.
- 90-launch battery + 60-min hold đã **de-scope** (tweak ổn định). Xem `../stability/`.
