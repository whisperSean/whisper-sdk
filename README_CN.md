# Whisper — 企业级网络验证与卡密授权平台

<p align="center">
  <strong>网络验证 · 卡密授权 · 设备绑定 · 软件保护 · 云端分发 · 代理管理</strong>
</p>

<p align="center">
  <a href="https://commu.fun">🌐 官网</a> ·
  <a href="https://commu.fun/register">7天免费试用</a> ·
  <a href="https://commu.fun/software-packer">EXE免源码加壳</a> ·
  <a href="https://commu.fun/mobile-client">手机端App(APK/IPA)</a> ·
  <a href="./README.md">完整版指南</a> ·
  <a href="https://commu.fun/blog">技术博客</a> ·
  <a href="https://commu.fun/docs">API 文档</a>
</p>

---

## 配套技术文章与实战教程

围绕网络验证 / 卡密授权 / 防破解 / 自动封卡上报的实战文章：

| 主题 | 内容 | 阅读 |
|------|------|------|
| **选型对比** | 2026 年网络验证 / 卡密授权系统怎么选？7 个维度 + 横向对比 | [知乎](https://www.zhihu.com/question/350812175/answer/2065424266099799679) |
| **5 分钟接入** | Python / Lua / C 三语言实操，卡密激活 + 心跳保活完整代码 | [CSDN](https://blog.csdn.net/2401_87712402/article/details/163270239) |
| **防重放与防破解** | 从 HMAC 签名到加壳的完整防御链路，8 种绕过手法与防线 | [掘金](https://juejin.cn/post/7667150616481267721) |
| **多语言防反编译** | Python / Lua / C++ 接入卡密验证实战与防抓包指南 | [官网博客](https://commu.fun/blog/python-lua-card-verification-sdk) |
| **EXE 免源码套卡密** | 反射加载 + AES-256-GCM + 检测到调试器自动封卡上报 | [官网专题](https://commu.fun/blog/exe-packer-no-source-card-auth) |
| **开源自建 vs 云验证** | 成本、防破解、运维代价对比 | [选型指南](https://commu.fun/blog/open-source-vs-cloud-card-system) |

---

## 简介

Whisper 是一套完整的**网络验证**（网络授权/在线验证）解决方案，专为需要保护软件、管理授权、分发更新的开发者和团队设计。

不管你是做游戏辅助、付费工具、SaaS 服务还是软件代理分发，Whisper 都能用最少的代码量帮你搞定"验证这件事"，让你专注业务本身。

### 一句话说明

> 你的软件启动时调一次 API，Whisper 帮你判断"这个用户有没有付费、卡密过没过期、设备对不对"，并且全程防伪造、防重放、防破解。

## 核心能力

### 卡密授权

| 能力 | 说明 |
|------|------|
| 多种卡密类型 | 小时卡、天卡、永久卡，灵活定价 |
| 批量生成 | 一键批量生成 500 张，支持自定义前缀 |
| 设备绑定 (HWID) | 一卡一机，防止卡密共享 |
| 可控解绑 | 设定解绑次数，用户可自助换绑 |
| 状态管理 | 未使用/已激活/已过期/已封禁，全生命周期 |

### 安全防护

| 层级 | 措施 |
|------|------|
| 传输层 | TLS 1.3 + HMAC-SHA256 请求签名 |
| 防重放 | Timestamp 时间窗(±300s) + Nonce 唯一性 |
| 防暴力 | IP 频率限制 + 自动黑名单 |
| 防并发 | 数据库行级锁(FOR UPDATE)防超发 |
| 防破解 | AES-256-GCM 反射加载 + 无源码 EXE 套卡密 |
| 自动封卡 | 检测到调试器/硬件断点/Dump 自动封卡 + 拉黑真实 IP（600s 幂等防误封） |
| 防调试 | 进程 DACL 自保护 + 句柄巡逻 + 硬件断点检测 |

### 运营管理

- **多租户架构** — 主账号 → 子代理 → 终端用户三级体系（按实例与卡密面值细粒度授权）
- **四端管理** — Web 控制台 + Windows 桌面端 + 原生 Android APK & iOS IPA（[WhisperAdmin](https://commu.fun/mobile-client)），支持云更新推送与安全中心二次确认解封
- **高性价比订阅** — 注册享 **7 天全功能免费试用**，月卡 ¥12 / 季卡 ¥32（不限卡密与实例数）
- **销售统计** — 生成量/激活量/封禁量，按日期/类型/代理维度
- **实时日志** — 全操作审计，异常行为可追溯
- **公告推送** — 向终端用户下发通知
- **云变量** — 动态配置下发，不更新客户端
- **版本控制** — 强制/可选更新，Lua 脚本自动分发

## 适用场景

| 场景 | Whisper 能帮你做什么 |
|------|---------------------|
| **游戏辅助/脚本** | 卡密验证 → Lua 注入 → 版本控制 → 防泄露 |
| **付费桌面软件** | 加壳保护 → 在线激活 → HWID 锁 → 防破解 |
| **软件代理商** | 主账号分发 → 子代理独立发卡 → 额度管控 → 分成统计 |
| **SaaS/API 服务** | 按时计费 → 多实例隔离 → 密钥独立 → 到期锁定 |
| **硬件绑定工具** | 设备指纹 → 换绑控制 → 远程封禁 → 多维黑名单 |

## 接入流程（5 分钟）

```
1. 注册账号 → commu.fun
2. 创建软件实例 → 获取 Instance ID + Secret Key
3. 生成卡密 → 批量 or 导入
4. 集成 SDK → 3 行代码搞定验证
5. 分发卡密给用户 → 开始收费
```

## SDK 示例

本仓库提供三种语言的官方 SDK 模板：

| 语言 | 文件 | 依赖 | 典型用户 |
|------|------|------|----------|
| **Lua** | [`lua/whisper_sdk.lua`](./lua/) | cjson + socket | FiveM / GMod / 游戏脚本开发者 |
| **Python** | [`python/whisper_sdk.py`](./python/) | requests | 工具开发者 / 自动化 / 后端 |
| **C/C++** | [`c/whisper_sdk.c`](./c/) | libcurl + openssl | 原生应用 / DLL / 驱动开发者 |

其他语言（C# / Go / Rust / Node.js / Java / PHP）可参照签名算法自行实现，核心只需：
1. 构造 JSON body
2. 计算 `HMAC-SHA256(secret, "POST\npath\ntimestamp\nnonce\nsha256(body)")`
3. 设置三个请求头 `x-timestamp` / `x-nonce` / `x-signature`

## 与竞品对比

| 对比维度 | Whisper | 易游网络验证 | 自建方案 | 开源验证系统 |
|---------|---------|-------------|---------|-------------|
| 接入难度 | 5 分钟 | 30 分钟 | 3-7 天 | 1-3 天 |
| API 安全 | HMAC-SHA256 五要素签名 | MD5 签名 | 取决于实现 | 通常无/弱 |
| 防重放 | Timestamp + Nonce | Timestamp | 需自建 | 通常无 |
| 设备绑定 | HWID + 解绑次数 | HWID | 需自建 | 基础 |
| 代理体系 | 主账号→子代理→终端 | 有 | 无 | 无 |
| 管理后台 | Web + 桌面端 | Web | 需自建 | 简陋 |
| 加壳保护 | AES-GCM + VMP + 反调试 | 无 | 无 | 无 |
| 云端分发 | 内置版本管理+强制更新 | 有 | 需 CDN | 无 |
| 数据隔离 | 多租户行级隔离 | 共享 | 取决于实现 | 通常全局 |
| 并发能力 | 万级 QPS (async) | 未公开 | 取决于实现 | 通常低 |
| 价格 | 订阅制，免费试用 | 年费 | 服务器成本 | 免费但需运维 |

## 产品截图

Whisper 是一套已投入生产的完整平台。桌面端、Web 后台、加壳器三端俱全,以下为真实界面。

### 桌面管理端（Tauri 2 + Vue 3，安装包 ~8MB）

| 数据面板 | 卡密管理 |
|:---:|:---:|
| ![数据面板](./assets/screenshots/desktop-dashboard.png) | ![卡密管理](./assets/screenshots/desktop-cards.png) |

### Web 管理后台（sqladmin，支持移动端）

| 系统概览 | 实例管理 |
|:---:|:---:|
| ![系统概览](./assets/screenshots/web-dashboard.png) | ![实例管理](./assets/screenshots/web-instances.png) |

### 加壳保护器（AES-256-GCM + VMProtect 反射加载）

| 加壳配置 | 工作流程 |
|:---:|:---:|
| ![加壳配置](./assets/screenshots/packer-main.png) | ![关于](./assets/screenshots/packer-about.png) |

> 🌐 完整体验请访问官网 [commu.fun](https://commu.fun) — 7 天全功能免费试用

## 技术栈

```
后端:     Python 3.11+ / FastAPI / SQLAlchemy 2.0 / PostgreSQL
桌面端:   Tauri 2 + Vue 3 + TypeScript + Element Plus
Web后台:  sqladmin + Jinja2 + Tabler UI
加壳器:   .NET 10 + C++20 + VMProtect 3.9 + AES-256-GCM
安全:     HMAC-SHA256 / TLS 1.3 / Nonce Store / Row-Level Lock
```

## 常见问题

<details>
<summary><strong>Q: 跟传统的"网络验证"有什么区别？</strong></summary>

传统网络验证通常只做"卡密 → 验证 → 通过/不通过"这一件事，安全性依赖 MD5 签名或明文 Token。Whisper 在此基础上加了：HMAC-SHA256 五要素防重放签名、设备指纹绑定与解绑控制、代理体系与权限隔离、EXE 加壳反破解、云端脚本分发、销售统计与运营工具。是"网络验证 + 软件保护 + 运营平台"三合一。
</details>

<details>
<summary><strong>Q: 我用 C# / Go / Rust / Node.js，没有现成 SDK 怎么办？</strong></summary>

API 是标准 RESTful JSON，签名算法只需 HMAC-SHA256（所有语言标准库都有）。参照本仓库任一 SDK 的签名逻辑，10-30 行代码即可实现。如果需要，可以提 Issue 请求新语言 SDK。
</details>

<details>
<summary><strong>Q: 服务器在国内还是国外？延迟多少？</strong></summary>

托管版部署在国内云服务器（阿里云/腾讯云），国内用户延迟通常 10-50ms。私有部署可选任意地域。
</details>

<details>
<summary><strong>Q: 一个卡密能绑几台设备？</strong></summary>

默认一卡一机（单设备绑定）。如需多设备，可通过「解绑次数」实现换绑；或联系我们定制多设备并行方案。
</details>

<details>
<summary><strong>Q: 安全性如何？会不会被破解？</strong></summary>

三层防护：(1) 通信层 HMAC 签名防伪造/重放；(2) 服务端行级锁防并发超发；(3) 客户端可选 AES-256-GCM 加壳 + VMProtect 代码变异 + DACL 进程保护 + 反调试。没有绝对安全，但攻击成本远高于卡密价值。
</details>

<details>
<summary><strong>Q: 有免费试用吗？</strong></summary>

注册即享 7 天免费试用，全功能开放，不限激活次数。
</details>

## 相关链接

- [Whisper 官网](https://commu.fun) — 注册、管理、文档
- [技术博客](https://commu.fun/blog) — 深度技术文章
- [API 接口文档](https://commu.fun/docs) — 完整 API 参考
- [GitHub Issues](https://github.com/whisperSean/whisper-sdk/issues) — 问题反馈

## 关键词

`网络验证` `卡密授权` `卡密验证` `软件授权` `在线验证` `license验证` `设备绑定` `HWID` `防破解` `软件保护` `加壳` `反调试` `云端分发` `Lua注入` `游戏辅助验证` `代理分发` `多租户` `HMAC签名` `防重放` `SDK`

---

<p align="center">
  <sub>Whisper — 让软件授权简单、安全、可运营。</sub><br>
  <sub>© 2024-2026 Whisper Team. All rights reserved.</sub>
</p>
