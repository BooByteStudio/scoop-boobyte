# BooByte Official Scoop Bucket & Verified Windows Bootstrapper (2027)

Official self-hosted Scoop bucket and SHA-256 verified non-admin Windows installer for the BooByte local-first software suite (`https://boobyte.com`).

> BooByte: programming, apps, tech news, and reviews that's scary good!

## 2027 One-Liner Install Matrix (`scoop` / `winget` / `npx` / PowerShell)

| App / CLI | Scoop (Non-Admin Portable) | Direct PowerShell / `npx` / `winget` |
| :--- | :--- | :--- |
| **Add Bucket (Once)** | `scoop bucket add boobyte https://github.com/BooByteStudio/scoop-boobyte` | `irm https://boobyte.com/install.ps1 \| iex` |
| **BooByte FireFly** | `scoop install boobyte/boobyte-firefly` | `winget install BooByte.FireFly` |
| **JOAT by BooByte** | `scoop install boobyte/boobyte-joat` | `winget install BooByte.JOAT` (MCP: `npx -y joat-mcp`) |
| **BooByte Beam** | `scoop install boobyte/boobyte-beam` | `winget install BooByte.Beam` |
| **BooByte Vox** | `scoop install boobyte/boobyte-vox` | `winget install BooByte.Vox` |
| **BooByte Pulse** | `scoop install boobyte/boobyte-pulse` | `npx -y boobyte-pulse` / `winget install BooByte.Pulse` |
| **BooByte Pulse Pocket (Android)** | *(Signed Android Companion)* | [`BooByteStudio/PulsePocket-Releases v1.0.0`](https://github.com/BooByteStudio/PulsePocket-Releases/releases/tag/v1.0.0) (SHA-256 `46ca8ebdc3dd04c4a312351077e49e844f5ee8f907de79eacfae603b01a58855`) |
| **MCP Security Audit** | *(Zero-install 68-Probe CLI & MCP)* | `npx -y boobyte-mcp-audit` (MCP: `npx -y boobyte-mcp-audit --mcp`) |
| **ThreadDrift** | *(Zero-install Node CLI & MCP)* | `npx -y threaddrift --mcp` |

> Full local MCP suite (**7 stdio servers / 45 live tools**, `4/4` live Glama servers: `boobyte-pulse`, `threaddrift`, `joat-mcp`, `boobyte-mcp-audit`): `https://boobyte.com/mcp` | Official Bluesky: `@boobyte.com` (`https://bsky.app/profile/boobyte.com`)

## 2-Minute Plain-English Video Walkthrough

[![Watch BooByte Scoop Bucket & CLI Installer 2-Minute How-To](https://i.ytimg.com/vi/knIQlw_me34/maxresdefault.jpg)](https://youtu.be/knIQlw_me34)

Watch on YouTube: [Install All 5 BooByte Windows Apps in 1 Line (Scoop Bucket + SHA-256 Verified PowerShell)](https://youtu.be/knIQlw_me34)

- **Step 01:** Add the official user-mode Scoop bucket (`scoop bucket add boobyte https://github.com/BooByteStudio/scoop-boobyte`) with zero admin prompts and zero registry clutter.
- **Step 02:** Or install any BooByte app in 1 line with `irm https://boobyte.com/install.ps1 | iex` (plain, human-readable PowerShell 5.1+).
- **Step 03:** Every portable `.zip` and Vox Whisper model is automatically SHA-256 verified before extraction and aborts immediately on any mismatch.
- **Step 04:** Covers all 5 BooByte Windows apps (`JOAT`, `FireFly`, `Beam`, `Vox`, `Pulse`) cleanly under `%LOCALAPPDATA%\BooByte`.

## Option 1: Install via Scoop

```powershell
scoop bucket add boobyte https://github.com/BooByteStudio/scoop-boobyte
scoop install boobyte/boobyte-firefly
scoop install boobyte/boobyte-joat
scoop install boobyte/boobyte-beam
scoop install boobyte/boobyte-vox
scoop install boobyte/boobyte-pulse
```

## Option 2: Direct PowerShell Bootstrapper (Zero Admin / Zero UAC)

Public readable source: `https://github.com/BooByteStudio/scoop-boobyte/blob/main/install.ps1`

```powershell
# Interactive menu or install a specific app:
irm https://boobyte.com/install.ps1 | iex

# Direct single-app install (non-interactive):
& ([scriptblock]::Create((irm https://boobyte.com/install.ps1))) -App vox
```

Supported `-App` values: `joat`, `firefly`, `beam`, `vox`, `pulse`, `all`.

## Dry-Run Self-Diagnostics (`-Doctor` & `-VerifyUrls`)

Verify all 5 manifests, `SHA256SUMS.txt` autoupdate rules, `$AppCatalog` digest parity, and live GitHub Release asset URLs with zero disk writes:

```powershell
# Offline manifest + SHA-256 parity doctor (JSON output supported via -Json):
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Doctor

# Also verify live HTTP 200 reachability across all 5 GitHub Release ZIPs:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Doctor -VerifyUrls
```

### Supply-Chain Safeguards

1. **Readable Source:** Plain PowerShell 5.1+ source with zero obfuscation or encoded commands.
2. **Pre-Extract SHA-256 Verification:** Every portable `.zip` archive (plus optional Vox `ggml-base.en.bin` Whisper model) is hash-verified via `Get-FileHash -Algorithm SHA256` against pinned release digests before extraction or execution. Any mismatch aborts immediately and deletes the temporary file.
3. **User-Mode Only (`%LOCALAPPDATA%\BooByte`):** Installs strictly under user space with Start Menu shortcuts (`%APPDATA%\Microsoft\Windows\Start Menu\Programs\BooByte\`) and optional user `PATH` shims (`-AddToPath`). Never invokes UAC elevation.
4. **Vox First-Second Dictation:** Installing `vox` probes GPU/CPU capabilities and optionally downloads + SHA-256 verifies official HuggingFace `ggml-base.en.bin` into `%LOCALAPPDATA%\BooByte\Vox Host\models\`. Pass `-SkipVoxModel` to skip.

## Included Manifests

| Manifest | App | Version | License | Homepage |
| :--- | :--- | :--- | :--- | :--- |
| `boobyte-joat` | JOAT by BooByte | `2.5.0` | `Proprietary` | `https://boobyte.com/joat` |
| `boobyte-firefly` | BooByte FireFly | `1.2.0` | `Proprietary` | `https://boobyte.com/firefly` |
| `boobyte-beam` | BooByte Beam | `1.1.1` | `Proprietary` | `https://boobyte.com/beam` |
| `boobyte-vox` | BooByte Vox | `1.0.1` | `Proprietary` | `https://boobyte.com/vox` |
| `boobyte-pulse` | BooByte Pulse | `1.0.0` | `AGPL-3.0-only` | `https://boobyte.com/pulse` |

Copyright (c) 2026-2027 BooByte LLC. Bucket definitions MIT licensed; see per-app manifests for software license terms.
