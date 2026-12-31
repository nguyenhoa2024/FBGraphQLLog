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

