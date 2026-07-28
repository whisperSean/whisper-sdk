# Changelog

All notable changes to the Whisper SDK will be documented in this file.

## [1.0.0] - 2026-07-28

### Added
- Initial public release
- Lua SDK with HMAC-SHA256 v2 signing (pure-Lua SHA-256/HMAC, no external crypto dependency; luasocket + lua-cjson for HTTP/JSON)
- Python SDK with full type annotations (requests)
- C SDK with libcurl + OpenSSL (Windows MSVC / Linux GCC / macOS Clang)
- `POST /api/v1/activate` — card activation with HWID binding
- `POST /api/v1/heartbeat` — lightweight keepalive (no signature required)
- Integration guide with C# / Go / Node.js / Rust / Java signing examples
- Security model documentation
- Bilingual README (English + 中文)
