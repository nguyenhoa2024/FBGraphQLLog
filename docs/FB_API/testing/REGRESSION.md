# Regression

## API regression (2026-12-31)
Re-chạy toàn bộ bucket `LIVE_PASS` qua **wrapper** (không chỉ edge thô) trên uid 61597203621998:
đọc / react(7) / change / unreact / like / comment / reply / edit / delete / post / public / share /
upload+publish ảnh / avatar / page(get/update+restore/post/comment/del/react) — **PASS**, tự dọn.
UNSUPPORTED verify lại giữ nguyên (THANKFUL `#200`, react-comment `#100`, tạo page `#100`, roles/unreact-page `#10`).
FB crash = 0 (0 `.ips`, 0 JetsamEvent) suốt phiên.

## Stability regression (de-scoped)
Kế hoạch 30 cold + 30 warm + 30 bg/fg + 60-min hold + memory/thread/socket/CPU đã **de-scope** vì:
- Tweak nghiên cứu đã ổn định sau fix (commit `df5b498` regsniff byte-scan, `542cdc1` intsniff lightweight).
- "Văng về home" trước đó = tweak nghiên cứu alloc hot-path gây iOS suspend, KHÔNG phải FB crash (0 `.ips`).
- Device thiếu tool profiling → chỉ đo `sysctl vm.*` + jetsam + `.ips` + liveness.
Nếu cần: xem `../stability/` + harness `hold.sh`/battery.sh (đã chuẩn bị, chưa chạy full).

## Commit đã re-check (SAFE)
`df5b498` (regsniff byte-scan trước NSString alloc; App Attest hooks nguyên) · `fe6dc55` (api edit_comment+CARE) ·
`4326e21` (docs reconcile) · `eab06c4` (page wrappers) · `a0e6871` (page+object matrix).
