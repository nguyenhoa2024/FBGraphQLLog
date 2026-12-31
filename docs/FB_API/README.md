# Facebook Request API — Knowledge Base

Nguồn tài liệu **DUY NHẤT làm chuẩn** cho mọi nghiên cứu Facebook Request API (token first-party
`EAAAAA`, host `b-graph.facebook.com`). Mục tiêu: **khỏi nghiên cứu lại từ đầu**, không mất dữ liệu
khi hết phiên, tra cứu nhanh, dễ bảo trì khi FB cập nhật version.

> Repo chứa KB chính: **FBGraphQLLog** · thư mục `docs/FB_API/`.
> Các repo khác (FBTokenLogin, FarmKit) chỉ **trỏ về đây** (xem `reference/SOURCE_MAPPING.md`).

## Bắt đầu từ đâu
1. **`api_registry.json`** — danh mục có cấu trúc **68 operation** (nguồn SỰ THẬT; mọi bảng MD sinh ra từ đây).
2. **`API_MASTER_INDEX.md`** — bảng tra nhanh theo category + trạng thái *(generated)*.
3. **`API_CAPABILITIES_MATRIX.md`** — ma trận tương tác **theo OBJECT** *(generated)*.
4. Bucket theo trạng thái *(generated)*: `API_SUPPORTED` · `API_HISTORICAL_PASS` · `API_FAILED` ·
   `API_UNSUPPORTED` · `API_PERMISSION_REQUIRED` · `API_BLOCKED` · `API_NOT_TESTED`.
5. Tra cứu chuyên đề: `interaction/`, `objects/`, `page/`, `reference/`, `testing/`, `stability/`, `history/`.

## Từ vựng
**Trạng thái kiểm thử** (`status`): `LIVE_PASS` (verify thực tế gần nhất 2026-12-31) · `HISTORICAL_PASS`
(pass 2026-12-03, chưa re-run) · `FAILED` (request chạy nhưng sai/không tác dụng) · `UNSUPPORTED`
(không có/không mở edge REST) · `PERMISSION_DENIED` (#10/#100 thiếu quyền) · `BLOCKED` (thiếu tài
nguyên được cấp quyền để test) · `NOT_TESTED`.

**Khả năng qua REQUEST** (`capability`, trả lời câu hỏi chính của dự án): `REQUEST_SUPPORTED` ·
`GUI_REQUIRED` · `PERMISSION_REQUIRED` · `UNSUPPORTED` · `NOT_TESTED`.

## Bảo trì — công cụ
```bash
cd docs/FB_API/tools
node registry_tool.js validate   # schema + unique id + counts khớp + doc-path + SECRET SCAN
node registry_tool.js render     # sinh lại MASTER_INDEX + MATRIX + 7 bucket từ api_registry.json
node registry_tool.js check      # validate + render (CI)
```
Sửa dữ liệu ⇒ **chỉ sửa `api_registry.json`** rồi `render`. Đừng sửa tay file *(generated)*.

## ⚠️ MANDATORY — quy trình cho mọi phiên AI sau
1. Trước khi làm bất kỳ task FB API: đọc **README.md → API_MASTER_INDEX.md → api_registry.json** + doc nhóm liên quan.
2. KHÔNG nghiên cứu lại thứ đã có kết quả. KHÔNG test lại API đã biết UNSUPPORTED trừ khi có lý do kỹ thuật mới.
3. KHÔNG báo `LIVE_PASS` dựa trên bằng chứng lịch sử. KHÔNG ghi đè lịch sử kiểm thử (append vào `history/`).
4. Thêm API mới / FIX / phát hiện lỗi ⇒ **cập nhật `api_registry.json` + `render` + `validate`** rồi mới coi là xong.
5. KHÔNG commit thông tin xác thực (token/cookie/password). KHÔNG tự ý sửa production (FarmKit đang chạy) hay bật lại tweak nghiên cứu.
6. Chỉ kiểm thử trên tài nguyên được cấp quyền; không vượt permission/rate-limit/bảo vệ của FB.

## Nguyên tắc dữ liệu
- **KHÔNG đánh đồng** kết quả trên bài của chính mình với khả năng trên mọi object (xem `object_matrix`).
- **`true` từ REST ≠ áp dụng thật** — nhiều param là *accept-but-ignore* (cover=, allow_subscriptions=, name...). Phải verify đọc lại.
- Lỗi permission của 1 object ≠ API chết cho mọi object.
