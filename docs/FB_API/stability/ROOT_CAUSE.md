# Root cause — "văng về home"

| Yếu tố | Chi tiết |
|---|---|
| **Nguyên nhân đã xác minh** | Tweak nghiên cứu (FBIntSniff/FBRegSniff) cấp phát trên **hot-path** (NSString/NSJSON) mỗi request → áp lực bộ nhớ/CPU → iOS **suspend** app FB (biểu hiện như "văng về home"). |
| **KHÔNG phải** | Không phải FB crash (0 `.ips`), không phải lỗi từ `fb_api_interact` (chạy ngoài FB, trong XXTouch). |
| **Pid churn giả** | `battery.sh` (task phụ trợ của tôi) + `killall` tạo pid churn — nhầm thành crash. SIGKILL không sinh `.ips`. |
| **File liên quan** | `FBTokenLogin/regsniff/Tweak.xm` (hook NSJSONSerialization bắt request reg); FBIntSniff (interact sniff). |

## Vì sao API không thể crash FB
`fb_api_interact.lua` chạy trong XXTouch (process riêng), gọi `b-graph.facebook.com` qua HTTP builtin.
FB chỉ là **nguồn token** (qua FarmKit 9090) + đích hiển thị. API trả lỗi/timeout → chỉ ảnh hưởng harness,
KHÔNG đụng process FB.
