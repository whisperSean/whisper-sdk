--[[
    Whisper SDK — Lua 使用示例
]]

local WhisperClient = require("whisper_sdk")

-- ── 配置 ──────────────────────────────────────────────
local BASE_URL    = "https://commu.fun"
local INSTANCE_ID = "your-instance-id"       -- 后台软件管理页获取
local SECRET_KEY  = "your-secret-key"        -- 实例密钥
local CARD_KEY    = "ABCD1234EFGH5678IJKL9012"

-- ── 获取硬件指纹 (示例) ──────────────────────────────────
local function get_hwid()
    -- 方案一: 读取网卡 MAC
    local handle = io.popen("cat /sys/class/net/eth0/address 2>/dev/null || ipconfig /all 2>nul")
    local raw = handle:read("*a") or ""
    handle:close()
    -- 简单哈希
    local hash = 0
    for i = 1, #raw do
        hash = (hash * 31 + raw:byte(i)) % 0xFFFFFFFF
    end
    return string.format("%08x%08x%08x%08x", hash, hash ~ 0xDEADBEEF, hash ~ 0xCAFEBABE, hash ~ 0x12345678)
end

-- ── 主流程 ───────────────────────────────────────────────
local function main()
    local client = WhisperClient.new(BASE_URL, INSTANCE_ID, SECRET_KEY)
    local hwid = get_hwid()

    -- 激活
    local data, code, msg = client:activate(CARD_KEY, hwid)
    if code ~= 0 then
        print(string.format("[ERROR] 激活失败: %s (code=%d)", msg, code))
        -- 错误码说明:
        --   1 = 无效卡密
        --   2 = 卡密不属于该实例
        --   4 = 卡密已过期
        --   5 = 卡密已封禁
        --   6 = 卡密已绑定其他设备
        return
    end

    print("[OK] 激活成功!")
    print("  Lua 脚本: " .. tostring(data.lua_url))
    print("  版本: " .. tostring(data.version))
    print("  校验和: " .. tostring(data.checksum))
    print("  更新策略: " .. tostring(data.update_policy))

    -- 心跳循环 (每 5 分钟)
    while true do
        os.execute("sleep 300")  -- Windows: os.execute("timeout /t 300 >nul")
        local ok, hcode, hmsg = client:heartbeat(CARD_KEY, hwid)
        if ok then
            print("[HEARTBEAT] OK")
        else
            print(string.format("[HEARTBEAT] 失败: %s (code=%d)", hmsg, hcode))
            break
        end
    end
end

main()
