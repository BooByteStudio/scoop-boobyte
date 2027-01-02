<#
.SYNOPSIS
  BooByte Official Non-Admin SHA-256 Verified Windows Bootstrapper.
.DESCRIPTION
  Public readable source:
    https://github.com/BooByteStudio/scoop-boobyte/blob/main/install.ps1

  Installed & verified under user space (%LOCALAPPDATA%\BooByte\<App>) with:
    1) Zero obfuscation: plain PowerShell 5.1+ source code only.
    2) Pinned SHA-256 verification (Get-FileHash) BEFORE extracting any ZIP or model.
    3) Strictly user-mode install (never calls UAC/RunAs) + Start Menu shortcuts
       + optional user-scope PATH shim (-AddToPath).
    4) Optional local Whisper ggml-base.en.bin auto-setup for Vox (SHA-256 verified).

.EXAMPLE
  irm https://boobyte.com/install.ps1 | iex
.EXAMPLE
  & ([scriptblock]::Create((irm https://boobyte.com/install.ps1))) -App vox
.EXAMPLE
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -App firefly -AddToPath
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('', 'pulse', 'vox', 'beam', 'firefly', 'joat', 'all')]
    [string]$App = '',

    [string]$InstallRoot = (Join-Path $env:LOCALAPPDATA 'BooByte'),

    [switch]$AddToPath,

    [switch]$NoShortcut,

    [switch]$SkipVoxModel,

    [switch]$ForceVoxModel,

    [switch]$Launch,

    [switch]$Doctor,

    [switch]$VerifyUrls,

    [switch]$Json
)

$ErrorActionPreference = 'Stop'

# Ensure TLS 1.2+ on Windows PowerShell 5.1 for GitHub Releases and HuggingFace
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch {
}

$ScriptSourceUrl = 'https://github.com/BooByteStudio/scoop-boobyte/blob/main/install.ps1'

# Pinned release catalog (portable ZIP URLs + verified SHA-256 checksums)
$AppCatalog = [ordered]@{
    joat = [ordered]@{
        Id           = 'joat'
        DisplayName  = 'JOAT by BooByte'
        Version      = '2.5.0'
        InstallDir   = 'JOAT Host'
        Executable   = 'Joat.Host.exe'
        ShimName     = 'boobyte-joat'
        ShortcutName = 'JOAT by BooByte'
        Url          = 'https://github.com/BooByteStudio/JOAT-Releases/releases/download/v2.5.0/Joat.Host-2.5.0-win-x64.zip'
        Sha256       = 'db569c31352ee7ab4ab092126287b200c24f05e6c8c1bca1c4706a893c66e64f'
        Homepage     = 'https://boobyte.com/joat'
    }
    firefly = [ordered]@{
        Id           = 'firefly'
        DisplayName  = 'BooByte FireFly'
        Version      = '1.2.0'
        InstallDir   = 'FireFly'
        Executable   = 'BooByteFireFly.exe'
        ShimName     = 'boobyte-firefly'
        ShortcutName = 'BooByte FireFly'
        Url          = 'https://github.com/BooByteStudio/FireFly-Releases/releases/download/v1.2.0/BooByteFireFly-1.2.0-win-x64.zip'
        Sha256       = 'dd60b5912b6cd18d2cfdde3f9ee4fa499781d78e827548c7205dc772c7b02844'
        Homepage     = 'https://boobyte.com/firefly'
    }
    beam = [ordered]@{
        Id           = 'beam'
        DisplayName  = 'BooByte Beam'
        Version      = '1.1.1'
        InstallDir   = 'Beam Host'
        Executable   = 'Beam.Host.exe'
        ShimName     = 'boobyte-beam'
        ShortcutName = 'BooByte Beam'
        Url          = 'https://github.com/BooByteStudio/Beam-Releases/releases/download/v1.1.1/BooByteBeam-1.1.1-win-x64.zip'
        Sha256       = '5e04b8b1752616c83e225060789b63df1d7c64e9ac207ac8e1543af553d95674'
        Homepage     = 'https://boobyte.com/beam'
    }
    vox = [ordered]@{
        Id           = 'vox'
        DisplayName  = 'BooByte Vox'
        Version      = '1.0.1'
        InstallDir   = 'Vox Host'
        Executable   = 'Vox.Host.exe'
        ShimName     = 'boobyte-vox'
        ShortcutName = 'BooByte Vox'
        Url          = 'https://github.com/BooByteStudio/Vox-Releases/releases/download/v1.0.1/BooByteVox-1.0.1-win-x64.zip'
        Sha256       = '667caacc5033feedeed356f0e8bef1a77fd234bec692358638ad4bbb75f6bd5f'
        Homepage     = 'https://boobyte.com/vox'
    }
    pulse = [ordered]@{
        Id           = 'pulse'
        DisplayName  = 'BooByte Pulse'
        Version      = '1.0.0'
        InstallDir   = 'Pulse'
        Executable   = 'BooByte-Pulse.cmd'
        ShimName     = 'boobyte-pulse-portable'
        ShortcutName = 'BooByte Pulse'
        Url          = 'https://github.com/BooByteStudio/Pulse/releases/download/v1.0.0/boobyte-pulse-1.0.0-portable.zip'
        Sha256       = 'ace3da51c69379cb13b1af951b32a313b60fa4ae5a8e62a64f96015bf514928c'
        Homepage     = 'https://boobyte.com/pulse'
    }
}

$VoxBaseModel = [ordered]@{
    FileName = 'ggml-base.en.bin'
    Url      = 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin'
    Sha256   = 'a03779c86df3323075f5e796cb2ce5029f00ec8869eee3fdfb897afe36c6d002'
    SizeMb   = 141
}

function Write-Info([string]$Msg)  { Write-Host "[INFO] $Msg" -ForegroundColor Cyan }
function Write-Pass([string]$Msg)  { Write-Host "[PASS] $Msg" -ForegroundColor Green }
function Write-WarnLine([string]$Msg) { Write-Host "[WARN] $Msg" -ForegroundColor Yellow }

function Test-ShouldProceed([string]$Target, [string]$Action) {
    if ($null -eq $PSCmdlet) {
        if ($WhatIfPreference) {
            Write-Host "What if: Performing the operation `"$Action`" on target `"$Target`"."
            return $false
        }
        return $true
    }
    return $PSCmdlet.ShouldProcess($Target, $Action)
}

function Get-FileSha256Hex([string]$FilePath) {
    if ($WhatIfPreference) {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $stream = [System.IO.File]::OpenRead($FilePath)
        try {
            $bytes = $sha.ComputeHash($stream)
            return ([System.BitConverter]::ToString($bytes) -replace '-', '').ToLowerInvariant()
        } finally {
            $stream.Dispose()
            $sha.Dispose()
        }
    }
    return (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Assert-Sha256Match([string]$FilePath, [string]$ExpectedSha256, [string]$Label) {
    if (-not (Test-Path -LiteralPath $FilePath)) {
        throw "Downloaded file missing for SHA-256 check ($Label): $FilePath"
    }
    $actual = Get-FileSha256Hex -FilePath $FilePath
    $expected = $ExpectedSha256.Trim().ToLowerInvariant()
    if ($actual -ne $expected) {
        Remove-Item -LiteralPath $FilePath -Force -ErrorAction SilentlyContinue
        throw "SECURITY ABORT: SHA-256 mismatch for $Label. Expected=$expected Actual=$actual (temp file removed)."
    }
    Write-Pass "SHA-256 verified ($Label): $actual"
}

function Invoke-VerifiedDownload([string]$Url, [string]$DestPath, [string]$ExpectedSha256, [string]$Label) {
    Write-Info "Downloading $Label from $Url"
    $prevProgress = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
        Invoke-WebRequest -Uri $Url -OutFile $DestPath -UseBasicParsing
    } catch {
        Remove-Item -LiteralPath $DestPath -Force -ErrorAction SilentlyContinue
        throw "Network download failed for $Label ($Url): $($_.Exception.Message). Verify HTTPS connectivity or run '.\install.ps1 -Doctor -VerifyUrls' to test release asset reachability."
    } finally {
        $ProgressPreference = $prevProgress
    }
    Assert-Sha256Match -FilePath $DestPath -ExpectedSha256 $ExpectedSha256 -Label $Label
}

function Clear-ZoneIdentifierRecursive([string]$TargetPath) {
    if (-not (Test-Path -LiteralPath $TargetPath)) { return }
    try {
        Get-ChildItem -LiteralPath $TargetPath -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object {
            try { Remove-Item -LiteralPath $_.FullName -Stream 'Zone.Identifier' -Force -ErrorAction SilentlyContinue } catch {}
        }
    } catch {
    }
}

function New-UserStartMenuShortcut([string]$ShortcutName, [string]$TargetPath, [string]$WorkingDir, [string]$Description) {
    $startDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\BooByte'
    if (-not (Test-Path -LiteralPath $startDir)) {
        New-Item -ItemType Directory -Path $startDir -Force | Out-Null
    }
    $lnkPath = Join-Path $startDir ("$ShortcutName.lnk")
    $shell = New-Object -ComObject WScript.Shell
    $sc = $shell.CreateShortcut($lnkPath)
    $sc.TargetPath = $TargetPath
    $sc.WorkingDirectory = $WorkingDir
    $sc.Description = $Description
    $sc.Save()
    return $lnkPath
}

function Add-UserPathEntry([string]$BinDir) {
    if (-not (Test-Path -LiteralPath $BinDir)) {
        New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
    }
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $parts = @()
    if ($userPath) {
        $parts = @($userPath -split ';' | Where-Object { $_ -and $_.Trim() -ne '' })
    }
    $already = $false
    foreach ($p in $parts) {
        if ($p.TrimEnd('\') -ieq $BinDir.TrimEnd('\')) { $already = $true; break }
    }
    if (-not $already) {
        $newPath = (($parts + $BinDir) -join ';')
        [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
        if ($env:Path -notlike "*$BinDir*") {
            $env:Path = "$env:Path;$BinDir"
        }
        return $true
    }
    return $false
}

function Get-HostHardwareSummary {
    $prevWhatIf = $WhatIfPreference
    $WhatIfPreference = $false
    $gpus = @()
    try {
        [void](Import-Module CimCmdlets -ErrorAction SilentlyContinue)
        $gpus = @(Get-CimInstance -ClassName Win32_VideoController -ErrorAction SilentlyContinue |
            Where-Object { $_.Name } |
            ForEach-Object { $_.Name.Trim() })
    } catch {
    } finally {
        $WhatIfPreference = $prevWhatIf
    }
    $hasNvidia = ($gpus | Where-Object { $_ -match 'NVIDIA' }).Count -gt 0
    $cores = [Environment]::ProcessorCount
    return [ordered]@{
        gpus      = $gpus
        hasNvidia = $hasNvidia
        threads   = $cores
    }
}

function Install-VoxWhisperModel([string]$ModelsDir, [switch]$Force) {
    $modelPath = Join-Path $ModelsDir $VoxBaseModel.FileName
    $hw = Get-HostHardwareSummary
    $gpuLabel = if ($hw.gpus.Count -gt 0) { ($hw.gpus -join ', ') } else { 'Integrated/Unknown GPU' }
    $accelHint = if ($hw.hasNvidia) { 'NVIDIA GPU detected (CUDA/Vulkan ready)' } else { "CPU mode ($($hw.threads) logical threads)" }
    Write-Info "Vox Hardware Probe: $gpuLabel | $accelHint"

    if ((Test-Path -LiteralPath $modelPath) -and (-not $Force)) {
        $existingSha = Get-FileSha256Hex -FilePath $modelPath
        if ($existingSha -eq $VoxBaseModel.Sha256) {
            Write-Pass "Vox model already present and verified: $modelPath"
            return $modelPath
        }
        Write-WarnLine "Existing Vox model SHA-256 differed; refreshing cleanly."
    }

    if (Test-ShouldProceed -Target $modelPath -Action "Download & verify Whisper $($VoxBaseModel.FileName) ($($VoxBaseModel.SizeMb) MB)") {
        if (-not (Test-Path -LiteralPath $ModelsDir)) {
            New-Item -ItemType Directory -Path $ModelsDir -Force | Out-Null
        }
        $tmpModel = "$modelPath.tmp"
        if (Test-Path -LiteralPath $tmpModel) { Remove-Item -LiteralPath $tmpModel -Force -ErrorAction SilentlyContinue }
        Invoke-VerifiedDownload -Url $VoxBaseModel.Url -DestPath $tmpModel -ExpectedSha256 $VoxBaseModel.Sha256 -Label "Whisper $($VoxBaseModel.FileName)"
        Move-Item -LiteralPath $tmpModel -Destination $modelPath -Force
        Write-Pass "Vox model ready for instant offline dictation: $modelPath"
    }
    return $modelPath
}

function Invoke-ScoopBucketDoctor([switch]$CheckUrls, [switch]$AsJson) {
    $repoRoot = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
    $bucketDir = Join-Path $repoRoot 'bucket'
    $checks = @()
    $failures = 0

    # 1. PowerShell runtime & TLS 1.2 check
    $psVer = $PSVersionTable.PSVersion.ToString()
    $psOk = ($PSVersionTable.PSVersion.Major -ge 5)
    if (-not $psOk) { $failures++ }
    $checks += [ordered]@{ name = 'powershell_runtime'; ok = $psOk; detail = "PSVersion=$psVer" }

    # 2. User-mode %LOCALAPPDATA% parent writable check (zero UAC)
    $localParent = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { [Environment]::GetFolderPath('LocalApplicationData') }
    $parentOk = (-not [string]::IsNullOrWhiteSpace($localParent)) -and (Test-Path -LiteralPath $localParent)
    if (-not $parentOk) { $failures++ }
    $checks += [ordered]@{ name = 'user_mode_install_parent'; ok = $parentOk; detail = "parentExists=$parentOk" }

    # 3. Verify all 5 Scoop manifests (if bucket/ present) and $AppCatalog SHA-256 / SHA256SUMS format parity
    $manifestMap = @{
        joat    = 'boobyte-joat.json'
        firefly = 'boobyte-firefly.json'
        beam    = 'boobyte-beam.json'
        vox     = 'boobyte-vox.json'
        pulse   = 'boobyte-pulse.json'
    }
    $hasBucketDir = Test-Path -LiteralPath $bucketDir

    foreach ($appKey in $AppCatalog.Keys) {
        $cat = $AppCatalog[$appKey]
        $shaFmtOk = [bool]($cat.Sha256 -match '^[0-9a-f]{64}$')
        $urlFmtOk = [bool]($cat.Url -match '^https://github\.com/BooByteStudio/[A-Za-z0-9._-]+/releases/download/v[0-9.]+/[A-Za-z0-9._-]+\.zip$')
        $manifestOk = $true
        $manifestDetail = "catalog=v$($cat.Version) sha256Valid=$shaFmtOk"

        if ($hasBucketDir) {
            $mFile = Join-Path $bucketDir $manifestMap[$appKey]
            if (-not (Test-Path -LiteralPath $mFile)) {
                $manifestOk = $false
                $manifestDetail += ' (missing bucket manifest)'
            } else {
                $rawJson = [System.IO.File]::ReadAllText($mFile, [System.Text.Encoding]::UTF8)
                $hasDash = ($rawJson.IndexOf([char]0x2014) -ge 0) -or ($rawJson.IndexOf([char]0x2013) -ge 0)
                $mObj = $rawJson | ConvertFrom-Json
                $mUrl = if ($mObj.url) { [string]$mObj.url } elseif ($mObj.architecture -and $mObj.architecture.'64bit') { [string]$mObj.architecture.'64bit'.url } else { '' }
                $mHash = if ($mObj.hash) { [string]$mObj.hash } elseif ($mObj.architecture -and $mObj.architecture.'64bit') { [string]$mObj.architecture.'64bit'.hash } else { '' }
                $autoHashUrl = if ($mObj.autoupdate -and $mObj.autoupdate.hash -and $mObj.autoupdate.hash.url) { [string]$mObj.autoupdate.hash.url } else { '' }
                $sumsFmtOk = ($autoHashUrl -eq '$baseurl/SHA256SUMS.txt')
                $parityOk = ([string]$mObj.version -eq [string]$cat.Version) -and ($mUrl -eq [string]$cat.Url) -and ($mHash -eq [string]$cat.Sha256)
                $manifestOk = (-not $hasDash) -and $sumsFmtOk -and $parityOk -and ($mHash -match '^[0-9a-f]{64}$')
                $manifestDetail = "manifest=$($manifestMap[$appKey]) v$($mObj.version) parity=$parityOk sha256sumsFormat=$sumsFmtOk zeroDashes=$(-not $hasDash)"
            }
        }

        $rowOk = $shaFmtOk -and $urlFmtOk -and $manifestOk
        if (-not $rowOk) { $failures++ }
        $checks += [ordered]@{
            name    = "manifest_$appKey"
            version = [string]$cat.Version
            ok      = $rowOk
            detail  = $manifestDetail
        }

        if ($CheckUrls) {
            $httpCode = 0
            $urlReachable = $false
            try {
                $codeStr = & curl.exe -sI -L --max-time 10 -o NUL -w "%{http_code}" $cat.Url 2>$null
                [void][int]::TryParse(([string]$codeStr).Trim(), [ref]$httpCode)
                if ($httpCode -eq 405 -or $httpCode -eq 0) {
                    $codeStr = & curl.exe -s -L --max-time 10 -r 0-0 -o NUL -w "%{http_code}" $cat.Url 2>$null
                    [void][int]::TryParse(([string]$codeStr).Trim(), [ref]$httpCode)
                }
                $urlReachable = ($httpCode -ge 200 -and $httpCode -lt 300)
            } catch {
                $urlReachable = $false
            }
            if (-not $urlReachable) { $failures++ }
            $checks += [ordered]@{
                name     = "url_$appKey"
                url      = [string]$cat.Url
                httpCode = $httpCode
                ok       = $urlReachable
                detail   = "HTTP $httpCode"
            }
        }
    }

    $voxShaOk = [bool]($VoxBaseModel.Sha256 -match '^[0-9a-f]{64}$')
    if (-not $voxShaOk) { $failures++ }
    $checks += [ordered]@{
        name   = 'vox_whisper_model_pin'
        ok     = $voxShaOk
        detail = "$($VoxBaseModel.FileName) sha256Valid=$voxShaOk"
    }

    $report = [ordered]@{
        ok         = ($failures -eq 0)
        mode       = $(if ($CheckUrls) { 'doctor+verify-urls' } else { 'doctor' })
        appCount   = $AppCatalog.Count
        failures   = $failures
        checks     = $checks
    }

    if ($AsJson) {
        [Console]::Out.WriteLine(($report | ConvertTo-Json -Depth 5))
    } else {
        Write-Host ""
        Write-Host "=== BooByte Scoop Bucket & Bootstrapper Doctor ($($report.mode)) ===" -ForegroundColor Cyan
        foreach ($c in $checks) {
            if ($c.ok) { Write-Pass ("{0,-28} {1}" -f $c.name, $c.detail) }
            else { Write-Host ("[FAIL] {0,-28} {1}" -f $c.name, $c.detail) -ForegroundColor Red }
        }
        Write-Host ""
        if ($report.ok) {
            Write-Pass "Doctor passed ($($checks.Count)/$($checks.Count) checks clean, 0 writes performed)."
        } else {
            Write-Host "[FAIL] Doctor detected $failures failure(s)." -ForegroundColor Red
        }
    }
    return $(if ($failures -eq 0) { 0 } else { 1 })
}

if ($Doctor -or $VerifyUrls) {
    $rc = Invoke-ScoopBucketDoctor -CheckUrls:$VerifyUrls -AsJson:$Json
    exit $rc
}

Write-Host ""
Write-Host "=== BooByte User-Mode Verified Installer (Non-Admin / SHA-256 Pinned) ===" -ForegroundColor Cyan
Write-Host "Source : $ScriptSourceUrl" -ForegroundColor Gray
Write-Host "Root   : $InstallRoot" -ForegroundColor Gray

# Resolve target selection cleanly for both interactive (irm | iex) and scripted (-App / -WhatIf) use
if ([string]::IsNullOrWhiteSpace($App)) {
    if ($WhatIfPreference -or (-not [Environment]::UserInteractive)) {
        $App = 'all'
        Write-Info "Non-interactive or -WhatIf mode with empty -App; defaulting selection to 'all'."
    } else {
        Write-Host ""
        Write-Host "Select a BooByte app to install into %LOCALAPPDATA%\BooByte:" -ForegroundColor White
        Write-Host "  [1] JOAT by BooByte   (v$($AppCatalog.joat.Version) - OLED cockpit, Mini-HUD, mixer)"
        Write-Host "  [2] BooByte FireFly   (v$($AppCatalog.firefly.Version) - GPU screen-reactive RGB Ambilight)"
        Write-Host "  [3] BooByte Beam      (v$($AppCatalog.beam.Version) - Zero-cloud LAN file beam and AirPad)"
        Write-Host "  [4] BooByte Vox       (v$($AppCatalog.vox.Version) - Offline Whisper dictation + base.en model)"
        Write-Host "  [5] BooByte Pulse     (v$($AppCatalog.pulse.Version) - Local release & creator dashboard)"
        Write-Host "  [A] All 5 apps"
        $choice = Read-Host "Enter choice [1-5, A] (default: 2 FireFly)"
        switch ($choice.Trim().ToLowerInvariant()) {
            '1' { $App = 'joat' }
            'joat' { $App = 'joat' }
            '' { $App = 'firefly' }
            '2' { $App = 'firefly' }
            'firefly' { $App = 'firefly' }
            '3' { $App = 'beam' }
            'beam' { $App = 'beam' }
            '4' { $App = 'vox' }
            'vox' { $App = 'vox' }
            '5' { $App = 'pulse' }
            'pulse' { $App = 'pulse' }
            'a' { $App = 'all' }
            'all' { $App = 'all' }
            default { throw "Invalid selection '$choice'. Use -App joat|firefly|beam|vox|pulse|all." }
        }
    }
}

$selectedApps = if ($App -eq 'all') {
    @('joat', 'firefly', 'beam', 'vox', 'pulse')
} else {
    @($App)
}

$installedTargets = @()
$binDir = Join-Path $InstallRoot 'bin'

foreach ($appId in $selectedApps) {
    $spec = $AppCatalog[$appId]
    $targetDir = Join-Path $InstallRoot $spec.InstallDir
    $exePath = Join-Path $targetDir $spec.Executable
    $zipName = [System.IO.Path]::GetFileName(($spec.Url -split '\?')[0])

    Write-Host ""
    Write-Info ("Preparing {0} v{1} -> {2}" -f $spec.DisplayName, $spec.Version, $targetDir)

    if (Test-ShouldProceed -Target $targetDir -Action "Download, verify SHA-256 ($($spec.Sha256)), and install $($spec.DisplayName) v$($spec.Version)") {
        $stageTemp = Join-Path ([System.IO.Path]::GetTempPath()) ("boobyte-install-" + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $stageTemp -Force | Out-Null
        try {
            $zipPath = Join-Path $stageTemp $zipName
            Invoke-VerifiedDownload -Url $spec.Url -DestPath $zipPath -ExpectedSha256 $spec.Sha256 -Label "$($spec.DisplayName) $zipName"

            $extractStage = Join-Path $stageTemp 'extract'
            New-Item -ItemType Directory -Path $extractStage -Force | Out-Null
            Expand-Archive -LiteralPath $zipPath -DestinationPath $extractStage -Force

            # Handle ZIPs that wrap everything in one single top-level directory cleanly
            $topEntries = @(Get-ChildItem -LiteralPath $extractStage)
            $contentRoot = $extractStage
            if ($topEntries.Count -eq 1 -and $topEntries[0].PSIsContainer -and (-not (Test-Path -LiteralPath (Join-Path $extractStage $spec.Executable)))) {
                $candidateNested = Join-Path $topEntries[0].FullName $spec.Executable
                if (Test-Path -LiteralPath $candidateNested) {
                    $contentRoot = $topEntries[0].FullName
                }
            }

            if (-not (Test-Path -LiteralPath $targetDir)) {
                New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            }
            Get-ChildItem -LiteralPath $contentRoot | Copy-Item -Destination $targetDir -Recurse -Force
            Clear-ZoneIdentifierRecursive -TargetPath $targetDir

            if (-not (Test-Path -LiteralPath $exePath)) {
                throw "Expected entrypoint not found after extraction: $exePath"
            }

            if (-not $NoShortcut) {
                $lnk = New-UserStartMenuShortcut -ShortcutName $spec.ShortcutName -TargetPath $exePath -WorkingDir $targetDir -Description "$($spec.DisplayName) ($($spec.Homepage))"
                Write-Pass "Start Menu shortcut created: $lnk"
            }

            if ($AddToPath) {
                if (-not (Test-Path -LiteralPath $binDir)) { New-Item -ItemType Directory -Path $binDir -Force | Out-Null }
                $shimFile = Join-Path $binDir ("$($spec.ShimName).cmd")
                $shimBody = "@echo off`r`n`"$exePath`" %*`r`n"
                $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
                [System.IO.File]::WriteAllText($shimFile, $shimBody, $utf8NoBom)
                $pathAdded = Add-UserPathEntry -BinDir $binDir
                Write-Pass "User PATH shim ready: $shimFile (PATH updated=$pathAdded)"
            }

            Write-Pass "$($spec.DisplayName) v$($spec.Version) installed cleanly (non-admin)."
            $installedTargets += $exePath
        } finally {
            Remove-Item -LiteralPath $stageTemp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    if ($appId -eq 'vox' -and (-not $SkipVoxModel)) {
        $voxModelsDir = Join-Path $InstallRoot 'Vox Host\models'
        [void](Install-VoxWhisperModel -ModelsDir $voxModelsDir -Force:$ForceVoxModel)
    }
}

if ($Launch -and $installedTargets.Count -gt 0) {
    foreach ($t in $installedTargets) {
        if (Test-ShouldProceed -Target $t -Action 'Launch installed BooByte application') {
            Start-Process -FilePath $t -WorkingDirectory (Split-Path $t -Parent)
            Write-Pass "Launched: $t"
        }
    }
}

Write-Host ""
Write-Pass "BooByte installation step complete ($($selectedApps.Count) selected)."
