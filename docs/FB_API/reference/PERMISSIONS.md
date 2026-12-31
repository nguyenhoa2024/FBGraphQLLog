# Permissions — token first-party & phạm vi

## Token first-party (`EAAAAA`)
`GET /me/permissions` (OP-02) trả **full legacy**: `publish_stream, manage_friendlists, photo_upload,
status_update, read_stream, user_about_me, ...`. Có đủ quyền legacy, NHƯNG:

- Hành động **nhắm người khác** (follow/kết bạn/poke) và **privacy settings** FB đã **khoá REST** → chỉ GraphQL mutation / GUI.
- Reaction mở rộng (THANKFUL/PRIDE/FIRE/HUNDRED) và react-comment → chỉ GUI/GraphQL.
- CARE: set được trên **object của mình**, `#200` trên object người khác.

## Page token (`access_token` của `/me/accounts`)
Lấy từ OP-06. Dùng cho OP-30..35 (đọc/cập nhật/đăng/comment/xoá/react page) = `REQUEST_SUPPORTED`.
**Giới hạn:** đọc roles (OP-61), unreact bài page (OP-62), thêm/gỡ admin NPE (OP-63) → `#10/#100`
`PERMISSION_DENIED` (cần classic page + role phù hợp + acc nhận lời mời, hoặc GraphQL doc_id private).

## Giới hạn an toàn (tự áp đặt — KHÔNG vượt)
- CHỈ test trên **tài khoản & nội dung được cấp quyền** (acc của mình, acc thứ 2 của mình, page mình quản trị).
- KHÔNG nhắm người lạ thật (follow/react/comment) → rủi ro safety-block.
- KHÔNG vượt permission / rate-limit / cơ chế bảo vệ FB. Giãn nhịp random, UA khớp device, cùng IP/proxy, giới hạn/ngày.
- Thiếu acc/group/page hợp lệ để test ⇒ đánh `BLOCKED` (không bịa PASS).
