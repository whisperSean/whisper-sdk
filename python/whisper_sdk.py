"""
Whisper SDK — Python 客户端
支持卡密激活 / 心跳保活，HMAC-SHA256 v2 签名防重放。

依赖: requests (pip install requests)
"""

import hashlib
import hmac
import json
import time
import uuid
from typing import Optional

import requests

__all__ = ["WhisperClient", "WhisperError"]


class WhisperError(Exception):
    def __init__(self, code: int, msg: str):
        self.code = code
        self.msg = msg
        super().__init__(f"[{code}] {msg}")


class WhisperClient:
    def __init__(self, base_url: str, instance_id: str, secret_key: str, timeout: float = 10.0):
        self.base_url = base_url.rstrip("/")
        self.instance_id = instance_id
        self.secret_key = secret_key
        self.timeout = timeout

    def _sha256(self, data: bytes) -> str:
        return hashlib.sha256(data).hexdigest()

    def _hmac_sha256(self, message: str) -> str:
        return hmac.new(
            self.secret_key.encode("utf-8"),
            message.encode("utf-8"),
            hashlib.sha256,
        ).hexdigest()

    def _sign_request(self, method: str, path: str, body: bytes) -> dict:
        timestamp = str(int(time.time()))
        nonce = uuid.uuid4().hex
        body_hash = self._sha256(body)
        message = "\n".join([method.upper(), path, timestamp, nonce, body_hash])
        signature = self._hmac_sha256(message)
        return {
            "x-timestamp": timestamp,
            "x-nonce": nonce,
            "x-signature": signature,
        }

    def activate(self, card_secret: str, hwid: str) -> dict:
        """激活/验证卡密。成功返回 data dict，失败抛 WhisperError。"""
        path = "/api/v1/activate"
        payload = {
            "card_secret": card_secret,
            "instance_id": self.instance_id,
            "hwid": hwid,
        }
        body = json.dumps(payload).encode("utf-8")
        headers = {
            "Content-Type": "application/json",
            **self._sign_request("POST", path, body),
        }
        resp = requests.post(
            f"{self.base_url}{path}",
            data=body,
            headers=headers,
            timeout=self.timeout,
        )
        result = resp.json()
        if result.get("code") != 0:
            raise WhisperError(result.get("code", -1), result.get("msg", "Unknown error"))
        return result.get("data", {})

    def heartbeat(self, card_key: str, hwid: Optional[str] = None) -> bool:
        """心跳保活。成功返回 True，失败抛 WhisperError。"""
        path = "/api/v1/heartbeat"
        payload = {"card_key": card_key}
        if hwid:
            payload["hwid"] = hwid
        resp = requests.post(
            f"{self.base_url}{path}",
            json=payload,
            timeout=self.timeout,
        )
        result = resp.json()
        if result.get("code") != 0:
            raise WhisperError(result.get("code", -1), result.get("msg", "Unknown error"))
        return True
