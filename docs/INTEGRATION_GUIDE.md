# Integration Guide — 集成指南

本文档帮助你快速将 Whisper 卡密验证集成到你的项目中，无论使用什么编程语言。

## 集成步骤总览

```
┌─────────────────────────────────────────────────────────┐
│  1. 获取凭据 (Instance ID + Secret Key)                  │
│  2. 实现签名算法 (HMAC-SHA256)                           │
│  3. 调用激活接口 (/api/v1/activate)                      │
│  4. 处理响应 (成功 → 运行 / 失败 → 提示用户)             │
│  5. 启动心跳循环 (每 5 分钟 /api/v1/heartbeat)           │
└─────────────────────────────────────────────────────────┘
```

## 第一步：获取凭据

1. 登录 [commu.fun](https://commu.fun)
2. 导航到「软件管理」
3. 创建或选择一个软件实例
4. 复制以下信息：
   - **Instance ID** — 实例唯一标识（如 `whisper_abc123`）
   - **Secret Key** — 64 字符十六进制密钥（如 `a1b2c3...`）

> ⚠️ Secret Key 是你的核心凭据，绝不要硬编码在可被反编译的客户端中。推荐做法：编译时加密嵌入，运行时解密使用。

## 第二步：实现签名算法

### 签名伪代码（适用于任何语言）

```
function sign_request(secret_key, method, path, body):
    timestamp = current_unix_timestamp_seconds()
    nonce = random_hex_string(32)         # 至少 12 字符
    body_hash = sha256_hex(body)          # 请求体的 SHA-256 哈希
    
    message = method + "\n"               # "POST"
            + path + "\n"                 # "/api/v1/activate"
            + timestamp + "\n"            # "1720000000"
            + nonce + "\n"                # "a1b2c3d4..."
            + body_hash                   # "e3b0c442..."
    
    signature = hmac_sha256_hex(secret_key, message)
    
    return {
        "x-timestamp": timestamp,
        "x-nonce": nonce,
        "x-signature": signature
    }
```

### 各语言实现参考

<details>
<summary><strong>Python</strong></summary>

```python
import hashlib, hmac, time, uuid

def sign_request(secret_key, method, path, body_bytes):
    timestamp = str(int(time.time()))
    nonce = uuid.uuid4().hex
    body_hash = hashlib.sha256(body_bytes).hexdigest()
    message = f"{method.upper()}\n{path}\n{timestamp}\n{nonce}\n{body_hash}"
    signature = hmac.new(secret_key.encode(), message.encode(), hashlib.sha256).hexdigest()
    return {"x-timestamp": timestamp, "x-nonce": nonce, "x-signature": signature}
```
</details>

<details>
<summary><strong>C# (.NET)</strong></summary>

```csharp
using System.Security.Cryptography;
using System.Text;

static Dictionary<string, string> SignRequest(string secretKey, string method, string path, byte[] body) {
    var timestamp = DateTimeOffset.UtcNow.ToUnixTimeSeconds().ToString();
    var nonce = Guid.NewGuid().ToString("N");
    var bodyHash = Convert.ToHexString(SHA256.HashData(body)).ToLower();
    var message = $"{method.ToUpper()}\n{path}\n{timestamp}\n{nonce}\n{bodyHash}";
    using var hmac = new HMACSHA256(Encoding.UTF8.GetBytes(secretKey));
    var sig = Convert.ToHexString(hmac.ComputeHash(Encoding.UTF8.GetBytes(message))).ToLower();
    return new() { ["x-timestamp"] = timestamp, ["x-nonce"] = nonce, ["x-signature"] = sig };
}
```
</details>

<details>
<summary><strong>Go</strong></summary>

```go
import (
    "crypto/hmac"
    "crypto/sha256"
    "encoding/hex"
    "fmt"
    "time"
    "github.com/google/uuid"
)

func signRequest(secretKey, method, path string, body []byte) map[string]string {
    timestamp := fmt.Sprintf("%d", time.Now().Unix())
    nonce := uuid.New().String()
    bodyHashBytes := sha256.Sum256(body)
    bodyHash := hex.EncodeToString(bodyHashBytes[:])
    message := fmt.Sprintf("%s\n%s\n%s\n%s\n%s", method, path, timestamp, nonce, bodyHash)
    mac := hmac.New(sha256.New, []byte(secretKey))
    mac.Write([]byte(message))
    sig := hex.EncodeToString(mac.Sum(nil))
    return map[string]string{"x-timestamp": timestamp, "x-nonce": nonce, "x-signature": sig}
}
```
</details>

<details>
<summary><strong>Node.js</strong></summary>

```javascript
const crypto = require('crypto');
const { v4: uuidv4 } = require('uuid');

function signRequest(secretKey, method, path, bodyBuffer) {
    const timestamp = Math.floor(Date.now() / 1000).toString();
    const nonce = uuidv4().replace(/-/g, '');
    const bodyHash = crypto.createHash('sha256').update(bodyBuffer).digest('hex');
    const message = [method.toUpperCase(), path, timestamp, nonce, bodyHash].join('\n');
    const signature = crypto.createHmac('sha256', secretKey).update(message).digest('hex');
    return { 'x-timestamp': timestamp, 'x-nonce': nonce, 'x-signature': signature };
}
```
</details>

<details>
<summary><strong>Rust</strong></summary>

```rust
use hmac::{Hmac, Mac};
use sha2::{Sha256, Digest};
use uuid::Uuid;
use std::time::{SystemTime, UNIX_EPOCH};

fn sign_request(secret_key: &str, method: &str, path: &str, body: &[u8]) -> [(&'static str, String); 3] {
    let timestamp = SystemTime::now().duration_since(UNIX_EPOCH).unwrap().as_secs().to_string();
    let nonce = Uuid::new_v4().to_string().replace("-", "");
    let body_hash = hex::encode(Sha256::digest(body));
    let message = format!("{}\n{}\n{}\n{}\n{}", method.to_uppercase(), path, timestamp, nonce, body_hash);
    let mut mac = Hmac::<Sha256>::new_from_slice(secret_key.as_bytes()).unwrap();
    mac.update(message.as_bytes());
    let signature = hex::encode(mac.finalize().into_bytes());
    [("x-timestamp", timestamp), ("x-nonce", nonce), ("x-signature", signature)]
}
```
</details>

<details>
<summary><strong>Java</strong></summary>

```java
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.security.MessageDigest;
import java.util.*;

public static Map<String, String> signRequest(String secretKey, String method, String path, byte[] body) throws Exception {
    String timestamp = String.valueOf(System.currentTimeMillis() / 1000);
    String nonce = UUID.randomUUID().toString().replace("-", "");
    String bodyHash = bytesToHex(MessageDigest.getInstance("SHA-256").digest(body));
    String message = String.join("\n", method.toUpperCase(), path, timestamp, nonce, bodyHash);
    Mac mac = Mac.getInstance("HmacSHA256");
    mac.init(new SecretKeySpec(secretKey.getBytes("UTF-8"), "HmacSHA256"));
    String signature = bytesToHex(mac.doFinal(message.getBytes("UTF-8")));
    return Map.of("x-timestamp", timestamp, "x-nonce", nonce, "x-signature", signature);
}
```
</details>

## 第三步：调用激活接口

```http
POST /api/v1/activate HTTP/1.1
Host: commu.fun
Content-Type: application/json
x-timestamp: 1720000000
x-nonce: a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6
x-signature: 7f8e9d0c1b2a3f4e5d6c7b8a9f0e1d2c3b4a5f6e7d8c9b0a1f2e3d4c5b6a7f8

{
    "card_secret": "VIP-ABCD1234EFGH5678IJKL",
    "instance_id": "whisper_abc123",
    "hwid": "a1b2c3d4e5f6g7h8"
}
```

### 成功响应 (code=0)

```json
{
    "code": 0,
    "data": {
        "lua_url": "https://commu.fun/scripts/signed-url...",
        "version": "2.1.0",
        "checksum": "sha256:abcdef...",
        "update_policy": "force"
    }
}
```

### 失败响应 (code≠0)

```json
{
    "code": 6,
    "msg": "Card is bound to another device"
}
```

## 第四步：处理响应

```
code == 0  → 授权通过，启动程序/加载脚本
code == 1  → 无效卡密 → 提示用户重新输入
code == 2  → 实例不匹配 → 检查 instance_id 配置
code == 4  → 已过期 → 引导用户续费购买新卡
code == 5  → 已封禁 → 提示联系客服
code == 6  → 设备冲突 → 提示解绑或联系客服
code == 403 → 签名错误 → 检查 secret_key 和系统时钟
code == 429 → 频率超限 → 降低请求频率，等待后重试
```

## 第五步：心跳保活

激活成功后，启动后台线程每 5 分钟发一次心跳：

```http
POST /api/v1/heartbeat HTTP/1.1
Content-Type: application/json

{"card_key": "VIP-ABCD1234EFGH5678IJKL", "hwid": "a1b2c3d4e5f6g7h8"}
```

心跳接口**无需签名**（轻量设计），返回 `{"code": 0}` 表示会话有效。

心跳的作用：
- 服务端据此判断用户是否在线
- 管理员可通过"最后活跃时间"判断卡密使用情况
- 若卡密被封禁/过期，心跳返回非零 code，客户端应终止运行

## 最佳实践

### 密钥保护

```
❌ 明文硬编码在源码里
❌ 写在配置文件里不加密
✅ 编译时 XOR/AES 加密，运行时解密
✅ 拆分存储在多处，运行时拼接
✅ 配合加壳器保护整个二进制
```

### 容错策略

```
# 推荐: 激活时严格，心跳时宽容
1. 激活失败 → 立即阻止运行
2. 心跳失败 → 累计失败次数
3. 连续 N 次心跳失败 (如 3 次 = 15 分钟) → 终止运行
4. 网络恢复后心跳成功 → 重置计数器
```

### 时钟同步

签名依赖时间戳，如果用户系统时间偏差超过 5 分钟会导致签名失败。建议：
- 激活前先用 NTP 校时
- 或者先请求一个无签名接口获取服务器时间，计算偏差补偿

### 多线程安全

- 激活接口只在启动时调用一次，无需考虑并发
- 心跳循环放在独立后台线程/协程
- SDK 实例本身是无状态的（每次请求独立生成 nonce），天然线程安全

## 调试排错

| 症状 | 排查方向 |
|------|---------|
| 403 Invalid signature | 检查 secret_key 是否正确；检查签名 message 拼接顺序；检查系统时钟 |
| 403 Timestamp out of range | 系统时间偏差 >5 分钟，校时 |
| 403 Replay detected | Nonce 重复，检查随机数生成是否真随机 |
| 403 IP is blacklisted | IP 被封，联系管理员解封或换 IP |
| 404 Software not found | instance_id 错误，检查后台配置 |
| 网络超时 | 检查 DNS 解析、防火墙规则、服务器是否在线 |

## 下一步

- [查看完整 API 文档](https://commu.fun/static/docs/)
- [下载 SDK 示例代码](../)
- [阅读安全模型详解](./SECURITY_MODEL.md)
- [访问技术博客](https://commu.fun/blog)
