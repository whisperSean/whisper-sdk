"""
Whisper SDK — Python 使用示例
"""

from whisper_sdk import WhisperClient, WhisperError


def get_hwid() -> str:
    """获取本机硬件指纹(示例：使用 MAC 地址哈希)"""
    import hashlib
    import uuid
    mac = uuid.getnode()
    return hashlib.md5(str(mac).encode()).hexdigest()


def main():
    # ── 配置 ──────────────────────────────────────────────
    BASE_URL = "https://commu.fun"          # 你的 Whisper 服务器地址
    INSTANCE_ID = "your-instance-id"        # 软件实例 ID (后台创建软件时生成)
    SECRET_KEY = "your-secret-key"          # 实例密钥 (后台软件管理页获取)
    CARD_KEY = "ABCD1234EFGH5678IJKL9012"   # 用户输入的卡密

    # ── 初始化 ─────────────────────────────────────────────
    client = WhisperClient(BASE_URL, INSTANCE_ID, SECRET_KEY)
    hwid = get_hwid()

    # ── 激活 ──────────────────────────────────────────────
    try:
        data = client.activate(CARD_KEY, hwid)
        print(f"激活成功!")
        print(f"  Lua 脚本地址: {data.get('lua_url')}")
        print(f"  版本: {data.get('version')}")
        print(f"  校验和: {data.get('checksum')}")
        print(f"  更新策略: {data.get('update_policy')}")
    except WhisperError as e:
        print(f"激活失败: {e.msg} (错误码: {e.code})")
        # 错误码说明:
        #   1 = 无效卡密
        #   2 = 卡密不属于该实例
        #   4 = 卡密已过期
        #   5 = 卡密已封禁
        #   6 = 卡密已绑定其他设备
        return

    # ── 心跳保活 (建议每 5 分钟调用一次) ──────────────────
    import time
    while True:
        time.sleep(300)
        try:
            client.heartbeat(CARD_KEY, hwid)
            print("心跳 OK")
        except WhisperError as e:
            print(f"心跳失败: {e.msg}")
            break


if __name__ == "__main__":
    main()
