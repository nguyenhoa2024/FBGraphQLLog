# Khả năng tương tác THEO LOẠI OBJECT

> Nguyên tắc: **KHÔNG đánh đồng** kết quả trên bài của chính mình với mọi object.
> Ma trận chi tiết per-operation: [`../API_CAPABILITIES_MATRIX.md`](../API_CAPABILITIES_MATRIX.md) *(generated)*.

| Object | React 6 cổ điển | CARE | Comment/Reply/Edit/Delete | Share | React-comment | Trạng thái |
|---|---|---|---|---|---|---|
| **USER_POST (own)** | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | UNSUPPORTED `#100` | LIVE 31/12 |
| **PAGE_POST (own)** | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | UNSUPPORTED `#100` | LIVE 31/12 |
| **PHOTO (own)** | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | REQUEST_SUPPORTED | UNSUPPORTED `#100` | LIVE 31/12 |
| **Bài NGƯỜI KHÁC** | REQUEST_SUPPORTED (HIST 03/12) | UNSUPPORTED `#200` | comment HIST_PASS | NOT_TESTED | UNSUPPORTED | HIST / NOT_TESTED |
| **GROUP_POST (non-member)** | UNSUPPORTED `#100` | UNSUPPORTED `#100` | NOT_TESTED | NOT_TESTED | UNSUPPORTED | acc chưa join |
| **GROUP_POST (member)** | NOT_TESTED (OP-65 BLOCKED) | — | NOT_TESTED | — | — | thiếu group test |
| **VIDEO (own)** | NOT_TESTED (OP-64 BLOCKED) | — | NOT_TESTED | NOT_TESTED | — | thiếu video own |
| **REEL (own)** | NOT_TESTED (OP-64 BLOCKED) | — | NOT_TESTED | NOT_TESTED | — | thiếu reel own |
| **COMMENT** | — | — | reply/edit/delete ✅; **react `#100`** | — | UNSUPPORTED `#100` | LIVE 31/12 |

## Ghi chú theo object
- **USER_POST / PHOTO own:** đọc `interaction/REACTION.md`, `interaction/COMMENT.md`, `interaction/SHARE.md`.
- **PAGE_POST:** react **user token** OK (OP-35); unreact bài page → `#10` (OP-62, cần quyền). Đọc `../page/PAGE_CAPABILITIES.md`.
- **Bài người khác:** chỉ test trên acc thứ 2 của mình; KHÔNG nhắm người lạ (safety-block). CARE/ mở rộng → `#200`.
- **GROUP:** `/reactions` bị chặn khi acc chưa là thành viên = **quyền tài khoản**, không phải API lỗi. `/likes` composite `gid_pid` ăn plain LIKE khi là thành viên.
- **VIDEO/REEL:** đọc metadata/views OK (OP-04) nhưng **KHÔNG tăng view** (không edge watch, OP-60). Tương tác own: chưa có tài nguyên → `BLOCKED`.
- **COMMENT là object:** reply/edit/delete/moderation OK; **reaction trên comment = `#100`** (cần GraphQL doc_id, OP-68).

## Backlog test theo object → xem `../testing/PENDING_TESTS.md`
