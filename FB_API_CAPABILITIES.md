# FB Graph API — khả năng tương tác (token first-party EAAAAA)

Tổng hợp test LIVE trên app FB (iOS), token lấy ở **FarmKit `127.0.0.1:9090`** (JSON `{cookie,token,all_cookie_token}`). (Port cũ 46980/FBTokenExport đã bỏ.)
Dùng chung với helper [`fb_api_interact.lua`](./fb_api_interact.lua). Mục đích: khỏi phải dò lại.

## Setup chung
- **Token:** `GET http://127.0.0.1:9090/` (FarmKit) → JSON `{cookie,token,all_cookie_token}`, lấy field `token` (EAA..., ~247 ký tự). Mỗi lần chạy tự lấy lại = acc đang login; cache trong 1 run, refresh khi lỗi **190**.
- **Host:** `https://b-graph.facebook.com` (app dùng); thêm `/v19.0/` khi cần nested field / `views`.
- **Header app-like:** `Authorization: OAuth <token>` + `User-Agent: [FBAN/FBIOS;FBAV/588.1.0.66.71;FBBV/1119078847;FBDV/<HWMachine>;FBMD/iPhone;FBSN/iOS;FBSV/<OSVersion>;FBSS/3;FBID/phone;FBLC/<locale>;FBOP/5;FBRV/0]` (HWMachine/OSVersion/locale lấy live từ VietSpoof để trùng acc) + `X-FB-Connection-Type: WIFI`, `X-FB-HTTP-Engine: Liger`.

## ✅ THÀNH CÔNG (REST — test LIVE)
| Hành động | Request | Kết quả |
|---|---|---|
| Xác thực | `GET /me?fields=id,name` | `{"id","name"}` |
| Quyền token | `GET /me/permissions` | full legacy: publish_stream, manage_friendlists, photo_upload, status_update... |
| Comment | `POST /{obj}/comments` + `message=` | `{"id":"..."}` |
| Reply comment | `POST /{comment_id}/comments` + `message=` | `{"id"}` |
| **Sửa comment** | `POST /{comment_id}` + `message=` | `true`, đọc lại `message` đã đổi (LIVE 2026-12-31). Khác reply (reply tạo con). Wrapper `M.edit_comment`. |
| Like | `POST /{obj}/likes` | `true` |
| **React (trên POST)** | `POST /{obj}/reactions` + `type=` | 6 cổ điển LIKE/LOVE/HAHA/WOW/SAD/ANGRY → `true`, `viewer_reaction` đổi đúng type (LIVE 2026-12-31). **CARE → `true` trên object self/page** (LIVE 2026-12-31: viewer=CARE, typecount=1) nhưng `#200` trên group/object khác (2026-12-03) ⇒ **tuỳ object**. THANKFUL/PRIDE/FIRE/HUNDRED → `#200` (chỉ GUI). React trên **COMMENT** → `#100` (REST không hỗ trợ, cần GraphQL). |
| Gỡ reaction/like | `DELETE /{obj}/likes` | `true` |
| **Theo dõi (follow)** | `POST /{user_id}/subscribers` | `true` nếu target **đã bật "Người theo dõi"** (public figure). Target không bật follow → lỗi `(#4302) User cannot subscribe to this profile`. Verify `/me/subscribedto` `total_count` tăng. Gỡ: `DELETE /{id}/subscribers` |
| Đăng status | `POST /me/feed` + `message=` | `{"id"}` |
| Share bài/link | `POST /me/feed` + `link=<url>` + `message=` | `{"id"}` |
| **Đăng CÔNG KHAI** (để người khác share) | `POST /me/feed` + `message=` + `privacy={"value":"EVERYONE"}` | bài Công khai |
| Upload ảnh (chưa publish) | `POST /me/photos` + `url=<ảnh>` **hoặc** `-F source=@file` + `published=false` | `{"id":<photo_id>}` |
| **Publish ảnh** | `POST /me/feed` + `attached_media[0]={"media_fbid":"<photo_id>"}` | `{"id"}` (nhiều ảnh: thêm `[1]`,`[2]`) |
| **Ảnh + caption** | như trên + `message=<caption>` | post có ảnh + chữ |
| **Set Avatar (AVT)** | upload `published=false` → `POST /me/picture` + `photo=<photo_id>` | đổi avatar thật |
| **Set Avatar + caption** | `POST /me/picture` + `photo=<id>` + **`caption=<text>`** | ✅ avatar đổi + post "đã cập nhật ảnh đại diện" có `message`=caption |
| Xoá (post/comment) | `DELETE /{id}` | `true` |
| Đọc reel/video | `GET /v19.0/{id}?fields=id,permalink_url,length,views` | đọc được `views`, `length` |

## ❌ THẤT BẠI / KHÔNG CÓ REST
| Hành động | Lý do / cách thay |
|---|---|
| **Set Bìa (cover)** | `POST /me?cover=<id>` trả `true` nhưng **KHÔNG áp dụng** (REST `cover=` đã deprecated, accept-nhưng-ignore, kể cả ảnh published). → **GUI** / GraphQL mutation |
| Publish ảnh `/me/photos?published=true` | luôn `code 1 "unknown error"` (url + file đều lỗi). → publish bằng **attached_media** (ở trên) |
| **View / watch reel** | view = telemetry lúc app phát, **không có edge REST**; deep-link `fb://reel/{id}` rơi về home feed (FB chặn). → view thật chỉ qua app phát video |
| **Up Story (user)** | `POST /me/photo_stories` / `/me/stories` → **Unsupported** (edge story chỉ cho **Page**, không cho user); `GET /me/stories` nonexisting. → `FBStoryCreateMutation`/`FBStoryMutation` (GraphQL) hoặc **GUI** "Tạo tin" |
| **Lấy id reel đang xem** | **KHÔNG có API** (FB không có edge "đang xem"; reel fetch đi native QUIC). Chỉ có mẹo GUI copy-link (không phải API) → bỏ qua |
| **Kết bạn (add friend)** | `POST /me/friends/{id}` và `POST /{id}/friends` → **"Unsupported post request"** (REST đã gỡ hẳn). → `FBActor...FriendRequest` GraphQL / **GUI**. (Lưu ý: *follow* thì được — xem bảng ✅) |
| Poke | deprecated |
| Bật follow cho acc mình | `POST /me?allow_subscriptions=true` trả `true` nhưng **deprecated** (`code 12`), không chắc áp dụng |
| **Bật công khai follow / "ai gửi kết bạn = mọi người" / công khai danh mục** | **không có REST**. BẪY: `POST /me?allow_subscriptions=true` (và cả param bịa `followers_enabled`, `friend_request_setting`...) đều trả `true` nhưng **KHÔNG set gì** (`POST /me` trả true cho mọi param). → chỉ chỉnh qua app **Cài đặt → Quyền riêng tư** (GUI) / GraphQL |
| **Đổi tên (name)** | `POST /me?name=` → **Permission denied (code 10)**; `first_name`+`last_name` → trả `true` nhưng **KHÔNG áp dụng**; `/me/name` unsupported. Mutation đổi tên thật KHÔNG có trong inventory (FB làm qua **Bloks server-driven** + xác nhận mật khẩu + review, giới hạn ~60 ngày/lần). → **CHỈ GUI** (Cài đặt → Tên) |
| doc_id của GraphQL mutation (comment/react... của app) | FB 588 đẩy qua native **Tigon/QUIC** (C++), ObjC hook không bắt được → dùng REST ở trên thay vì doc_id |

## Đã soi FULL GraphQL surface của app (không chỉ REST)
Bung cả **FBSharedFramework** (181MB) → tổng **~5733 operation**: 846 ở binary chính ([FB_API_report.txt](./FB_API_report.txt)) + **4887 ở framework** ([FB_API_operations_framework.txt](./FB_API_operations_framework.txt)). Kết quả soi theo từng mục:
- **Follow**: `FBActorSubscribeCoreMutation`/`Unsubscribe` — **mutation thật** (+ REST `/subscribers`). ✅
- **Story**: `FBStoryCreateMutation`/`FBStoryMutation` — **mutation thật** (cần doc_id). 
- **Cover**: chỉ `FBMemorializedUpdateCoverPhotoMutation` (acc tưởng niệm). Cover thường **KHÔNG có mutation cố định**.
- **Kết bạn**: chỉ `ParentApprovedUserFriendRequestMutation` (teen). Gửi kết bạn thường **KHÔNG có**.
- **Đổi tên** / **privacy audience (ai follow/ai kết bạn)**: **KHÔNG có mutation nào**.
- → Mấy cái "không có" (cover/đổi tên/kết bạn/bật-privacy) là **Bloks server-driven**: FB gửi flow + action động từ server lúc runtime (không phải op cố định), xác nhận mật khẩu/review. **Không có API cố định gọi được → chỉ GUI.** doc_id không bắt được vì FB 588 đẩy qua native Tigon/QUIC.

## Ghi chú
- Token first-party **có đủ mọi quyền legacy**, nhưng nhiều hành động **nhắm người khác** (follow/kết bạn/poke) và **privacy settings** FB đã **khoá REST** → chỉ còn GraphQL mutation (xem inventory) hoặc GUI.
- **`true` từ REST ≠ áp dụng thật**: `cover=`, `allow_subscriptions=` là accept-nhưng-ignore (deprecated).
- **Chống hành động lạ:** cùng IP/proxy acc, giãn nhịp random, UA app khớp device, giới hạn/ngày.
- **Chặn safety:** follow/kết bạn/poke nhắm người lạ thật = bị chặn (liên hệ bên thứ 3); test thì nhắm acc thứ 2 của chính mình.
- **Nguồn:** test 2026-12-03 trên 5.248, acc `61587587302602` + `61587570983423` (lô acc này bị limit `/me/photos?published=true`, publish qua feed thì OK).

## Page management (LIVE 2026-12-31, uid 61597203621998, token page từ `me/accounts`)
Dùng PAGE token (field `access_token` của `/me/accounts`). Wrapper mới: `M.page_get/page_update/page_post/page_comment/page_del` + `M.call_tok`.

| Chức năng Page | Request | Phân loại |
|---|---|---|
| Đọc info Page | `GET /v19.0/{page}?fields=name,about,category,fan_count,link` (page tok) | **REQUEST_SUPPORTED** |
| Cập nhật info Page | `POST /{page}` + `about=` (và phone/website/description) → verify đọc lại | **REQUEST_SUPPORTED** |
| Đăng bài Page | `POST /{page}/feed` + `message=` (page tok) | **REQUEST_SUPPORTED** |
| Comment như Page | `POST /{obj}/comments` (page tok) | **REQUEST_SUPPORTED** |
| Xoá bài/comment Page | `DELETE /{id}` (page tok) | **REQUEST_SUPPORTED** |
| React (user) lên bài Page | `POST /{pagepost}/reactions` type= (incl CARE) | **REQUEST_SUPPORTED** |
| Đọc roles Page | `GET /v19.0/{page}/roles \| /assigned_users` | **PERMISSION_REQUIRED** (`#10`) |
| Unreact trên bài Page | `DELETE /{pagepost}/likes` | **PERMISSION_REQUIRED** (`#10`, khác self-post) |
| Thêm/gỡ admin Page (classic) | `POST/DELETE /{page}/roles` user= | **PERMISSION_REQUIRED** (cần acc nhận + classic page); NPE → `#100/#10` |
| **Tạo Page** | `POST /me/accounts` category_enum= | **UNSUPPORTED** (`#100` "valid test users only" — Meta chặn) |
| Ảnh bìa Page | `POST /{page}?cover=` | **UNSUPPORTED** (accept-but-ignore) |
| Ảnh đại diện Page | `POST /{page}/picture` | **NOT_TESTED** (tránh đổi asset hiển thị; cơ chế như `/me/picture`) |

## Ma trận tương tác theo OBJECT (LIVE 2026-12-31) — KHÔNG đánh đồng own-post với mọi post
| Object | 6 reaction cổ điển | CARE | Comment/Reply/Edit/Delete | Reaction comment |
|---|---|---|---|---|
| Bài cá nhân (own) | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | UNSUPPORTED (`#100`) |
| Bài Page (own) | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | UNSUPPORTED (`#100`) |
| Photo (own) | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | UNSUPPORTED (`#100`) |
| Bài người khác | PERMISSION_REQUIRED/NOT_TESTED | `#200` UNSUPPORTED (03/12) | NOT_TESTED | UNSUPPORTED |
| Group post (non-member) | `#100` UNSUPPORTED | `#100` | NOT_TESTED | UNSUPPORTED |
| Video / Reel (own) | NOT_TESTED (no owned) | NOT_TESTED | NOT_TESTED | — |
| Reel view/watch | — | — | — | UNSUPPORTED (no REST edge) |
Share: `POST /me/feed link=` = REQUEST_SUPPORTED (self/feed). Unreact self-post = REQUEST_SUPPORTED; unreact bài Page = PERMISSION_REQUIRED (`#10`).
