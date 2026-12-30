# BooByte Official Scoop Bucket & Verified Windows Bootstrapper

Official self-hosted Scoop bucket and SHA-256 verified non-admin Windows installer for the BooByte software suite (`https://boobyte.com`).

> BooByte: programming, apps, tech news, and reviews that's scary good!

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
