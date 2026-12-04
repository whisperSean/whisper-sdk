# Whisper — 企业级卡密授权与软件保护平台

<p align="center">
  <strong>一站式网络验证 · 卡密授权 · 设备绑定 · 云端分发 · 反破解保护</strong>
</p>

<p align="center">
  <a href="https://commu.fun">官网</a> ·
  <a href="https://commu.fun/register">7天免费试用</a> ·
  <a href="https://commu.fun/docs">API 文档</a> ·
  <a href="https://commu.fun/software-packer">EXE免源码加壳器</a> ·
  <a href="https://commu.fun/mobile-client">手机管理端(APK/IPA)</a> ·
  <a href="https://commu.fun/blog">技术博客</a> ·
  <a href="#快速开始">快速开始</a>
</p>

---

## 配套技术文章与实战教程

围绕 **网络验证 / 卡密授权 / 软件防破解 / 自动封卡上报** 的实战文章（选型、接入、无源码加壳、防抓包一条线讲透）：

| 主题 | 内容 | 阅读 |
|------|------|------|
| **选型对比** | 网络验证 / 卡密授权系统怎么选？7 个维度 + 横向对比 | [知乎](https://www.zhihu.com/question/350812175/answer/2065424266099799679) |
| **5 分钟接入** | Python / Lua / C 三语言实操，卡密激活 + 心跳保活完整代码 | [CSDN](https://blog.csdn.net/2401_87712402/article/details/163270239) |
| **防重放与防破解** | 从 HMAC 签名到加壳的完整防御链路，8 种绕过手法与防线 | [掘金](https://juejin.cn/post/7667150616481267721) |
| **Python/Lua/C++ 接入与防反编译** | 防 PyInstaller 反编译、心跳保活与一机一码实战 | [官网博客](https://commu.fun/blog/python-lua-card-verification-sdk) |
| **EXE 免源码一键加卡密与反调试** | 不改源代码直接注入卡密弹窗 + 反射加载 + AES-GCM 防破解 | [官网专题](https://commu.fun/blog/exe-packer-no-source-card-auth) |
| **开源自建 vs 在线云验证平台** | 成本、防抓包安全、运维代价全维度客观对比 | [选型指南](https://commu.fun/blog/open-source-vs-cloud-card-system) |

---

## 什么是 Whisper

Whisper 是一个**面向独立开发者和软件团队**的网络验证与授权管理平台，提供从卡密生成、在线激活、设备绑定、心跳校验到云端脚本分发的完整闭环。

适用于：
- **游戏辅助** — Lua 脚本注入 + 版本控制 + 强制更新
- **付费桌面软件** — EXE/DLL 加壳保护 + 卡密验证 + 防多开
- **SaaS 工具** — 按时/按天/永久授权 + 多租户管理
- **硬件绑定软件** — HWID 设备锁 + 解绑次数控制
- **分发平台/代理体系** — 主账号 → 子代理 → 终端用户三级架构

## 为什么选择 Whisper

### 对比其他网络验证/卡密授权方案

| 特性 | Whisper | 传统自建方案 | 某些开源项目 |
|------|---------|-------------|-------------|
| **部署复杂度** | 注册即用，5 分钟接入 | 需自行搭建后端+数据库 | 需二次开发 |
| **API 安全** | HMAC-SHA256 签名 + 时间戳 + Nonce 防重放 | 多数只有明文 Token | 无签名或 MD5 |
| **设备绑定** | HWID 硬件指纹 + 可配置解绑次数 | 需自行实现 | 基础或无 |
| **卡密类型** | 小时卡/天卡/永久卡，灵活配置 | 需自定义 | 通常只有天卡 |
| **多租户/代理** | 主账号→子代理→终端，权限隔离 | 不支持 | 不支持 |
| **管理后台** | Web + Windows桌面端 + Android/iOS 原生App 四端互通 | 需自建 | 简陋或无 |
| **反破解与加壳** | AES-256-GCM 反射加载 + 无源码一键套卡密 + 反调试 | 无 | 无 |
| **自动封卡上报** | 检测到调试器/硬件断点/内存Dump 自动封卡+拉黑真实IP | 需手写且易误封 | 无 |
| **云端分发** | 自动版本管理 + 强制/可选更新 | 需自建 CDN | 无 |
| **订阅计费** | 7天全功能免费试用，月卡 ¥12 / 季卡 ¥32（不限卡密数） | 无 | 无 |
| **黑名单与解封** | IP + HWID + 全局设备指纹三维封禁，支持二次确认精准解封 | 通常只有 IP | IP 或无 |
| **并发能力** | 异步 FastAPI + PostgreSQL，万级 QPS | 取决于实现 | 通常低 |
| **SDK 支持** | Lua / Python / C 官方模板 | 无 | 单语言 |

### 核心优势

**安全性与端云联动自动封卡**
- HMAC-SHA256 v2 请求签名（method + path + timestamp + nonce + body_hash 五要素）
- Nonce 防重放 + ±300 秒时间窗口
- 卡密激活时 `SELECT ... FOR UPDATE` 行级锁，杜绝并发超发
- **端侧安全事件自动封卡上报**：当客户端/加壳 Stub 检测到调试器附加（`debugger_attached`）、硬件断点 `Dr0-Dr3`（`hardware_breakpoint`）、`0xCC` 软件断点（`int3_scan`）、内存 Dump（`dump_detected`）或代码篡改（`code_patched` / `vm_tamper`）时自动加密上报；服务端仅对 `critical` / `high` 高危事件自动执行 **封停涉事卡密 (`banned`) + 拉黑最右端真实 IP**，未知低危事件仅审计不误封，并内置 **600 秒幂等防刷窗口**与日志卡密脱敏。
- **Whisper Packer（免源码 EXE 加壳）**：`AES-256-GCM` 整体加密 + `AES-128-CTR` 分页解密 + 反射加载（内存执行不落地明文），配合 `DACL` 进程自保护拒绝外部 `VM_READ` / `VM_WRITE` 与句柄巡逻；即使不改原有代码也能直接注入原生卡密验证弹窗。

**灵活性**
- 卡密类型：小时卡（精确到小时）、天卡、永久卡
- 解绑策略：可配置解绑次数上限，支持用户自助换绑
- 多实例：一个账号可管理多个软件，各自独立密钥和配置
- 代理体系：子代理可独立发卡/管理，主账号统一看板
- 每日发卡上限：按主账号聚合，防止代理恶意超发

**易用性与四端协同**
- RESTful API，JSON 交互，任何语言 5 分钟接入；成品 EXE 也可直接用 [Whisper Packer](https://commu.fun/packer-download) 无源码套卡密弹窗
- 官方提供 Lua / Python / C 三套 SDK 模板
- **Windows 桌面客户端**（Whisper Desktop，Tauri 2 + Vue 3）+ **原生移动端 App**（[WhisperAdmin](https://commu.fun/mobile-client)：Kotlin Android APK & SwiftUI iOS IPA）+ **Web 后台**，四端实时同步
- 手机随时随地生成卡密、切换维护模式、查看 24 小时安全态势并二次确认解封 IP/卡密/自动封禁

**可运营**
- 销售统计：按日期/卡类型/子代理维度看生成量/激活量/封禁量
- 事件日志：全操作审计，谁在什么时间做了什么
- 公告系统：向终端用户推送通知
- 云变量：动态下发配置，无需更新客户端
- 维护模式：一键暂停验证，维护期间友好提示

## 架构概览

```
┌─────────────┐     HTTPS + HMAC-SHA256     ┌──────────────────┐
│  终端用户    │  ◄──────────────────────────► │  Whisper 后端    │
│  (你的软件)  │     卡密验证 / 心跳 / 分发    │  FastAPI + PgSQL │
└─────────────┘                              └──────────────────┘
                                                       ▲
                                                       │ REST API
                                              ┌────────┴────────┐
                                              │                  │
                                     ┌────────┴──┐      ┌───────┴───┐
                                     │ 桌面管理端 │      │ Web管理后台│
                                     │ Tauri+Vue │      │  sqladmin  │
                                     └───────────┘      └───────────┘
```

## 产品截图

Whisper 是一套已投入生产的完整平台，包含**桌面管理端**、**Web 管理后台**和**加壳保护器**三大组件。以下为真实运行界面。

### 桌面管理端（Tauri 2 + Vue 3）

原生桌面应用，安装包 ~8 MB，卡密全生命周期可视化管理。

| 数据面板 | 卡密管理 |
|:---:|:---:|
| ![数据面板](./assets/screenshots/desktop-dashboard.png) | ![卡密管理](./assets/screenshots/desktop-cards.png) |
| **实例管理** | **登录** |
| ![实例管理](./assets/screenshots/desktop-instances.png) | ![登录](./assets/screenshots/desktop-login.png) |

### Web 管理后台（sqladmin + Tabler UI）

浏览器端管理,支持移动端访问,与桌面端数据实时同步。

| 系统概览 | 卡密管理 |
|:---:|:---:|
| ![系统概览](./assets/screenshots/web-dashboard.png) | ![卡密管理](./assets/screenshots/web-cards.png) |
| **实例管理** | **登录（含人机验证）** |
| ![实例管理](./assets/screenshots/web-instances.png) | ![登录](./assets/screenshots/web-login.png) |

### 加壳保护器（Whisper Packer · .NET + C++ 反射 Stub）

AES-256-GCM 整体加密 + AES-128-CTR 分页解密 + VMProtect 代码变异 + 反调试自保护。

| 加壳配置 | 关于 / 工作流程 |
|:---:|:---:|
| ![加壳配置](./assets/screenshots/packer-main.png) | ![关于](./assets/screenshots/packer-about.png) |

### 官网

> 🌐 [commu.fun](https://commu.fun) — 注册即享 7 天全功能免费试用

![官网首页](./assets/screenshots/web-landing.png)

## 快速开始

### 1. 注册 & 创建软件实例

1. 访问 [commu.fun](https://commu.fun) 注册账号
2. 进入「软件管理」→ 创建软件实例
3. 记录 `Instance ID` 和 `Secret Key`

### 2. 生成卡密

在「卡密管理」中批量生成卡密，支持：
- 自定义前缀（如 `VIP-`、`TRIAL-`）
- 小时卡 / 天卡 / 永久卡
- 设置解绑次数上限
- 添加备注（如代理商名称）

### 3. 选择 SDK 接入

| 语言 | 目录 | 依赖 | 适用场景 |
|------|------|------|----------|
| **Lua** | [`lua/`](./lua/) | lua-cjson + luasocket + luasec | FiveM / Garry's Mod / 游戏脚本 |
| **Python** | [`python/`](./python/) | requests | 桌面工具 / 自动化脚本 / 后端服务 |
| **C** | [`c/`](./c/) | libcurl + openssl | 高性能原生应用 / DLL / 驱动 |

### 4. 集成示例（以 Python 为例）

```python
from whisper_sdk import WhisperClient, WhisperError

client = WhisperClient(
    base_url="https://commu.fun",
    instance_id="your-instance-id",
    secret_key="your-secret-key",
)

try:
    data = client.activate(card_secret="USER_CARD_KEY", hwid=get_hwid())
    print(f"授权成功，脚本版本: {data['version']}")
except WhisperError as e:
    if e.code == 6:
        print("该卡密已绑定其他设备")
    elif e.code == 4:
        print("卡密已过期，请续费")
```

## API 参考

### 激活/验证 — `POST /api/v1/activate`

**请求体：**
```json
{
  "card_secret": "ABCD1234EFGH5678IJKL9012",
  "instance_id": "your-instance-id",
  "hwid": "device-hardware-fingerprint"
}
```

**请求头（签名）：**
```
x-timestamp: 1720000000
x-nonce: a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4
x-signature: hmac_sha256_hex(secret_key, "POST\n/api/v1/activate\n1720000000\na1b2c3...\nsha256(body)")
```

**成功响应：**
```json
{
  "code": 0,
  "data": {
    "lua_url": "https://commu.fun/scripts/v2.1.0/main.lua?sign=...",
    "version": "2.1.0",
    "checksum": "sha256:abcdef...",
    "update_policy": "force"
  }
}
```

### 心跳保活 — `POST /api/v1/heartbeat`

```json
{ "card_key": "ABCD1234EFGH5678IJKL9012", "hwid": "optional" }
```

轻量端点，无需签名，建议每 5 分钟调用一次。服务端据此判断用户是否在线。

### 签名算法 (HMAC-SHA256 v2)

```
签名材料 = "METHOD\nPATH\nTIMESTAMP\nNONCE\nSHA256(BODY)"
签名结果 = HMAC-SHA256(secret_key, 签名材料)
```

五要素缺一不可，确保：
- **不可伪造** — 没有 secret_key 无法生成合法签名
- **不可篡改** — body hash 覆盖完整请求体
- **不可重放** — timestamp 限时 + nonce 不可重复
- **不可跨实例** — 签名与 instance_id 绑定

### 错误码一览

| Code | 含义 | 建议处理 |
|------|------|----------|
| 0 | 成功 | 正常使用 |
| 1 | 无效卡密 | 提示用户重新输入 |
| 2 | 卡密不属于该实例 | 检查 instance_id 配置 |
| 4 | 卡密已过期 | 引导用户续费 |
| 5 | 卡密已封禁 | 提示联系客服 |
| 6 | 卡密已绑定其他设备 | 引导解绑或联系客服 |
| 400 | 参数错误 | 检查请求体格式 |
| 403 | 签名无效/IP黑名单/重放检测 | 检查密钥和时钟同步 |
| 429 | 请求频率超限 | 降低调用频率 |

## 各 SDK 详细文档

### Lua SDK

> 📁 [`lua/whisper_sdk.lua`](./lua/whisper_sdk.lua)

**特点：**
- 纯 Lua 实现 SHA-256 / HMAC-SHA256,加密零外部依赖(无需 openssl CLI 或 luaossl)
- 模块加载时用标准测试向量自检,算法异常直接报错,不会静默产生错误签名
- 兼容 Lua 5.1 ~ 5.4 + LuaJIT,可运行在禁用 io.popen 的沙箱环境
- 适配游戏引擎环境（FiveM / GMod / Roblox 等）

**接口：**
```lua
local client = WhisperClient.new(base_url, instance_id, secret_key)
local data, code, msg = client:activate(card_secret, hwid)
local ok, code, msg = client:heartbeat(card_key, hwid)
```

**游戏引擎适配提示：**
- FiveM: 用 `PerformHttpRequest` 替代 `socket.http`
- Garry's Mod: 用 `HTTP({...})` 替代
- Roblox: 用 `HttpService:RequestAsync` 替代

### Python SDK

> 📁 [`python/whisper_sdk.py`](./python/whisper_sdk.py)

**特点：**
- 仅依赖 `requests`（pip install requests）
- 完整类型标注，IDE 友好
- 异常体系清晰（WhisperError 带 code + msg）

**接口：**
```python
client = WhisperClient(base_url, instance_id, secret_key, timeout=10.0)
data = client.activate(card_secret, hwid)      # 成功返回 dict, 失败抛 WhisperError
ok = client.heartbeat(card_key, hwid)          # 成功返回 True, 失败抛 WhisperError
```

### C SDK

> 📁 [`c/whisper_sdk.h`](./c/whisper_sdk.h) + [`c/whisper_sdk.c`](./c/whisper_sdk.c)

**特点：**
- 纯 C99，兼容 Windows (MSVC) / Linux (GCC/Clang) / macOS
- 依赖仅 libcurl + OpenSSL（系统常见库）
- 内置简易 JSON 解析，无需 cJSON 等第三方
- 可静态链接嵌入你的 EXE/DLL

**编译：**
```bash
# Linux / macOS
gcc -o example example.c whisper_sdk.c -lcurl -lssl -lcrypto

# Windows (MSVC)
cl example.c whisper_sdk.c /I"path/to/curl/include" /I"path/to/openssl/include" \
   libcurl.lib libssl.lib libcrypto.lib
```

**接口：**
```c
whisper_client_t client;
whisper_init(&client, base_url, instance_id, secret_key);

whisper_activate_result_t result;
int ret = whisper_activate(&client, card_secret, hwid, &result);

int hb = whisper_heartbeat(&client, card_key, hwid);
```

## 进阶用法

### 硬件指纹 (HWID) 最佳实践

推荐采集多维度信息生成稳定指纹：

```python
# Python 示例
import hashlib, subprocess, uuid

def get_hwid():
    factors = []
    # MAC 地址
    factors.append(str(uuid.getnode()))
    # 主板序列号 (Windows)
    try:
        r = subprocess.run(["wmic", "baseboard", "get", "serialnumber"],
                          capture_output=True, text=True)
        factors.append(r.stdout.strip())
    except: pass
    # CPU ID
    try:
        r = subprocess.run(["wmic", "cpu", "get", "processorid"],
                          capture_output=True, text=True)
        factors.append(r.stdout.strip())
    except: pass
    return hashlib.sha256("|".join(factors).encode()).hexdigest()[:32]
```

### 心跳保活策略

```python
import threading, time

def heartbeat_loop(client, card_key, hwid, interval=300):
    """后台线程定时心跳，异常时回调通知主程序"""
    def _loop():
        while True:
            time.sleep(interval)
            try:
                client.heartbeat(card_key, hwid)
            except WhisperError as e:
                if e.code == -1:  # 会话无效
                    on_session_expired()
                    break
    t = threading.Thread(target=_loop, daemon=True)
    t.start()
```

### 离线容错

```python
MAX_OFFLINE_SECONDS = 3600  # 允许离线 1 小时

last_success = time.time()

def check_with_grace():
    try:
        client.heartbeat(card_key, hwid)
        last_success = time.time()
    except:
        if time.time() - last_success > MAX_OFFLINE_SECONDS:
            shutdown_application()
        # 否则静默重试
```

## 常见问题 (FAQ)

### Q: 支持哪些编程语言？
A: 官方提供 Lua / Python / C 三套 SDK 模板。由于 API 是标准 RESTful + JSON，任何能发 HTTP 请求的语言都可以接入：C#、Go、Rust、Node.js、Java、PHP 等。签名算法仅需 HMAC-SHA256，所有主流语言都有标准库支持。

### Q: 卡密激活后换了电脑怎么办？
A: Whisper 支持配置「解绑次数」。用户可在允许次数内自助换绑设备。管理员也可在后台手动重置 HWID。

### Q: 服务器挂了用户会立刻掉线吗？
A: 心跳保活建议设 5 分钟间隔 + 1 小时离线容错。网络波动或服务器短暂维护不会影响已激活用户。

### Q: 如何防止卡密被暴力枚举？
A: 三重防护：(1) HMAC 签名——没有 secret_key 无法构造合法请求；(2) 单 IP 频率限制 60 次/分钟；(3) IP/HWID 黑名单自动封禁异常来源。

### Q: 支持多少并发？
A: 后端基于 FastAPI (异步) + PostgreSQL，单实例轻松支撑 5000+ QPS 卡密验证。部署多实例可线性扩展。

### Q: 怎么给没有源码的 EXE 软件加上卡密验证和防破解？
A: 直接使用订阅附带的 **[Whisper Packer 加壳器](https://commu.fun/software-packer)** 即可，无需改动一行源码。加壳后会自动为 EXE 注入原生「授权验证」卡密弹窗，底层叠加 `AES-256-GCM` + 反射加载（内存运行不落地明文）+ `DACL` 反附加自保护，并在检测到调试器或内存 Dump 时联动服务端自动封卡。

### Q: 有免费试用和定价吗？
A: 新用户注册即享 **7 天全功能免费试用**（不限卡密、不限软件数量，含桌面端/手机端/加壳器）。试用结束后按需订阅：**月卡 ¥12 / 季卡 ¥32**（折合约 ¥0.35/天），支持微信/支付宝/兑换码续费。

## 适用场景详解

### 游戏辅助 / Lua 脚本注入
- 卡密激活 → 下发加密 Lua 脚本 → 客户端解密执行
- 支持版本管理 + 强制更新，确保用户总是运行最新版
- 防止脚本泄露：URL 签名 + 时效 + 校验和

### 付费桌面软件
- EXE 加壳保护（AES-256-GCM + VMProtect 代码变异）
- 启动时在线验证卡密 + HWID 绑定
- 反调试 + 反 hook + 进程自保护

### 软件代理分发
- 主账号创建子代理，分配发卡/管理权限
- 每个子代理独立发卡，统一纳入主账号每日额度
- 销售统计按代理维度细分：生成量/激活量/封禁量

### API 服务授权
- 为你的 API 服务接入卡密验证层
- 按调用时长/次数计费
- 支持多个软件实例独立密钥，租户隔离

## 部署方式

Whisper 提供**托管版**（注册即用）和**私有部署**两种模式：

| 模式 | 适合 | 说明 |
|------|------|------|
| **托管版** | 大多数用户 | 注册 [commu.fun](https://commu.fun) 即可使用，无需服务器 |
| **私有部署** | 大客户/合规要求 | 联系我们获取私有部署方案 |

## 技术栈

- **后端**: Python 3.11+ / FastAPI / SQLAlchemy 2.0 / PostgreSQL / Redis (可选)
- **桌面管理端**: Tauri 2 + Vue 3 + TypeScript + Element Plus
- **Web 管理后台**: sqladmin + Jinja2 + Tabler UI
- **加壳器**: .NET 10 + C++20 + VMProtect 3.9 + AES-256-GCM
- **协议安全**: HMAC-SHA256 / TLS 1.3 / Nonce 防重放 / 行级锁防并发

## 更新日志

- **v5.7** — 子代理权限体系、卡类型授权、每日发卡上限可配置
- **v5.6** — 销售统计（按日期/类型/代理维度）、批量操作优化
- **v5.5** — 设备指纹黑名单、登录风控、RSA 密码传输
- **v5.4** — 云变量/公告系统、Lua 脚本版本管理
- **v5.3** — 加壳器 AES-GCM 加密 + 反射加载架构

## License

SDK 示例代码基于 MIT 协议，自由使用、修改、分发。

## 联系我们

- **官网**: [commu.fun](https://commu.fun)
- **技术文档**: [commu.fun/docs](https://commu.fun/docs)
- **技术博客**: [commu.fun/blog](https://commu.fun/blog)
- **问题反馈**: [GitHub Issues](https://github.com/whisperSean/whisper-sdk/issues)

---

<p align="center">
  <sub>Whisper — 让软件授权简单、安全、可运营</sub>
</p>
