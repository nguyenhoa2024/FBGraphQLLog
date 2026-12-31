# Comment / Reply / Edit / Delete / Moderation

Ops: OP-20 comment · OP-21 reply · OP-22 edit · OP-23 delete · OP-08 moderation · OP-33 comment-như-page · OP-39 comment bài người khác · OP-51 react-comment.

## Thao tác
| Việc | Request | Kết quả | OP |
|---|---|---|---|
| Comment | `POST /{obj}/comments` message= | `{"id"}` | OP-20 |
| Reply (tạo comment con) | `POST /{comment_id}/comments` message= | `{"id"}` | OP-21 |
| **Sửa comment** (sửa nội dung, KHÁC reply) | `POST /{comment_id}` message= | `true`, đọc lại message đã đổi | OP-22 |
| Xoá comment/bài | `DELETE /{id}` | `true` → GET lại `subcode 33 gone` | OP-23 |
| Comment danh nghĩa Page | `POST /{obj}/comments` (page tok) | `{"id"}` | OP-33 |
| React trên comment | `POST /{cid}/reactions` | ❌ `#100` (REST không hỗ trợ) | OP-51 |

**Theo object:** comment lên bài CỦA MÌNH / PAGE MÌNH = `REQUEST_SUPPORTED`; lên bài NGƯỜI KHÁC (user token)
= `HISTORICAL_PASS` (farm 4/4 accept 03/12); Page comment bài **người khác** (page token) → **HTTP 403** (FarmKit bỏ `commentfb` page).

## Moderation / phát hiện spam (OP-08)
FB **KHÔNG có field `is_spam`**. Đọc gián tiếp qua comment node — **CHỈ `/v7.0`**:
`GET /v7.0/{cid}?fields=id,is_hidden,can_remove`.
- `is_hidden:false` + đọc được = **ok**.
- `is_hidden:true` = **hidden** (FB coi spam/kém chất lượng).
- GET `subcode 33` = **gone** (bị gỡ/reject/post bị xoá).
- Field user-token CÓ: `is_hidden,is_private,can_remove,can_comment,can_like,permalink_url`.
  Admin-only `#210`: `can_hide,can_reply_privately`. KHÔNG tồn tại `#100`: `status,is_pending,approval_status,review_status,moderation_status,is_approved`.
- ⇒ Comment **"đợi duyệt" KHÔNG check được** bằng token user. "Bị từ chối" = `gone`.

Helper: `M.cmt_status/cmt_spam/cmt_check/cmt_remove`. **LƯU Ý:** comment đang nhận điểm farm thì ĐỪNG auto-gỡ
(chỉ gỡ `hidden` khi cần; `gone` tự mất). Xem `feedback-never-delete-live-farm-comments`.
