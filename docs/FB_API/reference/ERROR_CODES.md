# Error codes — Facebook Graph REST (token first-party)

Mã lỗi đã GẶP THỰC TẾ trong nghiên cứu. Phân biệt: lỗi **quyền** ≠ API chết; lỗi 1 object ≠ giới hạn mọi object.

| Code | Nghĩa | Khi nào gặp (op) | Diễn giải |
|---|---|---|---|
| `#10` | Permission denied | OP-55 đổi tên; OP-61 đọc roles page; OP-62 unreact bài page; OP-63 admin NPE | Thiếu quyền/role. **KHÔNG phải API chết** — cần token/role phù hợp hoặc GUI. |
| `#12` | Deprecated / cần version | `me/accounts` nested field không `/v19.0`; comment node v8.0+ (`Prefer GraphCommentNode`); OP-45 `allow_subscriptions` | Field/edge bị version-gate hoặc deprecated. Thêm `/v19.0` (nested) hoặc dùng `/v7.0` (comment moderation). |
| `#100` | Unsupported operation / nonexisting | OP-51 react-comment; OP-52 tạo page ("valid test users only"); OP-63 admin NPE; group non-member; object đã xoá (GET) | Edge không mở cho ngữ cảnh này. Với tạo-page = Meta chặn open-graph. |
| `#190` | Token invalid/expired | bất kỳ op | Helper tự refresh token 1 lần (lấy lại từ FarmKit 9090) rồi retry. |
| `#200` | Permissions error (reaction) | OP-16 CARE trên object người khác; OP-47..50 THANKFUL/PRIDE/FIRE/HUNDRED | Reaction mở rộng chỉ set qua GUI/GraphQL. 6 cổ điển + CARE(own) thì REST set được. |
| `#4302` | User cannot subscribe to this profile | OP-36 follow | Target CHƯA bật "Người theo dõi". Không phải lỗi code. |
| `#2500` | Unknown path components | legacy `/method/reactions.add`, `/method/stream.addreaction` | Đường legacy đã gỡ — bỏ. |
| `code 1` | unknown error | OP-44 `/me/photos?published=true` | Publish trực tiếp bị chặn lô acc → dùng attached_media (OP-28). |
| `code 12` | deprecated param | OP-45 `allow_subscriptions`, OP-46 first/last name | *accept-but-ignore*: trả `true` nhưng KHÔNG áp dụng. |
| `error_subcode 33` | does not exist | OP-23 sau khi DELETE; OP-08 comment bị gỡ/reject | Object đã biến mất = **gone**. Dùng để verify xoá + phát hiện comment bị từ chối. |
| `HTTP 403` | Forbidden | Page COMMENT bài người khác (page token) | FarmKit bỏ `commentfb` page vì 403. |
| `timeout` | — | mạng/proxy | VPN bật → `http=-1`; tắt VPN trước khi gọi. |

## Bẫy *accept-but-ignore* (trả `true` nhưng KHÔNG set)
`POST /me` trả `true` cho **mọi** param. Đã xác nhận không áp dụng: `cover=`, `allow_subscriptions=`,
`first_name/last_name`, `followers_enabled`, `friend_request_setting`, `name` (→ #10). **Luôn verify đọc lại.**

## Phân biệt link-chết vs acc-không-tương-tác-được
`GET` bare id: còn trả `id` = object sống, acc chỉ không có quyền (die=false). `GET` fail = link die (die=true).
Xem `M.alive(id)` (OP-03).
