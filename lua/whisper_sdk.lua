--[[
    Whisper SDK — Lua 客户端
    支持卡密激活 / 心跳保活，HMAC-SHA256 v2 签名防重放。

    依赖:
      - lua-cjson (JSON 编解码)
      - luasec + luasocket (HTTPS 请求)

    加密(SHA-256 / HMAC-SHA256)为纯 Lua 实现，零外部依赖，
    兼容 Lua 5.1~5.4 + LuaJIT，且可运行在禁用 io.popen 的沙箱
    (如 FiveM / Garry's Mod)。模块加载时会用标准测试向量自检，
    算法异常会直接报错，不会静默产生错误签名。

    如果运行在游戏引擎环境中，请替换 HTTP 调用为引擎提供的 API,
    crypto 部分可直接复用下面的纯 Lua 实现。
]]

local cjson = require("cjson")
local http = require("socket.http")
local ltn12 = require("ltn12")

-- ─── 纯 Lua SHA-256 / HMAC-SHA256 ──────────────────────────
-- 32 位无符号运算全部用算术模拟，值恒在 [0, 2^32)，
-- 天然无符号,规避各 Lua 版本位运算库的有符号差异。

local MOD = 4294967296  -- 2^32

local function band(a, b)
    local r, m = 0, 1
    for _ = 1, 32 do
        local x, y = a % 2, b % 2
        if x == 1 and y == 1 then r = r + m end
        a = (a - x) / 2; b = (b - y) / 2; m = m * 2
    end
    return r
end

local function bxor(a, b)
    local r, m = 0, 1
    for _ = 1, 32 do
        local x, y = a % 2, b % 2
        if x ~= y then r = r + m end
        a = (a - x) / 2; b = (b - y) / 2; m = m * 2
    end
    return r
end

local function bnot(a) return 4294967295 - a end

local function rshift(a, n) return math.floor(a / (2 ^ n)) end

local function lshift(a, n) return (a * (2 ^ n)) % MOD end

local function rrotate(a, n) return (rshift(a, n) + lshift(a, 32 - n)) % MOD end

local K = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}

local function be32(n)
    return string.char(
        math.floor(n / 16777216) % 256,
        math.floor(n / 65536) % 256,
        math.floor(n / 256) % 256,
        n % 256)
end

-- 返回 32 字节的原始摘要
local function sha256_bytes(msg)
    local H = {
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    }
    local len = #msg
    msg = msg .. "\128"
    while (#msg % 64) ~= 56 do msg = msg .. "\0" end
    local bitlen = len * 8
    msg = msg .. be32(math.floor(bitlen / MOD)) .. be32(bitlen % MOD)

    for chunk = 1, #msg, 64 do
        local w = {}
        for i = 0, 15 do
            local a, b, c, d = string.byte(msg, chunk + i * 4, chunk + i * 4 + 3)
            w[i] = ((a * 256 + b) * 256 + c) * 256 + d
        end
        for i = 16, 63 do
            local x, y = w[i - 15], w[i - 2]
            local s0 = bxor(bxor(rrotate(x, 7), rrotate(x, 18)), rshift(x, 3))
            local s1 = bxor(bxor(rrotate(y, 17), rrotate(y, 19)), rshift(y, 10))
            w[i] = (w[i - 16] + s0 + w[i - 7] + s1) % MOD
        end
        local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
        for i = 0, 63 do
            local S1 = bxor(bxor(rrotate(e, 6), rrotate(e, 11)), rrotate(e, 25))
            local ch = bxor(band(e, f), band(bnot(e), g))
            local temp1 = (h + S1 + ch + K[i + 1] + w[i]) % MOD
            local S0 = bxor(bxor(rrotate(a, 2), rrotate(a, 13)), rrotate(a, 22))
            local maj = bxor(bxor(band(a, b), band(a, c)), band(b, c))
            local temp2 = (S0 + maj) % MOD
            h = g; g = f; f = e; e = (d + temp1) % MOD
            d = c; c = b; b = a; a = (temp1 + temp2) % MOD
        end
        H[1] = (H[1] + a) % MOD; H[2] = (H[2] + b) % MOD
        H[3] = (H[3] + c) % MOD; H[4] = (H[4] + d) % MOD
        H[5] = (H[5] + e) % MOD; H[6] = (H[6] + f) % MOD
        H[7] = (H[7] + g) % MOD; H[8] = (H[8] + h) % MOD
    end

    local out = {}
    for i = 1, 8 do out[i] = be32(H[i]) end
    return table.concat(out)
end

local function to_hex(s)
    return (s:gsub(".", function(c) return string.format("%02x", string.byte(c)) end))
end

local function sha256_hex(data)
    return to_hex(sha256_bytes(data))
end

local function hmac_sha256_bytes(key, message)
    if #key > 64 then key = sha256_bytes(key) end
    key = key .. string.rep("\0", 64 - #key)
    local o, i = {}, {}
    for n = 1, 64 do
        local kb = string.byte(key, n)
        o[n] = string.char(bxor(kb, 0x5c))
        i[n] = string.char(bxor(kb, 0x36))
    end
    return sha256_bytes(table.concat(o) .. sha256_bytes(table.concat(i) .. message))
end

local function hmac_sha256_hex(key, message)
    return to_hex(hmac_sha256_bytes(key, message))
end

-- 自检:标准测试向量,失败即报错,避免静默产生错误签名
assert(sha256_hex("abc") ==
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
    "Whisper SDK: SHA-256 self-test failed")
assert(hmac_sha256_hex("Jefe", "what do ya want for nothing?") ==
    "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843",
    "Whisper SDK: HMAC-SHA256 self-test failed")

local function generate_nonce()
    local chars = "abcdef0123456789"
    local nonce = {}
    math.randomseed(os.time() + os.clock() * 1000)
    for i = 1, 32 do
        local idx = math.random(1, #chars)
        nonce[i] = chars:sub(idx, idx)
    end
    return table.concat(nonce)
end

-- ─── WhisperClient ─────────────────────────────────────────

local WhisperClient = {}
WhisperClient.__index = WhisperClient

function WhisperClient.new(base_url, instance_id, secret_key)
    local self = setmetatable({}, WhisperClient)
    self.base_url = base_url:gsub("/$", "")
    self.instance_id = instance_id
    self.secret_key = secret_key
    self.timeout = 10
    return self
end

function WhisperClient:_sign(method, path, body_bytes)
    local timestamp = tostring(os.time())
    local nonce = generate_nonce()
    local body_hash = sha256_hex(body_bytes)
    local message = table.concat({method:upper(), path, timestamp, nonce, body_hash}, "\n")
    local signature = hmac_sha256_hex(self.secret_key, message)
    return {
        ["x-timestamp"] = timestamp,
        ["x-nonce"] = nonce,
        ["x-signature"] = signature,
        ["Content-Type"] = "application/json",
    }
end

function WhisperClient:_post(path, payload)
    local body = cjson.encode(payload)
    local headers = self:_sign("POST", path, body)
    headers["Content-Length"] = tostring(#body)

    local response_body = {}
    local _, status_code = http.request({
        url = self.base_url .. path,
        method = "POST",
        headers = headers,
        source = ltn12.source.string(body),
        sink = ltn12.sink.table(response_body),
    })

    local resp_str = table.concat(response_body)
    local ok, result = pcall(cjson.decode, resp_str)
    if not ok then
        return nil, -1, "JSON decode failed: " .. resp_str:sub(1, 200)
    end
    return result, result.code or -1, result.msg or ""
end

--- 激活/验证卡密
-- @param card_secret string 卡密
-- @param hwid string 硬件指纹
-- @return data table|nil, code number, msg string
function WhisperClient:activate(card_secret, hwid)
    local payload = {
        card_secret = card_secret,
        instance_id = self.instance_id,
        hwid = hwid,
    }
    local result, code, msg = self:_post("/api/v1/activate", payload)
    if code == 0 then
        return result.data, 0, "OK"
    end
    return nil, code, msg
end

--- 心跳保活
-- @param card_key string 卡密
-- @param hwid string|nil 硬件指纹(可选)
-- @return success boolean, code number, msg string
function WhisperClient:heartbeat(card_key, hwid)
    local payload = { card_key = card_key }
    if hwid then payload.hwid = hwid end
    local _, code, msg = self:_post("/api/v1/heartbeat", payload)
    return code == 0, code, msg
end

return WhisperClient
