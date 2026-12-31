# API version & host

- **Host:** `https://b-graph.facebook.com` (app FB iOS dùng). Thêm `/v19.0/` khi cần nested field / `views` / `me/accounts` fields phức.
- **FB app version (lúc test):** `FBAV 588.1.0.66.71`, `FBBV 1119078847`.
- **Graph version theo edge:**
  - Mặc định (không prefix): comment/reply/like/react/feed/photos/picture/subscribers — chạy OK.
  - `/v19.0/` — **bắt buộc** cho `me/accounts` khi lấy nested field (`fan_count`…) và `{page}/roles`.
  - `/v7.0/` — **duy nhất** đọc được moderation node comment (`is_hidden`,`can_remove`). Không version → `#12 requires v2.2+`; `v8.0+` → `#12 Prefer GraphCommentNode deprecated`.
- **User-Agent app-like** (khớp device VietSpoof đang spoof):
  `[FBAN/FBIOS;FBAV/588.1.0.66.71;FBBV/1119078847;FBDV/<HWMachine>;FBMD/iPhone;FBSN/iOS;FBSV/<OSVersion>;FBSS/3;FBID/phone;FBLC/<locale>;FBOP/5;FBRV/0]`
  + `X-FB-Connection-Type: WIFI`, `X-FB-HTTP-Engine: Liger`.
- **Token:** `Authorization: OAuth <token>` — first-party `EAAAAA` (~247 ký tự), lấy từ FarmKit `127.0.0.1:9090`.
  Mỗi run lấy lại (= acc đang login), cache trong run, refresh khi `#190`.

## GraphQL surface (tham khảo, không gọi blind được)
Soi FBSharedFramework (181MB): **~5733 operation** (846 binary chính `FB_API_report.txt` + 4887 framework
`FB_API_operations_framework.txt`). Mutation thật tồn tại cho: Follow (`FBActorSubscribeCoreMutation`),
Story (`FBStoryCreateMutation`). KHÔNG có op cố định cho: đổi tên, cover thường, kết bạn, privacy-audience
→ đó là **Bloks server-driven** (flow động từ server + mật khẩu/review) ⇒ chỉ GUI. `doc_id` KHÔNG bắt được
vì FB 588 đẩy GraphQL qua native **Tigon/QUIC** (C++), ObjC hook không thấy body.
