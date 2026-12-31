# Page API

Token: `access_token` của từng page từ `GET /v19.0/me/accounts` (OP-06). Test LIVE 2026-12-31,
uid 61597203621998, 2 page quản trị (vd page "Tuan Minh" id 1456777237529748, Personal blog).

## Tạo Page — UNSUPPORTED (OP-52)
`POST /me/accounts` → `#100 "valid test users only"` — Meta chặn tạo page qua open-graph (chỉ test-user).
**KHÔNG kết luận tạo-page-bằng-request thành công.** → GUI.

## Quản lý (REQUEST_SUPPORTED) — wrapper `M.page_*`
| Chức năng | Request | OP |
|---|---|---|
| Đọc info | `GET /v19.0/{page}?fields=name,about,category,fan_count,link` | OP-30 |
| Cập nhật info | `POST /{page}` about=/phone=/website=/description= → verify đọc lại | OP-31 |
| Đăng bài | `POST /{page}/feed` message= (link=/published=) | OP-32 |
| Comment như Page | `POST /{obj}/comments` (page tok) | OP-33 |
| Xoá bài/comment | `DELETE /{id}` (page tok) | OP-34 |
| React (user) lên bài Page | `POST /{pagepost}/reactions` type= (incl CARE) | OP-35 |

Tất cả RETEST LIVE qua wrapper = PASS (đọc / sửa+verify+restore / đăng+comment+xoá, tự dọn).

## Permission-gated (PERMISSION_DENIED)
| Chức năng | Request | Lỗi | OP |
|---|---|---|---|
| Đọc roles / assigned_users | `GET /v19.0/{page}/roles \| /assigned_users` | `#10` | OP-61 |
| Unreact trên bài Page | `DELETE /{pagepost}/likes` | `#10` (khác self-post) | OP-62 |
| Thêm/gỡ admin (classic) | `POST/DELETE /{page}/roles` user= role= | `#100`(NPE)/`#10` | OP-63 |

NPE (New Pages Experience / Profile Plus, tasks `PROFILE_PLUS_*`) KHÔNG nhận `POST /roles` dù token
FULL_CONTROL → cần **classic page** + acc nhận lời mời, hoặc GraphQL mutation private (doc_id, capture frida).

## Ảnh
- **Bìa Page** `POST /{page}?cover=` → accept-but-ignore → `UNSUPPORTED`/GUI (OP-54).
- **Avatar Page** `POST /{page}/picture` → `NOT_TESTED` (tránh đổi asset hiển thị; cơ chế như `/me/picture`) (OP-66).

## FarmKit xoay vòng page
`/likeall` `/followall` (main.m `pagesRotateJSON`): mỗi page dùng page token POST `{obj}/likes`|`/subscribers`.
`/pages` dùng `me/accounts` **bare** (không `/v19.0`) — verified chạy.
**Backlog:** FarmKit thiếu `edit_comment`; CARE short-circuit nên nới cho page post.
