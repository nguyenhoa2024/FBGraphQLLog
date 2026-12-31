# Known issues / giới hạn còn tồn tại

| Vấn đề | Trạng thái | Ghi chú |
|---|---|---|
| Audit memory-leak chưa hoàn chỉnh | OPEN | Device thiếu tool profiling; chỉ đo gián tiếp. Cần profiling thật để kết luận. |
| Tweak nghiên cứu alloc hot-path | FIXED (df5b498, 542cdc1) | DISABLED trên production; chỉ bật máy test. |
| `doc_id` GraphQL mutation không bắt được | OPEN | FB 588 đẩy native Tigon/QUIC → ObjC hook không thấy body. Cần frida máy JB. Ảnh hưởng: react-comment, reshare-thật, admin-NPE, đổi tên/cover (Bloks). |
| FarmKit thiếu `edit_comment` | WONTFIX (farm) | OP-22 chỉ có ở Lua. KHÔNG phải nhu cầu farm (farm = link khách, không sửa comment). Chỉ cần nếu làm tool thủ công/warm. |
| FarmKit chặn CARE trong farm | RESOLVED (1.0.1) | Đã BỎ chip "Care" khỏi Farm Job. Farm = link khách = CARE `#200` → chặn là đúng. CARE-on-own chỉ cho nút thủ công/warm. |
| Farm Job: toggle "Reaction/Like vào BÌNH LUẬN" | OPEN | Khi bật + chọn reaction → react-comment = `#100` (fail). Like-vào-comment chưa verify. Chờ quyết bỏ/giữ. |
| VPN bật → rotate proxy lỗi | KNOWN | `http=-1`/429 khi VPN bật; tắt VPN trước khi gọi. |

## Ràng buộc vận hành (KHÔNG vi phạm)
- KHÔNG bật lại tweak nghiên cứu trên production.
- KHÔNG tự ý sửa logic FarmKit đang chạy (chỉ audit + backlog).
- KHÔNG restart máy farm / production.
- KHÔNG commit token/cookie/password.
- Chỉ test trên tài nguyên được cấp quyền.
