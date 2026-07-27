# Contributing to Whisper SDK

We welcome contributions! Here's how to get started.

## Reporting Issues

- Use [GitHub Issues](https://github.com/whisper-auth/sdk-examples/issues) for bug reports and feature requests
- Include your SDK language, OS, and a minimal reproduction case
- For security vulnerabilities, please email us directly instead of opening a public issue

## Adding a New Language SDK

If you'd like to contribute an SDK for a new language:

1. Create a directory named after the language (e.g., `go/`, `csharp/`, `rust/`)
2. Implement the signing algorithm (see `docs/INTEGRATION_GUIDE.md`)
3. Provide at minimum:
   - SDK source file with `activate()` and `heartbeat()` methods
   - An `example.*` file showing basic usage
   - A README or comments explaining dependencies and compilation
4. Ensure the signing output matches our test vector:
   ```
   secret_key = "a]1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2"
   method     = "POST"
   path       = "/api/v1/activate"
   timestamp  = "1720000000"
   nonce      = "deadbeefcafebabe1234567890abcdef"
   body       = '{"card_secret":"TEST","instance_id":"test","hwid":"hw"}'
   
   Expected body_hash: sha256(body) = "b0f768..."  (compute yourself)
   Expected signature: hmac_sha256(secret_key, "POST\n/api/v1/activate\n1720000000\ndeadbeefcafebabe1234567890abcdef\n<body_hash>")
   ```

## Code Style

- Keep SDKs minimal — no unnecessary abstractions
- Prefer standard library over third-party dependencies where possible
- Include error handling for network failures and API error codes
- Use the language's idiomatic naming conventions

## Pull Requests

1. Fork the repository
2. Create a feature branch (`git checkout -b feat/go-sdk`)
3. Commit your changes
4. Push and open a Pull Request
5. Describe what you added and how to test it

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
