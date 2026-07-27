--[[
    Whisper SDK — Lua 客户端
    支持卡密激活 / 心跳保活，HMAC-SHA256 v2 签名防重放。

    依赖:
      - lua-cjson (JSON 编解码)
      - luasec + luasocket (HTTPS 请求)
      - luaossl 或系统 openssl (HMAC-SHA256)

    如果运行在游戏引擎(如 FiveM/Garry's Mod)环境中，
    请替换 HTTP 和 crypto 调用为引擎提供的 API。
]]

local cjson = require("cjson")
local http = require("socket.http")
local ltn12 = require("ltn12")
local ssl = require("ssl")

-- HMAC-SHA256 实现 (使用 openssl 命令行作为后备)
local function sha256_hex(data)
    local handle = io.popen("printf '%s' '" .. data:gsub("'", "'\\''") .. "' | openssl dgst -sha256 -hex 2>/dev/null")
    local result = handle:read("*a")
    handle:close()
    return result:match("(%x+)%s*$") or ""
end

local function hmac_sha256_hex(key, message)
    local escaped_key = key:gsub("'", "'\\''")
    local escaped_msg = message:gsub("'", "'\\''")
    local cmd = string.format(
        "printf '%%s' '%s' | openssl dgst -sha256 -hmac '%s' -hex 2>/dev/null",
        escaped_msg, escaped_key
    )
    local handle = io.popen(cmd)
    local result = handle:read("*a")
    handle:close()
    return result:match("(%x+)%s*$") or ""
end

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
