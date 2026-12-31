# CHANGELOG — docs/FB_API

## 2026-12-31 — Khởi tạo Knowledge Base tập trung
- Tạo `docs/FB_API/` làm nguồn tài liệu DUY NHẤT cho FB Request API.
- `api_registry.json`: **68 operation** (OP-01..OP-68), nguồn sự thật, grounded từ `FB_API_CAPABILITIES.md`,
  `REACTION_API_FINDINGS.md`, `fb_api_interact.lua`, `farmkit/main.m`.
- `api_registry.schema.json` (draft-07) + `tools/registry_tool.js` (validate: schema/unique-id/counts/doc-path/**secret scan**; render: sinh MASTER_INDEX + MATRIX + 7 status bucket).
- Tài liệu: README, reference (ERROR_CODES, SOURCE_MAPPING, API_VERSION, COMPATIBILITY, PERMISSIONS),
  interaction (REACTION/COMMENT/SHARE/FOLLOW), objects, page, testing, stability, history.
- Giữ `baseline_snapshot` 57-op (Codex coarse) + ánh xạ sang 68 itemize trong `history/2026-12-31.md`.
- **Audit Codex:** hạ OP-07/08 LIVE_PASS→HISTORICAL_PASS (chỉ bằng chứng 03/12); thống nhất accept-but-ignore→FAILED;
  OP-67 capability→NOT_TESTED. Totals: LIVE_PASS=33, HISTORICAL_PASS=10, FAILED=6, UNSUPPORTED=11, PERMISSION_DENIED=3, BLOCKED=2, NOT_TESTED=3.
- Secret scan: CLEAN (không token/cookie/password). Schema: 0 vi phạm.
