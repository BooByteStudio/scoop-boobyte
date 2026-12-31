# BooByte Official Scoop Bucket & Verified Windows Bootstrapper

Official self-hosted Scoop bucket and SHA-256 verified non-admin Windows installer for the BooByte software suite (`https://boobyte.com`).

> BooByte: programming, apps, tech news, and reviews that's scary good!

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
