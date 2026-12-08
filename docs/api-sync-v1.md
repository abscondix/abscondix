# 同步 API 契约（v4 E2EE 密文管道）

> **现行唯一同步契约**。v1/v2/v3 明文 `/sync/push`、`/sync/pull` 管道已从
> server 与 client 移除（2026-09-14）；历史契约只在 git 历史中保留。
> 本文与 `服务端 e2ee.ts`、`blobs.ts` 对齐；代码为准。

## 0. 通用

- Base URL：默认 `http://localhost:8787`（开发环境）。
- 鉴权：除 `/healthz`、`/app/info`、`/register/*`、`/emergency/pub*`、
  `/emergency/claim` 外，所有路由要求请求头：
  `x-sync-token: <用户 token>`。
  server 以 `sha256(token)` 查 `users.token_hash` 并注入 `req.userId`；
  `SYNC_TOKEN` 只映射 `admin` 虚拟身份，不能用于 App 业务同步。
- 错误统一：
  `{ "error": { "code": string, "message": string } }`。
- 时间：`created_at / updated_at / occurred_at` 为定长 27 字符
  `YYYY-MM-DDTHH:MM:SS.ffffffZ`（UTC，微秒 6 位）；服务端只透传不重排。
- 服务端不理解业务字段：同步行只校验信封，`payload` 为端侧密文。
- 健康检查 `/healthz` 返回 `{status, version}`（version=服务端版本，2026-10-29 起）。

## 1. 主密钥信封

主口令与 12 词恢复码各对应一个信封，均只能由端侧解开。

### POST /e2ee/keys

```json
{
  "kind": "passphrase",
  "wrapped_dek": "base64/字符串（端侧密文）",
  "salt": "base64/字符串",
  "kdf_params": "{\"m\":65536,\"t\":3,\"p\":1}",
  "key_id": "64位小写hex = SHA-256(DEK)"
}
```

- `kind` 省略 = `passphrase`；可选 `recovery`（新客户端必须先确认
  `GET /e2ee/status.key_envelope_kinds` 含 `recovery`，否则旧 server 会覆盖）。
- `key_id` 是**非秘密**的 DEK 指纹（`SHA-256(DEK)` 十六进制）；首次登记后可省略
  仅限旧客户端兼容期。口令信封与恢复信封必须使用同一个 `key_id`。
- **原子 CAS**：同一 `(user, kind)` 只允许同 `key_id` 更新；不同 `key_id`
  返回 `409 KEY_MISMATCH`，**绝不覆盖**（防两台设备同时首次启用各自生成 DEK）。
- 字段长度上限：`wrapped_dek` 4096、`salt` 128、`kdf_params` 1024。
- 响应 `{ "ok": true }`。

### GET /e2ee/keys?kind=passphrase|recovery

返回：

```json
{
  "kind": "passphrase",
  "wrapped_dek": "...",
  "salt": "...",
  "kdf_params": "...",
  "updated_at": "2026-10-20T00:00:00.000000Z",
  "key_id": "64位小写hex；旧信封尚未登记时为 null"
}
```

未生成返回 `404 NOT_FOUND`。

## 2. 密文行同步

行结构：

```json
{
  "table": "transactions",
  "id": "<uuid>",
  "updated_at": "2026-10-20T00:00:00.000000Z",
  "deleted": false,
  "payload": "<端侧密文>",
  "group_id": null,
  "owner": null
}
```

- `table`：已知业务表，或 L1 表名 token（16 位小写 hex）。
- `id`：非空字符串。
- `deleted`：布尔；软删也用行同步。
- `group_id`：家庭共享组行可选；写入者须为该组 `readwrite` 成员。
- `owner`：组行原始所有者 user id，可选。

### POST /e2ee/push

```json
{
  "key_id": "64位小写hex = SHA-256(本机DEK)",
  "rows": [ { "table": "items", "id": "...", "updated_at": "...", "deleted": false, "payload": "..." } ]
}
```

- **密钥身份闸**：口令信封登记了 `key_id` 后，`key_id` 必填且必须完全一致；
  缺失或不同 → `409 KEY_MISMATCH`，整批拒收（防止异钥继续写数据）。
- 按 `(user_id, table, id)` 做 LWW：来行 `updated_at` 严格更大才写入，
  否则 `skipped`。
- 超过行数配额返回 `413 QUOTA_EXCEEDED`。
- 响应：`{ "applied": n, "skipped": m }`。

### POST /e2ee/pull

```json
{ "since": "2026-10-20T00:00:00.000000Z", "tables": ["items", "health_visits"] }
```

- `since` 省略/null = 全量；必须是 27 字符 UTC ISO8601。
- `tables` 省略 = 旧客户端兼容的 legacy 表集；显式传空/未知表返回 400。
- 可见性：本人的私有行 + 本人所属组的共享行。
- 响应：`{ "rows": [ <行结构> ] }`，按 `updated_at` 升序。

### POST /e2ee/tables/rename

L1 表名 token 化迁移；批量把自己/组的存量真名行改为 token，幂等：

```json
{ "group_id": null, "renames": [ { "from": "items", "to": "0123456789abcdef" } ] }
```

响应：`{ "ok": true, "renamed": n }`。

## 3. 状态与用量

### GET /e2ee/status

```json
{
  "sync_rows": 123,
  "key_envelope_kinds": ["passphrase", "recovery"]
}
```

`key_envelope_kinds` 是恢复码能力探测字段；旧 server 无此字段，新客户端
不得向旧 server 上传 `kind=recovery`。

### GET /e2ee/usage

返回本人（含所属组）行数/字节、照片 blob 数/字节、云备份文件数/字节与
对应配额；配额 `0` = 不限（默认）。

## 4. 照片附件 blob

内容寻址、端侧加密；`hash` 为 64 位小写 hex，`payload` 为密文。

### POST /e2ee/blobs/push

```json
{ "group_id": null, "blobs": [ { "hash": "<64 hex>", "payload": "<密文>" } ] }
```

已存在的 hash 幂等跳过；响应 `{ "applied": n, "skipped": m }`。
超存储配额返回 `400 STORAGE_FULL`。

### POST /e2ee/blobs/query

```json
{ "group_id": null, "hashes": ["<64 hex>", "..."] }
```

响应 `{ "found": [...], "missing": [...] }`。

### POST /e2ee/blobs/get

同 query 入参；响应 `{ "blobs": [ { "hash": "...", "payload": "..." } ] }`。

### POST /e2ee/blobs/delete

同 query 入参；幂等删除，响应 `{ "deleted": n }`。

## 4a. pull 指纹快速路径（2026-10-29，server ≥1.8.0）

```http
POST /e2ee/pull/digest        # 需要 x-sync-token
{}                            # 可选 {"tables":["<token|白名单表>"]}
# 200 {"rows":180,"bytes":33660,"max_updated_at":"2026-10-29T..."}
```

- 指纹=**可见行**（本人私有行 + 所属组共享行，软删组排除）的数量、
  payload 字节合计、max(updated_at)——与 pull 同一可见性口径；
- 用途：客户端比对上次指纹，一致则跳过整轮全量 pull（省流量/时间）；
- 语义：内容变化必伴随 updated_at 前进（LWW），三元组足够判定"有无变化"；
- 旧 server（<1.8.0）无此路由 → 404，客户端回落全量 pull。

## 4b. 配对登录（2026-10-21）

已登录手机生成一次性码，Web/新设备换取**独立 device session token**；不复制、
不轮换原设备主 token：

```http
POST /account/pair/start        # 需要 x-sync-token（已登录手机）
{}
# 200 {"code":"8位数字","expires_at":"...","ttl_seconds":600}

POST /account/pair/claim        # 公开（新设备尚无 token）
{"code":"12345678"}
# 200 {"ok":true,"token":"...","user_id":"u_...","base_url":"https://..."}
# 400 PAIR_INVALID / PAIR_EXPIRED / INVALID_BODY
```

- 8 位数字，**10 分钟**有效、单次使用；新码会使旧码失效；
- 服务端只存 code/token 的 sha256；按真实客户端 IP 频控（1 秒冷却）；
- 扫码后**未完成登录**（会话未激活）可重扫同一码换发新 token；已完成登录
  的码拒绝重放；
- `device_sessions` token 与主 token 并行有效，账号注销时级联清理；
- Web 端配对码登录仍需输入主口令完成 E2EE adopt。

## 4c. 设备会话管理（2026-10-27）

配对产生的 device session 与主 token 并行；本人可查看/吊销自己的设备。
**「已登录设备」口径**：成功登录取数（首个业务请求）才算——未激活的扫码
挂单不进列表且 1 小时自清。

```http
GET /account/sessions            # 需要 x-sync-token
# 200 {"sessions":[{"id":"<tokenHash 前12位>","label":"...","created_at":"...",
#      "last_used_at":"...","user_agent":"...","ip":"...","current":true}]}
# 说明：读取时顺带清理 90 天未活跃会话与过期未激活挂单；当前会话自动激活。

DELETE /account/sessions/self    # 吊销当前设备（恢复出厂/退出登录前调用）
# 200 {"ok":true}；主 token/无会话行幂等返回 {"ok":false}

DELETE /account/sessions/:id     # 吊销指定设备（id=列表中的 12 位短标识）
# 200 {"ok":true}；id 非法 400 INVALID_ID；非本人/不存在 404（不泄露存在性）
# 语义=远程擦除：该 token 再请求返回 403 SESSION_REVOKED（客户端清空本机
# 数据），区别于普通 401（不清数据）。

POST /account/devices/adopt      # 旧版主 token 设备会话化（配对密钥接管后调用）
{"label":"phone"}
# 200 {"token":"...","label":"..."}；已是会话/管理员 {"token":null,"already":true}
```

## 5. 其他

注册、登录、家庭共享、应急包、云备份、管理台 API 不在本文范围；分别见
`服务端 ` 对应模块。客户端同步实现见
`app/lib/features/sync/`。
