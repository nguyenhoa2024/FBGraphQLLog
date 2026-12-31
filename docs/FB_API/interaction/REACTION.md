# Reaction (REST `POST /{obj}/reactions` type=)

Ops: OP-10..OP-18 (own), OP-35 (page post), OP-38 (người khác), OP-47..OP-50 (mở rộng), OP-51 (comment), OP-16 (CARE).

## Chốt
`POST /{object}/reactions` body `type=<TYPE>` đổi `viewer_reaction` ĐÚNG type (6 cổ điển + CARE tuỳ object).
Verify: `GET /{object}?fields=reactions.summary(true).limit(0)` → `summary.viewer_reaction`
(⚠️ `summary(total_count)` KHÔNG trả `viewer_reaction` — phải `summary(true)`). Đổi reaction = POST type mới. Gỡ = `DELETE /{obj}/likes`.

## Ma trận THEO OBJECT (KHÔNG đánh đồng)
| Object | 6 cổ điển | CARE | THANKFUL/PRIDE/FIRE/HUNDRED | react-comment |
|---|---|---|---|---|
| Bài/photo CỦA MÌNH (self, own-photo, own-page) | ✅ (OP-10..15) | ✅ **SET ĐƯỢC** (OP-16, LIVE 31/12 viewer=CARE typecount=1) | ❌ `#200` (OP-47..50) | ❌ `#100` (OP-51) |
| Bài NGƯỜI KHÁC (non-group) | ✅ (OP-38, HIST 03/12) | ❌ `#200` | ❌ `#200` | ❌ `#100` |
| Group post (acc KHÔNG là thành viên) | ❌ `#100` | ❌ `#100` | ❌ | ❌ |
| Comment (bất kỳ) | ❌ `#100` | ❌ | ❌ | ❌ |
| Video/Reel SỞ HỮU | NOT_TESTED (OP-64) | — | — | — |

- Enum hợp lệ: `{NONE, LIKE, LOVE, WOW, HAHA, SAD, ANGRY, THANKFUL, PRIDE, CARE, FIRE, HUNDRED}`.
- **CARE phụ thuộc QUYỀN SỞ HỮU** — chi tiết `history/2026-12-03.md` vs `2026-12-31.md`.
- `/reactions` "Unsupported" trên group = **quyền tài khoản** (acc chưa join), KHÔNG phải API lỗi.
- `/likes` (edge khác): ăn plain LIKE kể cả group (composite `gid_pid`) khi acc tương tác được, nhưng **bỏ qua `reaction_type`** → không dùng để thả reaction giàu.

## Đường đã loại
- Legacy `/method/reactions.add`, `/method/stream.addreaction` → `#2500`.
- GraphQL raw `q=` → cần `doc_id` nội bộ, không khả thi blind.
- react-comment thật: cần GraphQL mutation doc_id (OP-68, chưa capture được — Tigon/QUIC).

## Áp dụng
`M.react(obj,type)`; `M.REACT_REST = {LIKE,LOVE,WOW,HAHA,SAD,ANGRY,CARE}`; `M.alive(id)` phân biệt die vs blocked.
FarmKit farm: thả đúng type, bỏ fallback→like; care/group → báo `die=false` trung thực.
**FarmKit 1.0.1:** Farm = **link khách** nên CARE luôn `#200` → đã BỎ chip "Care" khỏi Farm Job (giữ guard `#200` defensive).
CARE-on-own chỉ có ý nghĩa ở nút React THỦ CÔNG / warm acc của mình, KHÔNG phải farm.
