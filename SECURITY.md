# Security Policy

## Supported versions

ZenGraph ships as an application, not a library. Security fixes land on `main` and appear in the
next release; only the latest release is supported.

| Version | Supported |
|---|---|
| 1.0.x | ✅ |
| older | ❌ |

## Reporting a vulnerability

**Please do not open a public issue for a security problem.**

Use the repository's **Security → Report a vulnerability** (GitHub private security advisories)
so the report stays private, or contact a maintainer privately on the repository host.

Please include:

- Affected version (`flutter --version`, app version from Settings) and platform
- A description of the issue and its impact
- Reproduction steps or a proof of concept
- Any suggested remediation

## What to expect

- Acknowledgement within **5 working days**
- An assessment and remediation plan within **10 working days**
- Credit in the release notes, unless you prefer to stay anonymous

## Scope notes

ZenGraph is offline by design: the Android manifest removes `INTERNET` and
`ACCESS_NETWORK_STATE`, and no analytics SDK is bundled. Reports that are especially relevant:

- Path traversal or unintended file access in PNG export
- Undeclared data collection or unexpected network capability
- Injection through note content rendered in exports or thumbnails
- Vulnerabilities in bundled third-party packages (please also report upstream)

Out of scope: issues requiring a rooted or compromised device, social engineering, and
vulnerabilities in the Android OS or the user's browser.
