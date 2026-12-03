# Thả reaction qua Graph REST (token first-party EAAAAA) — test LIVE 2026-12-03 (5.248)

## Chốt: REST THẢ ĐÚNG TYPE — không cần GUI/doc_id cho 6 reaction cổ điển

`POST /{object}/reactions` body `type=<TYPE>` đổi `viewer_reaction` ĐÚNG type.
Đọc lại chắc chắn: `GET /{object}?fields=reactions.summary(true).limit(0)` → `summary.viewer_reaction`.

Test lật liên tiếp trên 1 photo người lạ (non-group):
`NONE → HAHA → LOVE → ANGRY → WOW → (CARE trượt, giữ WOW) → DELETE → NONE` ✅

## Ma trận năng lực

| Object | like/love/wow/haha/sad/angry | care/thankful/pride/fire/hundred |
|---|---|---|
| photo / user / page post (non-group) | ✅ set đúng type | ❌ `(#200) Permissions error` |
| group post (acc KHÔNG là thành viên) | ❌ `(#100) Unsupported post request` | ❌ |

- Enum hợp lệ (lộ qua lỗi type sai): `{NONE, LIKE, LOVE, WOW, HAHA, SAD, ANGRY, THANKFUL, PRIDE, CARE, FIRE, HUNDRED}`.
  Nhưng chỉ **6 cổ điển** set được; nhóm mới (CARE/THANKFUL/PRIDE/FIRE/HUNDRED) nằm trong enum mà set → `#200 Permissions error` → chỉ GUI.
- `/reactions` **Unsupported trên group** = quyền tài khoản (acc chưa join group), KHÔNG phải API lỗi. Acc là thành viên thì mới tương tác được (kể cả GUI).
- `/likes` khác edge: ăn plain LIKE kể cả group (dùng composite `gid_pid`) khi acc tương tác được; **bỏ qua `reaction_type`** (luôn ra LIKE) → KHÔNG dùng để thả reaction giàu.
- Phân biệt link-chết vs acc-không-tương-tác-được: GET bare id — còn sống (có `id`) = acc không tương tác được (die=false); GET fail = link die (die=true).

## Đường KHÔNG dùng được (đã loại)

- Legacy REST `/method/reactions.add`, `/method/stream.addreaction` → `code 2500 Unknown path components` (đã gỡ).
- GraphQL raw `q=` tới `/graphql`: token QUA auth, chạm query parser nhưng cần schema/`doc_id` nội bộ (proprietary) → không khả thi blind.
- `/reactions` nhận token nhưng edge chỉ mở cho 6 reaction cổ điển như trên.

## Áp dụng (helper + farm)

- `fb_api_interact.lua`: `M.REACT_REST = {LIKE,LOVE,WOW,HAHA,SAD,ANGRY}` (set được qua REST); `M.alive(id)` phân biệt die vs blocked.
- `FARM_TDTT_API.lua`: thả ĐÚNG type (bỏ fallback→like); care/group → báo die=false trung thực; delay 3-5s trước khi report (gửi duyệt).
- Farm cycle LIVE: commentfb 4/4 accept; reaction — like 2/2 OK, love/haha trên group acc chưa join → FAIL `[acc ko tuong tac duoc]` die=false, farm vẫn accept report.
