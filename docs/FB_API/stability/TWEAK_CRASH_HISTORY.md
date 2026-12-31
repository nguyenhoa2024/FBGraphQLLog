# Tweak crash history — điều tra "FB văng về home"

## Triệu chứng báo cáo
"Mở app FB crash liên tục" / "văng về home" trên máy test (5.21) khi bật tweak nghiên cứu
(FBIntSniff / FBRegSniff — hook đọc GraphQL/REST để soi inventory API).

## Điều tra (2026-12-31)
- Đếm crash log: **0 `Facebook*.ips`, 0 JetsamEvent** suốt phiên → **FB KHÔNG crash thật**.
- Đo `sysctl vm.page_free_count / vm.swapusage` + FB pid: pid **ỔN ĐỊNH** khi tweak tắt.
- "Crash liên tục" lần báo động = **task nền của chính tôi** (`battery.sh`) force-kill FB mỗi ~15s → pid churn.
  Dừng task (`TaskStop`) → FB pid ổn định 43044 qua nhiều mẫu.
- `killall -9` (SIGKILL) **KHÔNG tạo `.ips`** → pid churn do killall ≠ crash. (Khoá chẩn đoán.)

## Kết luận
"Văng về home" = tweak nghiên cứu alloc **hot-path** (Foundation/NSJSON) gây iOS **suspend** app,
KHÔNG phải FB crash. Harness `fb_api_interact` chạy **ON-device trong XXTouch** (ngoài FB) → lỗi API/timeout
KHÔNG thể làm FB crash.

Xem `ROOT_CAUSE.md`, `FIX_HISTORY.md`.
