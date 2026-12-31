# Share / Post / Photo / Avatar

Ops: OP-24 post · OP-25 post public · OP-26 share link · OP-27 upload ảnh · OP-28 publish ảnh · OP-29 avatar · OP-44 publish trực tiếp (FAILED) · OP-53 cover (UNSUPPORTED) · OP-56 story (UNSUPPORTED).

## Chạy được (REQUEST_SUPPORTED)
| Việc | Request | OP |
|---|---|---|
| Đăng status | `POST /me/feed` message= | OP-24 |
| Đăng CÔNG KHAI (để người khác share) | `POST /me/feed` message= `privacy={"value":"EVERYONE"}` | OP-25 |
| Share link | `POST /me/feed` link= message= | OP-26 |
| Upload ảnh (chưa publish) | `POST /me/photos` url=/`-F source=@file` published=false | OP-27 |
| Publish ảnh | `POST /me/feed` `attached_media[0]={"media_fbid":photo_id}` (nhiều ảnh: `[1]`,`[2]`) | OP-28 |
| Ảnh + caption | như trên + message= | OP-28 |
| Set Avatar (+caption) | upload published=false → `POST /me/picture` photo= caption= | OP-29 |

## Không chạy
| Việc | Lý do | OP |
|---|---|---|
| Publish thẳng `/me/photos?published=true` | luôn `code 1` → dùng attached_media | OP-44 (FAILED) |
| Set Bìa (cover) user/page | `cover=` accept-but-ignore (deprecated) → GUI | OP-53/OP-54 |
| Up Story (user) | edge story chỉ cho PAGE → `FBStoryCreateMutation`(GraphQL)/GUI | OP-56 |
| **Reshare THẬT** (giữ attribution bài gốc) | bất khả qua token (RASP+Pando) — xem memory `fb-reshare-docid-rasp-wall` | — |

Share qua `me/feed link=` là **share-như-link-mới** (chạy mọi version), KHÁC reshare giữ nguồn.
