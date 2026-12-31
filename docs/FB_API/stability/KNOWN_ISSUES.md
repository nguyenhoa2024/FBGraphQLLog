# Known issues / giới hạn còn tồn tại

| Vấn đề | Trạng thái | Ghi chú |
|---|---|---|
| Audit memory-leak chưa hoàn chỉnh | OPEN | Device thiếu tool profiling; chỉ đo gián tiếp. Cần profiling thật để kết luận. |
| Tweak nghiên cứu alloc hot-path | FIXED (df5b498, 542cdc1) | DISABLED trên production; chỉ bật máy test. |
| `doc_id` GraphQL mutation không bắt được | OPEN | FB 588 đẩy native Tigon/QUIC → ObjC hook không thấy body. Cần frida máy JB. Ảnh hưởng: react-comment, reshare-thật, admin-NPE, đổi tên/cover (Bloks). |
| FarmKit thiếu `edit_comment` | OPEN (backlog) | OP-22 chỉ có ở Lua. Không tự sửa production. |
| FarmKit CARE short-circuit | OPEN (backlog) | `main.m:~2140` chặn CARE cả object self/page; nên nới. |
| VPN bật → rotate proxy lỗi | KNOWN | `http=-1`/429 khi VPN bật; tắt VPN trước khi gọi. |

## Ràng buộc vận hành (KHÔNG vi phạm)
- KHÔNG bật lại tweak nghiên cứu trên production.
- KHÔNG tự ý sửa logic FarmKit đang chạy (chỉ audit + backlog).
- KHÔNG restart máy farm / production.
- KHÔNG commit token/cookie/password.
- Chỉ test trên tài nguyên được cấp quyền.
