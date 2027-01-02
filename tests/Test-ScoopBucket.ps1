#Requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$VerifyUrls
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$InstallPs1 = Join-Path $RepoRoot 'install.ps1'
$BucketDir = Join-Path $RepoRoot 'bucket'

Write-Host '=== 1. PowerShell AST Parse Check ===' -ForegroundColor Cyan
$psFiles = @(Get-ChildItem -LiteralPath $RepoRoot -Recurse -Filter '*.ps1' -File)
foreach ($pf in $psFiles) {
    $tokens = $null
    $errs = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($pf.FullName, [ref]$tokens, [ref]$errs)
    if ($errs -and $errs.Count -gt 0) {
        $errs | Format-Table -AutoSize
        throw "PowerShell AST parse failed on $($pf.FullName)"
    }
}
Write-Host "Parsed $($psFiles.Count) PowerShell script(s) with 0 AST errors." -ForegroundColor Green

Write-Host '=== 2. Scoop Manifests & SHA256SUMS Schema Check ===' -ForegroundColor Cyan
$manifests = @(Get-ChildItem -LiteralPath $BucketDir -Filter '*.json' -File | Sort-Object Name)
if ($manifests.Count -ne 5) {
    throw "Expected 5 Scoop manifests in $BucketDir, found $($manifests.Count)."
}
foreach ($mf in $manifests) {
    $j = Get-Content -LiteralPath $mf.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    $url = if ($j.PSObject.Properties['url'] -and $j.url) { [string]$j.url } elseif ($j.architecture -and $j.architecture.'64bit') { [string]$j.architecture.'64bit'.url } else { '' }
    $hash = if ($j.PSObject.Properties['hash'] -and $j.hash) { [string]$j.hash } elseif ($j.architecture -and $j.architecture.'64bit') { [string]$j.architecture.'64bit'.hash } else { '' }
    if (-not $j.version -or -not $url -or ($hash -notmatch '^[0-9a-f]{64}$')) {
        throw "Manifest $($mf.Name) has invalid version, url, or 64-hex sha256 hash."
    }
    if (-not $j.autoupdate -or -not $j.autoupdate.hash -or ([string]$j.autoupdate.hash.url -ne '$baseurl/SHA256SUMS.txt')) {
        throw "Manifest $($mf.Name) missing autoupdate.hash.url = '`$baseurl/SHA256SUMS.txt'."
    }
    Write-Host ("  [OK] {0,-22} v{1,-8} sha256={2}... (SHA256SUMS.txt format)" -f $mf.Name, $j.version, $hash.Substring(0, 12)) -ForegroundColor Green
}

Write-Host '=== 3. Zero Em/En Dash Repository Guardrail ===' -ForegroundColor Cyan
$textExts = @('.ps1', '.json', '.md', '.yml', '.yaml', '.txt')
$allText = @(Get-ChildItem -LiteralPath $RepoRoot -Recurse -File | Where-Object {
    $_.FullName -notlike '*\.git\*' -and ($textExts -contains $_.Extension.ToLowerInvariant())
})
$dashViolations = 0
foreach ($tf in $allText) {
    $content = [System.IO.File]::ReadAllText($tf.FullName, [System.Text.Encoding]::UTF8)
    if ($content.IndexOf([char]0x2014) -ge 0 -or $content.IndexOf([char]0x2013) -ge 0) {
        Write-Host "  DASH VIOLATION: $($tf.FullName)" -ForegroundColor Red
        $dashViolations++
    }
}
if ($dashViolations -gt 0) {
    throw "Found $dashViolations file(s) containing forbidden U+2014/U+2013 dashes."
}
Write-Host "Verified $($allText.Count) repo files: 0 U+2014/U+2013 dashes." -ForegroundColor Green

Write-Host '=== 4. install.ps1 -Doctor Dry-Run Check ===' -ForegroundColor Cyan
$docArgs = @('-Doctor', '-Json')
if ($VerifyUrls) { $docArgs += '-VerifyUrls' }
$rawDoc = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $InstallPs1 @docArgs
if ($LASTEXITCODE -ne 0) {
    throw "install.ps1 -Doctor exited with code $LASTEXITCODE"
}
$docJson = ($rawDoc -join "`n") | ConvertFrom-Json
if (-not $docJson.ok -or $docJson.appCount -ne 5 -or $docJson.failures -ne 0) {
    throw "install.ps1 -Doctor JSON reported failure: $($rawDoc -join ' ')"
}
Write-Host "ALL 5 SCOOP MANIFESTS, SHA256SUMS FORMAT, AST & DOCTOR CHECKS PASSED!" -ForegroundColor Green
