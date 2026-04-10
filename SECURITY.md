# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 5.x     | Yes       |
| 4.x     | Security fixes only |
| < 4.0   | No        |

## Reporting a Vulnerability

If you discover a security vulnerability in LifeOS, please report it responsibly.

### How to Report

1. **Do not** open a public GitHub issue for security vulnerabilities.
2. Send an email to **security@lifeos.app** with:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact assessment
   - Suggested fix (if any)

### What to Expect

- **Acknowledgment** within 48 hours of your report
- **Initial assessment** within 5 business days
- **Resolution timeline** communicated after assessment
- **Credit** in the changelog and release notes (unless you prefer anonymity)

### Scope

The following are in scope:
- Data leakage from the local Drift/SQLCipher database
- Bypass of flutter_secure_storage encryption
- Exposure of API keys or environment variables
- Insecure network communication (HTTP instead of HTTPS)
- On-device AI model extraction or prompt injection

The following are out of scope:
- Vulnerabilities requiring physical device access with an unlocked screen
- Social engineering attacks
- Denial of service against the local app

## Security Measures

LifeOS implements the following security controls:
- **SQLCipher** encryption for the local database
- **flutter_secure_storage** for sensitive key-value data
- **envied** with obfuscation for compile-time environment variables
- **HTTPS only** for all network communication
- **No logging** of sensitive data in release builds
- **Code obfuscation** in release builds via `--obfuscate`

## Disclosure Policy

We follow coordinated disclosure. We ask that you give us reasonable time to address the vulnerability before public disclosure. We will coordinate a disclosure timeline with you.
