# Security Model — Whisper 安全架构

## 设计原则

Whisper 的安全模型围绕一个核心假设：**客户端不可信**。所有安全保障都在服务端实现，客户端的任何数据都经过服务端验证。

## 通信安全 (Transport Security)

### HMAC-SHA256 v2 签名协议

每个需要鉴权的 API 请求都必须携带签名，签名材料包含五个要素：

```
签名 = HMAC-SHA256(
    key  = instance_secret_key,
    msg  = "HTTP_METHOD\n请求路径\n时间戳\n随机数\nSHA256(请求体)"
)
```

**为什么是五要素？**

| 要素 | 防御目标 |
|------|---------|
| HTTP_METHOD | 防止 GET/POST 方法混淆攻击 |
| 请求路径 | 防止跨端点重放（/activate 的签名不能用于 /heartbeat） |
| 时间戳 | 限定签名有效窗口(±300秒)，过期自动失效 |
| 随机数 (Nonce) | 同一时间窗内的请求不可重复，彻底杜绝重放 |
| SHA256(请求体) | 防止中间人篡改请求参数（如修改 card_secret 或 hwid） |

### 防重放机制

- **时间窗口**: 服务端只接受 ±300 秒内的请求，超出直接拒绝
- **Nonce 存储**: 内存级 Nonce Store，记录已使用的 (instance_id, nonce) 对
- **自动过期**: Nonce 条目在时间窗口过后自动清理，内存占用可控
- **多 Worker 注意**: 单进程模式下 Nonce Store 完全有效；多进程部署建议用 Redis 共享

### TLS 加密

所有通信强制 HTTPS (TLS 1.3)，防止中间人嗅探签名材料。

## 服务端安全

### 并发控制

```sql
-- 发卡时锁住主账号行，串行化同一账号的并发发卡
SELECT daily_card_limit FROM admin_users WHERE id = :owner_id FOR UPDATE;
-- 再 COUNT + INSERT，保证不超日限
```

**为什么用行级锁而不是乐观锁？**
- 乐观锁（version 字段 + 重试）在高并发下重试风暴
- 行级锁只锁当前主账号，不同账号完全并行
- SQLite 开发环境下自动退化为表级锁（兼容不报错）

### 权限隔离 (Multi-Tenancy)

```
超级管理员
  └── 主账号 A (租户)
       ├── 软件实例 1 (独立 secret_key)
       │    └── 卡密 1..N
       ├── 软件实例 2
       └── 子代理 a, b, c
            └── 发卡/管理权限受控
```

- 每个查询都带 `WHERE software.owner_id = :owner_id`，越权查询不可能
- 子代理只能操作被授权的卡密类型和功能
- 敏感凭据（secret_key / encrypt_key）对子代理不可见

### 黑名单体系

三维封禁，互不干扰：
1. **IP 黑名单** — 全局 + 租户级
2. **HWID 黑名单** — 全局 + 租户级
3. **设备指纹黑名单** — 租户级，支持过期时间

### 频率限制

- 全局: 120 req/min per IP
- 激活接口: 60 req/min per IP
- 发卡接口: 每日上限（按主账号聚合，可配置）
- 验证码: 每邮箱 60 秒冷却

## 客户端保护 (加壳器)

### 加密层级

| 层 | 算法 | 用途 |
|------|------|------|
| 整体加密 | AES-256-GCM | 保护 PE 整体，防静态分析 |
| 分页解密 | AES-128-CTR | 运行时按需解密代码页，降低内存暴露面 |
| 密钥派生 | HKDF-SHA256 | 从主密钥派生分页密钥，每页不同 |

### 反调试措施

| 措施 | 原理 |
|------|------|
| DACL 自保护 | 修改进程安全描述符，拒绝外部 VM_READ/TERMINATE |
| 硬件断点自修 | 300ms 巡逻扫描 Dr0-Dr3，发现非零自动清除 |
| API 快照检测 | 启动时记录关键 API 前 32 字节，运行时对比检测 late-hook |
| Process Mitigation | BinarySignature + ExtensionPoint (兼容反射加载) |
| 代码变异 | VMProtect Mutation 混淆控制流 |

## 密码安全

### 传输

```
前端: plaintext → RSA-OAEP 加密 → password_enc + rsa_key_id
后端: RSA 私钥解密 → bcrypt($2b$12$) 哈希 → 存储
```

### 存储

- bcrypt cost factor 12（单次哈希约 250ms，暴力不可行）
- 数据库永远不存明文密码
- RSA 密钥对定期轮换

## 审计与可观测

所有关键操作写入 EventLog：
- 卡密激活/封禁/解绑
- 子代理创建/删除/权限变更
- 管理员登录/密码重置
- 发卡限额触发

日志包含：操作者 ID、目标资源、IP、时间戳、变更前后值。

## 漏洞响应

发现安全问题请通过 [GitHub Issues](https://github.com/whisper-auth/sdk-examples/issues) 提交（标记为 Security），我们承诺 48 小时内响应。
