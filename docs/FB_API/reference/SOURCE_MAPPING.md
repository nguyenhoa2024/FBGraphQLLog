# Source mapping — wrapper ↔ operation ↔ source file

Ánh xạ giữa OP-xx (registry) và code thực thi. Khi FIX code, cập nhật cả `api_registry.json`.

## Lua client — `fb_api_interact.lua`
Có **2 bản byte-identical** (phải sync khi sửa):
`FBTokenLogin/lua/fb_api_interact.lua` ⟷ `FBGraphQLLog/fb_api_interact.lua`.

| Wrapper | OP | Edge |
|---|---|---|
| `M.me` | OP-01 | GET /me |
| `M.get` / `M.alive` | OP-03 | GET /{id} |
| `M.views` | OP-04 | GET /v19.0/{id} views |
| `M.avatar_url` / `M.has_avatar` | OP-05 | GET /{id} picture |
| `M.pages` | OP-06 | GET /v19.0/me/accounts |
| `M.cmt_status`/`cmt_spam`/`cmt_check`/`cmt_remove` | OP-08, OP-23 | GET /v7.0/{cid}; DELETE /{cid} |
| `M.react` | OP-10..OP-17, OP-38, OP-47..50 | POST /{obj}/reactions |
| `M.unreact` | OP-18 | DELETE /{obj}/likes |
| `M.like` | OP-19 | POST /{obj}/likes |
| `M.comment` | OP-20, OP-39 | POST /{obj}/comments |
| `M.reply` | OP-21 | POST /{cid}/comments |
| `M.edit_comment` | OP-22 | POST /{cid} message= |
| `M.del` | OP-23 | DELETE /{id} |
| `M.post` | OP-24 | POST /me/feed |
| `M.share` | OP-26 | POST /me/feed link= |
| `M.upload_photo` | OP-27 | POST /me/photos published=false |
| `M.photo` | OP-28 | POST /me/feed attached_media |
| `M.avatar` | OP-29 | POST /me/picture |
| `M.page_get` | OP-30 | GET /v19.0/{page} |
| `M.page_update` | OP-31 | POST /{page} |
| `M.page_post` | OP-32 | POST /{page}/feed |
| `M.page_comment` | OP-33 | POST /{obj}/comments (page tok) |
| `M.page_del` | OP-34 | DELETE /{id} (page tok) |
| `M.page_roles` | OP-61 | GET /{page}/roles |
| `M.page_add_admin`/`page_remove_admin` | OP-63 | POST/DELETE /{page}/roles |
| `M.follow`/`M.unfollow` | OP-36/OP-37 | POST/DELETE /{id}/subscribers |
| `M.resolve_group`/`M.resolve_page` | OP-40/OP-41 | logged-out GET |
| `M.join_group`/`M.leave_group` | OP-42/OP-43 | POST/DELETE /{gid}/members |
| `M.react_cmt` | OP-51 | POST /{cid}/reactions → #100 (giữ để tương thích) |
| `M.call` / `M.call_tok` | (generic) | gọi edge tuỳ ý bằng user/page token |

## FarmKit native — `farmkit/main.m` (app com.hoaqn.fbfarmkit "Pury", serve 9090)
Client Lua: `API ALL/API_com.hoaqn.fbfarmkit.lua`. 10 route HTTP (GET): `/` `/messenger` `/kcdump`
`/resolve` `/pages` `/avt` `/checkavt` `/follow` `/likeall` `/followall`.

| Route / điểm code | OP | Ghi chú |
|---|---|---|
| `/` (buildJSON) | (token source) | `{cookie,token,all_cookie_token}` — nguồn token cho Lua client |
| `/resolve` | OP-40/OP-41 | resolve link → object id |
| `/pages` (main.m:753/757) | OP-06 | GET `me/accounts` **bare, KHÔNG `/v19.0`** — ĐÃ VERIFY chạy (count=2); KHÔNG phải #12. |
| `/avt` | OP-27+OP-29 | up ảnh → /me/picture |
| `/checkavt` | OP-05 | has_avatar |
| `/follow` | OP-36 | POST {obj}/subscribers |
| `/likeall` `/followall` | OP-19/OP-36 ×N page | xoay vòng mỗi page |
| farm job loop `RMAP[base]` (~main.m:2116) | OP-10..19,38 | Handler guard `base=="care"` trả note "#200" (defensive). Farm = **link khách** nên CARE luôn `#200` → **đúng**. |
| Farm Job chips (main.m typeDefs) | OP-19/38/39/36 | **FarmKit 1.0.1: đã BỎ chip "Care"** (vô dụng trên link khách). Còn 8 chip chạy được: CMT/Like/Love/Haha/Wow/Sad/Angry/Follow. |
| TDTT_FIELDS (main.m:~513) | — | farm chỉ xin 6 cổ điển + like + follow (bỏ care + commentfb-page). |

### FarmKit — khác biệt so với Lua client (KHÔNG tự sửa production)
- `me/accounts` bare = **cố ý & chạy đúng** — KHÔNG thêm `/v19.0` (chỉ cần khi lấy nested field như `fan_count`).
- FarmKit thiếu `edit_comment` (OP-22) — **KHÔNG phải nhu cầu farm** (farm không sửa comment trên link khách); chỉ liên quan tool thủ công/warm acc của mình.
- CARE-on-own (OP-16) set được qua REST nhưng **KHÔNG liên quan farm** (farm = link khách = CARE #200). Chỉ dùng cho nút React THỦ CÔNG / warm acc của mình.

## Tweak nghiên cứu (đọc-only, hiện DISABLED trên production)
`FBTokenLogin/regsniff/Tweak.xm` (commit `df5b498`), `FBGraphQLLog/Tweak.xm` — hook đọc GraphQL/REST
để soi inventory. Xem `stability/`.
