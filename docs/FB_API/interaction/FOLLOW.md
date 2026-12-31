# Follow / Friend / Group

Ops: OP-36 follow · OP-37 unfollow · OP-40 resolve group · OP-41 resolve page · OP-42 join group · OP-43 leave group · OP-57 add friend (UNSUPPORTED) · OP-58 poke (UNSUPPORTED).

## Follow (REQUEST_SUPPORTED, có điều kiện)
`POST /{user_id}/subscribers` → `true` **nếu target đã bật "Người theo dõi"** (public figure);
target chưa bật → `#4302`. Verify: `/me/subscribedto` `total_count` tăng. Gỡ: `DELETE /{id}/subscribers`.
FarmKit `/follow` (acc cá nhân) + `/followall` (mỗi page follow). Status `HISTORICAL_PASS` (03/12).

## Group (REQUEST_SUPPORTED)
- Vào: `POST /{gid}/members` member=uid → `true`. Group MỞ = vào luôn; group CẦN DUYỆT = `true` = đã gửi yêu cầu (pending).
- Rời: `DELETE /{gid}/members/{uid}`.
- Resolve gid/uid: `M.resolve_group` / `M.resolve_page` nhận id số / link web / link phone / share / vanity / fb://.
  **NPE:** share/vanity page → PROFILE uid công khai (**khác** id admin `/me/accounts`).
- Tương tác TRÊN bài group: cần acc **là thành viên** (non-member → `#100`). Chưa có group kiểm soát → OP-65 `BLOCKED`.

## Không chạy (UNSUPPORTED)
- **Kết bạn** `POST /me/friends/{id}` → "Unsupported post request" (REST gỡ hẳn). Chỉ `ParentApprovedUserFriendRequest`(teen)/Bloks/GUI. (Follow thì được.) OP-57.
- **Poke** — deprecated. OP-58.
- **Bật công khai follow / ai-gửi-kết-bạn** (privacy audience) — không có REST, accept-but-ignore. OP-59.

⚠️ **An toàn:** follow/kết bạn/poke nhắm **người lạ thật** = rủi ro safety-block. Test chỉ nhắm acc thứ 2 của chính mình.
