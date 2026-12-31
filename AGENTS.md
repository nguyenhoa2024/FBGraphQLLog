# AGENTS.md — FBGraphQLLog

Dành cho mọi AI agent (Claude, Codex, …). Quy định giống [`CLAUDE.md`](CLAUDE.md).

## FACEBOOK API KNOWLEDGE BASE — MANDATORY
- Nguồn tài liệu DUY NHẤT: [`docs/FB_API/`](docs/FB_API/). Bắt đầu: `README.md` → `API_MASTER_INDEX.md` → `api_registry.json`.
- Trước khi làm task FB API: đọc registry + doc nhóm + lịch sử lỗi. KHÔNG nghiên cứu lại thứ đã có.
- KHÔNG test lại API đã biết UNSUPPORTED (trừ lý do kỹ thuật mới). KHÔNG báo LIVE_PASS từ bằng chứng lịch sử.
- Task API xong = đã cập nhật `api_registry.json` + `node docs/FB_API/tools/registry_tool.js check` (validate+render).

## Vai trò audit (Codex)
Khi được giao audit registry: KHÔNG sửa file, chỉ báo findings theo nhóm — miscategorization / missing-ops /
duplicates / source↔doc consistency / secret leakage / schema. Đối chiếu với source thật (`fb_api_interact.lua`,
`farmkit/main.m`, `FB_API_CAPABILITIES.md`, `REACTION_API_FINDINGS.md`). Kết luận VERDICT: CLEAN/MINOR/NEEDS-FIX.

## Bảo mật & ràng buộc
- KHÔNG commit token/cookie/password. Chạy secret scan (`registry_tool.js validate`) trước push.
- KHÔNG tự ý sửa production (FarmKit), bật lại tweak nghiên cứu, restart máy farm, merge main.
- Chỉ test trên tài nguyên được cấp quyền; không vượt permission/rate-limit/bảo vệ FB.
- KHÔNG xoá API thất bại khỏi danh mục; KHÔNG fake PASS; KHÔNG ghi đè lịch sử kiểm thử.
