# Contributing to `scoop-boobyte`

Thank you for helping keep the official BooByte Scoop bucket and verified Windows bootstrapper clean, deterministic, and zero-admin (`https://boobyte.com`).

## Core Guardrails

1. **Pre-Extract SHA-256 Pinning Only:** Every manifest under `bucket/*.json` and its matching entry in `install.ps1` (`$AppCatalog`) must pin an exact 64-character lowercase hex SHA-256 digest matching the published GitHub Release `SHA256SUMS.txt` (`$baseurl/SHA256SUMS.txt`).
2. **Strictly User-Mode (Zero Admin / Zero UAC):** Never add scripts, `pre_install` hooks, or installers that trigger elevation (`RunAs`), write to `HKLM:\`, or modify `C:\Program Files`. All installs live under `%LOCALAPPDATA%\BooByte` or Scoop's user directory.
3. **Plain Readable PowerShell 5.1+:** Keep `install.ps1` compatible with both Windows PowerShell 5.1 and PowerShell 7 (`pwsh`), with zero encoded commands or obfuscation.
4. **Zero Typography Slop:** Use plain ASCII hyphens (`-`) and colons (`:`) across all JSON manifests, Markdown docs, and scripts (no Unicode em dashes or en dashes).

## Local Validation Before Opening a PR

Run the zero-write offline doctor and manifest parity suite from the repository root:

```powershell
# Offline AST + 5-manifest schema + SHA256SUMS format + catalog parity test:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-ScoopBucket.ps1

# Optional live HTTP 200 verification against GitHub Release ZIP URLs:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Doctor -VerifyUrls
```

## Updating a Manifest on a New Official Release

1. Verify the new tag and `SHA256SUMS.txt` are live on the upstream `BooByteStudio/*-Releases` (or `BooByteStudio/Pulse`) GitHub Release page.
2. Update both `bucket/<app>.json` (`version`, `architecture.64bit.url`, `architecture.64bit.hash`) and the matching `$AppCatalog.<app>` block in `install.ps1` together so Scoop and `irm https://boobyte.com/install.ps1 | iex` never drift.
3. Run `.\tests\Test-ScoopBucket.ps1 -VerifyUrls` and confirm `0` failures before committing.
