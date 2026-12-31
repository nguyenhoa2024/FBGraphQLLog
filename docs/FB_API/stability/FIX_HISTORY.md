# Fix history — tweak nghiên cứu

| Commit | File | Fix | Kết quả |
|---|---|---|---|
| `542cdc1` | FBIntSniff | Lightweight: giảm alloc hot-path khi sniff interact | Bớt áp lực → hết suspend |
| `df5b498` | `FBTokenLogin/regsniff/Tweak.xm` | **byteCI/anyKW byte-scan TRƯỚC khi alloc NSString**; App Attest hooks + `%ctor` giữ nguyên | Không còn alloc mỗi request; cross-review SAFE |

## Trạng thái hiện tại
- Tweak nghiên cứu **DISABLED trên production** (chỉ `FBRegSniff.dylib.bak-20261229` inert trong TweakInject; dylib đã fix để ở `/var/jb/tmp`).
- FB production **sạch**: FB crash = 0, 0 jetsam trong phiên kiểm thử.
- **KHÔNG tự ý bật lại** tweak nghiên cứu trên production. Chỉ bật trên máy test khi cần soi lại GraphQL layer.

## Chưa hoàn chỉnh
Chưa coi là audit memory-leak hoàn chỉnh (device thiếu tool profiling: không ps/top/vmmap/footprint/leaks).
Chỉ đo gián tiếp `sysctl vm.*` + jetsam + `.ips` + liveness. Thread/socket/CPU không đo trực tiếp.
