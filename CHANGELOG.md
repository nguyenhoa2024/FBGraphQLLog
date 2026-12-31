## 1.0.16 - 2026-12-31
- v1.0.16: remove ALL FBGraphQLQuery hooks (init + queryName getter both crash FB)

Both %hook init and manual swizzle on queryName getter crash FB.
FBGraphQLQuery cannot be safely hooked. Rely on NSMutableURLRequest logall
(captures all graph.facebook.com bodies) + existing FBGraphQLRequest hooks.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.16 - 2026-12-31
- BỎ HOÀN TOÀN FBGraphQLQuery hook (cả %hook init lẫn queryName getter đều crash FB)
- Giữ NSMutableURLRequest logall: bắt MỌI body tới graph.facebook.com (Tigon?)
- Giữ FBGraphQLRequest + NSURLSession + ctor swizzle hooks

## 1.0.14 - 2026-12-31
- BỎ %hook FBGraphQLQuery (crash FB khi swizzle init)
- Thay bằng manual swizzle queryName getter trong %ctor → an toàn
- NSMutableURLRequest logall: bắt MỌI body tới graph.facebook.com

## 1.0.13 - 2026-12-31
- sniffer v1.0.13: make logall path ultra-light to survive the create burst

Tapping Create fires a burst of queries; building a 12KB [parameters description]
per query crashed FB. In logall mode, non-candidate queries now log just "[q] name"
(a single getter), and only page-creation candidates read full docID+variables.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.13 - 2026-12-31
- logall path SIÊU NHẸ: non-candidate chỉ log "[q] tên" (1 getter), KHÔNG description parameters (12KB/query → crash burst)
- Chỉ ứng viên (page/creat/profileplus) mới đọc đầy đủ docID+variables (hiếm → an toàn)
- Mục tiêu: sống sót burst query lúc tap Create, lộ ra tên mutation tạo page

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.12 - 2026-12-31
- sniffer v1.0.12: hook FBGraphQLQuery (the real hot path), gated by gLogAll

Feed browsing with /logall produced zero FBGraphQLRequest hits, so requests are
not built via initWithQuery. The real construction path is FBGraphQLQuery
initWithParameters:configuration:initInfo: (it fired so often it crashed 1.0.7).
Re-add that hook plus initWithQueryName:, gated behind gLogAll so it is inert at
launch and only works during the create-page window. Read doc_id out of the
configuration object plus queryName and variables.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.12 - 2026-12-31
- Phát hiện: FBGraphQLRequest.initWithQuery KHÔNG kích hoạt (feed logall = 0). Đường nóng thật là FBGraphQLQuery
- Re-add hook FBGraphQLQuery initWithParameters:configuration:initInfo: + initWithQueryName: — GATE bằng gLogAll (OFF lúc launch → không crash; ON khi tạo page)
- Đọc doc_id từ configuration (documentID/persistIDHash/persistedQueryIdentifier...) + queryName + variables + cfgClass
- Dùng để soi đúng mutation tạo page qua /logall

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.11 - 2026-12-31
- sniffer v1.0.11: debug /logall mode to find the real create-page request name

captured=0 after creating a page: the mutation's queryName is outside the filter
or uses a different initializer. Add gLogAll (OFF at launch, toggled via /logall
and /lognone only after FB is up, so no launch crash) to log every FBGraphQLRequest
(queryName+docID+opType), plus hook the private _initWithPath:parameters:httpMethod:.
Use this to discover the exact name/doc_id, then lock the filter.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.11 - 2026-12-31
- DEBUG: thêm cờ gLogAll + endpoint /logall và /lognone (chỉ bật SAU khi FB mở → không crash launch)
- Khi gLogAll=ON: log MỌI FBGraphQLRequest (queryName+docID+opType) để soi tên mutation tạo page (filter cũ bắt trượt)
- Thêm hook FBGraphQLRequest _initWithPath:parameters:httpMethod: (đường private) — log khi logall
- Mục tiêu: tìm ĐÚNG tên/doc_id của request tạo page rồi chốt filter

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.10 - 2026-12-31
- sniffer v1.0.10: fix launch crash — drop FBGraphQLQuery hook, keep arg-filtered request hook

v1.0.7-1.0.9 crashed FB on launch: the FBGraphQLQuery hook called valueForKey (KVC)
on every query during FB's high-frequency startup. Verified by disabling the dylib
(FB launches clean). Keep only FBGraphQLRequest initWithQuery:queryName:callerClass:,
filter cheaply on the queryName NSString argument (no KVC on the hot path), and read
queryID/parameters only for page-creation candidates.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.10 - 2026-12-31
- FIX CRASH launch: bỏ hook FBGraphQLQuery (gọi valueForKey/KVC mỗi query lúc FB khởi động → crash, FB không mở được)
- Giữ DUY NHẤT hook FBGraphQLRequest initWithQuery:queryName:callerClass:
- Lọc rẻ bằng THAM SỐ queryName (NSString arg) — không KVC trên đường nóng; chỉ đọc queryID/parameters cho ứng viên tạo-page
- Xác nhận: tắt dylib thì FB mở bình thường → đúng là hook cũ gây crash

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.9 - 2026-12-31
- fix build: remove now-unused recordObj/introspectGQL (-Werror unused-function)

The filtered GraphQL hook no longer calls recordObj (and thus introspectGQL),
so both were dead and tripped -Wunused-function/-Werror. Delete them.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.8 - 2026-12-31
- sniffer: LỌC theo tên query trong hook (page/creat/profileplus/compose) — chỉ làm việc nặng với ứng viên tạo-page
- Bỏ introspectGQL nặng trên đường GraphQL request (gây crash do volume feed + watchdog ở 1.0.7)
- Dùng lite(): đọc queryID(doc_id)+parameters(variables)+operationType, cap chặt
- Thêm đọc cfg.documentID/persistIDHash cho persisted-query
- Giữ FB sống khi lướt feed; vẫn bắt được mutation TẠO PAGE

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.7 - 2026-12-31
- sniffer v1.0.7: hook the real GraphQL pipeline (FBGraphQLRequest/FBGraphQLQuery)

Runtime probing via /m?c= proved FBGraphQLService/FBTigonGraphQLService/
FBPandoGraphQLService do not exist, so the 1.0.4-1.0.6 service hooks were inert.
The real pipeline is FBGraphQLRequest (exposes -queryID = doc_id) wrapping
FBGraphQLQuery (-queryName, -parameters = variables). Hook the request init and
both query inits (including the modern initWithParameters:configuration:initInfo:
persisted-query path) and widen introspectGQL keys, to capture the create-page
mutation's doc_id + variables even though it is sent over the native Tigon transport.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.7 - 2026-12-31
- sniffer: HOOK ĐÚNG pipeline GraphQL thật (phát hiện qua /m?c=)
- FBGraphQLService/Tigon/Pando KHÔNG tồn tại → hook cũ vô hiệu hoàn toàn
- Hook FBGraphQLRequest initWithQuery:queryName:callerClass: → đọc -queryID (DOC_ID) + query
- Hook FBGraphQLQuery initWithParameters:configuration:initInfo: (đường persisted-query hiện đại) + initWithQueryName:
- introspectGQL(): thêm key queryID/parameters/operationType/configuration/friendlyName → lấy doc_id+variables
- Mục tiêu: bắt mutation TẠO PAGE (đi qua Tigon native, trước giờ bỏ sót)

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.6 - 2026-12-31
- sniffer v1.0.6: safe discovery endpoints /names and /m?c= (drop crashing /classes)

Full class enumeration with class_copyMethodList crashed FB with an uncatchable
signal. Replace with /names (class_getName-only enumeration, filtered) and
/m?c=<Class> (single named class via objc_getClass) so we can locate the exact
GraphQL service class + mutation selector without crashing the app.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.6 - 2026-12-31
- sniffer: BỎ /classes (full method-enum làm CRASH FB - signal không @try bắt được)
- Thêm /names: chỉ liệt kê TÊN class khớp filter (graphql+service/pando/tigon) — an toàn, chỉ class_getName
- Thêm /m?c=<Class>: dump selector của ĐÚNG 1 class theo tên (objc_getClass, không enum toàn bộ)
- Quy trình: /names -> chọn class service -> /m?c=Class -> lấy selector mutation -> hook chính xác

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.5 - 2026-12-31
- sniffer v1.0.5: add GET /classes runtime dump to find real GraphQL mutation class+selector

The 1.0.4 service hooks never fired (all captures were [URL]/NSURLSession),
suggesting the guessed class names are wrong. /classes enumerates runtime
classes matching GraphQL service/Pando/Tigon/page-mutation and dumps their
mutation/fetch/query/perform selectors so we can hook the exact chokepoint
the create-page mutation uses.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.5 - 2026-12-31
- sniffer: thêm endpoint GET /classes — dump runtime tên class + selector (mutation/fetch/query/perform) của mọi class GraphQL service/Pando/Tigon
- Mục đích: tìm ĐÚNG class+selector FB dùng để bắn mutation TẠO PAGE (hook 1.0.4 không bắt được → nghi tên class đoán sai, %hook vô hiệu)
- Không đổi hành vi app; chỉ phục vụ soi runtime qua 127.0.0.1:46981/classes

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.4 - 2026-12-31
- sniffer: hook GraphQL SERVICE layer (Tigon/Pando) để bắt mutation không qua NSURLSession

- Thêm hook fetchQuery: trên FBGraphQLService/FBTigonGraphQLService/FBPandoGraphQLService
- Thêm performMutationWithInput:session:suppressNewsFeed: (bắt input mutation)
- introspectGQL(): KVC + quét property (doc/query/variable/param) -> lấy docID+variables mọi class
- Mục tiêu: bắt mutation TẠO PAGE (đi qua Tigon, sniffer cũ bỏ sót)

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>

## 1.0.3 - 2026-12-03
- hook initWithQueryName (GraphQL query builder) - bat name+variables react/comment

## 1.0.2 - 2026-12-03
- Merge branch 'main' of github.com:nguyenhoa2024/FBGraphQLLog

## 1.0.1 - 2026-12-03
- FBGraphQLLog: hook request GraphQL app FB, serve 46981 lay doc_id/variables

