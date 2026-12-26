# scripts/static-check.ps1 - Static quality and contract checks for SwiftDeck
[CmdletBinding()]
param(
    [string]$AutoHotkeyPath = $env:AUTOHOTKEY_EXE_PATH
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot "Common.ps1")

$repoRoot = Split-Path -Parent $PSScriptRoot
$failures = [Collections.Generic.List[string]]::new()

function Assert-Project {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) {
        $script:failures.Add($Message)
    }
}

Write-Host "Running static checks for SwiftDeck..." -ForegroundColor Cyan

# 1. PowerShell Script Syntax Verification
$psScripts = @(
    (Get-ChildItem -Path $PSScriptRoot -Filter "*.ps1" -File | Sort-Object Name | Select-Object -ExpandProperty FullName)
    (Get-ChildItem -Path (Join-Path $repoRoot "tests") -Filter "*.ps1" -File | Sort-Object Name | Select-Object -ExpandProperty FullName)
)
foreach ($scriptPath in $psScripts) {
    if (Test-Path -LiteralPath $scriptPath) {
        $tokens = $null
        $parseErrors = $null
        $null = [Management.Automation.Language.Parser]::ParseFile($scriptPath, [ref]$tokens, [ref]$parseErrors)
        Assert-Project ($parseErrors.Count -eq 0) "PowerShell syntax errors in $scriptPath"
    }
}

# 1.1 Git Attributes and EOL Policy Verification
$gitAttributesPath = Join-Path $repoRoot ".gitattributes"
$gitAttributes = if (Test-Path -LiteralPath $gitAttributesPath -PathType Leaf) { Get-Content -Raw -LiteralPath $gitAttributesPath } else { "" }
Assert-Project ($gitAttributes -match '(?m)^\*\s+text=auto\s+eol=lf') ".gitattributes must exist and pin '* text=auto eol=lf'."

# 2. Main Script Version and Directive Consistency
$mainPath = Join-Path $repoRoot "src\SwiftDeck.ahk"
$mainText = Get-Content -Raw -LiteralPath $mainPath
$appVersion = $null
if ($mainText -match 'global g_appVersion\s*:=\s*"([^"]+)"') {
    $appVersion = $Matches[1]
}
Assert-Project ($null -ne $appVersion) "g_appVersion is missing in src\SwiftDeck.ahk."

$fileVersion = $null
if ($mainText -match ';@Ahk2Exe-SetVersion\s+(\d+\.\d+\.\d+\.\d+)') {
    $fileVersion = $Matches[1]
}
Assert-Project ($null -ne $fileVersion) "Ahk2Exe file version directive is missing in src\SwiftDeck.ahk."

if ($null -ne $appVersion -and $null -ne $fileVersion) {
    Assert-Project ($fileVersion -eq "$appVersion.0") "g_appVersion ($appVersion) and file version ($fileVersion) do not match."
}

# 2.1 Places that repeat the version, so that a bump cannot miss one
if ($null -ne $appVersion) {
    $versionPlaces = [ordered]@{
        'installer\setup.iss' = '(?m)^\s*#define\s+MyAppVersion\s+"([^"]+)"'
        'README.md'           = 'App02_SwiftDeck_Setup_v(\d+\.\d+\.\d+)\.exe'
        'README.ko.md'        = 'App02_SwiftDeck_Setup_v(\d+\.\d+\.\d+)\.exe'
    }
    foreach ($place in $versionPlaces.Keys) {
        $placeText = [IO.File]::ReadAllText((Join-Path $repoRoot $place), [Text.Encoding]::UTF8)
        $found = @([regex]::Matches($placeText, $versionPlaces[$place]))
        Assert-Project ($found.Count -gt 0) "No version found in $place."
        foreach ($match in $found) {
            Assert-Project ($match.Groups[1].Value -eq $appVersion) "$place says $($match.Groups[1].Value), but g_appVersion is $appVersion."
        }
    }
}

# 2.2 Relative links and images in the documents
$docFiles = @(Get-ChildItem -LiteralPath $repoRoot -Filter '*.md' -File | Where-Object { $_.Name -match '^(README|CHANGELOG|RELEASE_)' }) +
    @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'docs') -Filter '*.md' -File -Recurse)
foreach ($doc in $docFiles) {
    $docText = [IO.File]::ReadAllText($doc.FullName, [Text.Encoding]::UTF8)
    # Code samples may show link syntax that is not a link.
    $docText = $docText -replace '(?ms)^```.*?^```', '' -replace '`[^`\r\n]+`', ''
    foreach ($match in [regex]::Matches($docText, '\]\(([^)#\s]+)|\bsrc="([^"#]+)"')) {
        $target = $match.Groups[1].Value + $match.Groups[2].Value
        if ($target -match '^[a-z][a-z0-9+.-]+:') { continue }
        # Windows PowerShell throws on characters a path cannot hold.
        $exists = $false
        try { $exists = Test-Path -LiteralPath (Join-Path $doc.DirectoryName $target) } catch { $exists = $false }
        Assert-Project $exists "Broken link in $($doc.FullName.Substring($repoRoot.Length + 1)): $target"
    }
}

# 3. SettingsManager Module Verification
Assert-Project ($mainText -match '(?m)^#Include SettingsManager\.ahk') "SettingsManager.ahk is not included in src\SwiftDeck.ahk."
$settingsManagerPath = Join-Path $repoRoot "src\SettingsManager.ahk"
Assert-Project (Test-Path -LiteralPath $settingsManagerPath) "src\SettingsManager.ahk does not exist."
if (Test-Path -LiteralPath $settingsManagerPath) {
    $smText = Get-Content -Raw -LiteralPath $settingsManagerPath
    Assert-Project ($smText -match 'EnsureSettingsMigration\(') "EnsureSettingsMigration is missing in SettingsManager.ahk."
    Assert-Project ($smText -match 'TryReadLocalSetting\(') "TryReadLocalSetting is missing in SettingsManager.ahk."
    Assert-Project ($smText -match 'SafeWriteLocalSetting\(') "SafeWriteLocalSetting is missing in SettingsManager.ahk."
    Assert-Project ($smText -match 'CleanLegacyShortcuts\(') "CleanLegacyShortcuts is missing in SettingsManager.ahk."
}

# 4. Inno Setup Configuration Verification
$setupIssPath = Join-Path $repoRoot "installer\setup.iss"
Assert-Project (Test-Path -LiteralPath $setupIssPath) "installer\setup.iss does not exist."
if (Test-Path -LiteralPath $setupIssPath) {
    $issText = Get-Content -Raw -LiteralPath $setupIssPath
    Assert-Project ($issText -match 'DefaultDirName=\{localappdata\}\\Programs\\SwiftDeck') "Setup DefaultDirName is not set to {localappdata}\Programs\SwiftDeck."
    Assert-Project ($issText -match 'PrivilegesRequired=lowest') "Setup PrivilegesRequired is not set to lowest."
    Assert-Project ($issText -match '\{app\}\\UserSetting.*uninsneveruninstall') "Setup does not preserve {app}\UserSetting directory."
    Assert-Project ($issText -match 'MyAppExeSource') "Setup does not define dynamic MyAppExeSource macro."
}

# 5. AutoHotkey v2 Syntax Validation
$explicitAhk = $PSBoundParameters.ContainsKey('AutoHotkeyPath') -or (Test-Path env:AUTOHOTKEY_EXE_PATH)
$baseAhk = $null
if ($explicitAhk) {
    if (-not [string]::IsNullOrWhiteSpace($AutoHotkeyPath) -and (Test-Path -LiteralPath $AutoHotkeyPath -PathType Leaf)) {
        $baseAhk = $AutoHotkeyPath
    } else {
        Assert-Project $false "Specified AutoHotkey64.exe was not found: '$AutoHotkeyPath'"
    }
} else {
    $ahkCandidates = @(
        "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe",
        (Join-Path $env:LOCALAPPDATA "Programs\AutoHotkey\v2\AutoHotkey64.exe")
    )
    $baseAhk = $ahkCandidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if ($null -eq $baseAhk) {
        if ($env:GITHUB_ACTIONS -eq "true") {
            Assert-Project $false "AutoHotkey64.exe was not found in CI for /Validate."
        } else {
            Write-Warning "AutoHotkey64.exe not found for syntax validation."
        }
    }
}
if ($null -ne $baseAhk) {
    Write-Host "  Using AutoHotkey: $baseAhk"
    $validateRes = Invoke-Native $baseAhk @("/ErrorStdOut", "/Validate", $mainPath)
    $validateDetail = if ($validateRes.StdOut -or $validateRes.StdErr) { " ($($validateRes.StdOut + $validateRes.StdErr))" } else { "" }
    Assert-Project ($validateRes.ExitCode -eq 0) "AutoHotkey syntax validation failed for src\SwiftDeck.ahk$validateDetail"
}

# 6. INI Filename Single-Location Check in src\
$srcRoot = Join-Path $repoRoot "src"
$iniRules = @(
    @{ Pattern = 'App02_01FavFolderSetting_v2_DoNotDelete\.ini'; Allowed = 'src\lib\ConfigFiles.ahk' },
    @{ Pattern = 'App02_02HotkeySetting_v2_DoNotDelete\.ini'; Allowed = 'src\lib\ConfigFiles.ahk' },
    @{ Pattern = 'App02_03HotstringSetting_DoNotDelete\.ini'; Allowed = 'src\lib\ConfigFiles.ahk' },
    @{ Pattern = 'App02_04KeyRemap_DoNotDelete\.ini'; Allowed = 'src\lib\ConfigFiles.ahk' },
    @{ Pattern = '\bconfig\.ini\b'; Allowed = 'src\SettingsManager.ahk' }
)
$iniRuleCounts = @{}
foreach ($rule in $iniRules) { $iniRuleCounts[$rule.Pattern] = 0 }
$srcAhkFiles = Get-ChildItem -Path $srcRoot -Recurse -Filter "*.ahk" -File
foreach ($ahkFile in $srcAhkFiles) {
    $rel = $ahkFile.FullName.Substring($repoRoot.Length + 1).Replace('/', '\')
    $codeLines = (Get-Content -LiteralPath $ahkFile.FullName) | Where-Object { $_ -notmatch '^\s*;' }
    $codeText = $codeLines -join "`n"
    foreach ($rule in $iniRules) {
        $hitCount = [regex]::Matches($codeText, $rule.Pattern).Count
        if ($hitCount -gt 0) {
            $iniRuleCounts[$rule.Pattern] += $hitCount
            if ($rel -ne $rule.Allowed) {
                Assert-Project $false "INI filename matching '$($rule.Pattern)' must only appear in $($rule.Allowed), found in $rel"
            }
        }
    }
}
foreach ($rule in $iniRules) {
    Assert-Project ($iniRuleCounts[$rule.Pattern] -eq 1) "INI filename matching '$($rule.Pattern)' must appear exactly once across src\ (found $($iniRuleCounts[$rule.Pattern]))"
}

# 7. Codec Direct-I/O Guard
$codecFiles = @(
    'src\lib\ConfigFolders.ahk',
    'src\lib\ConfigPrompts.ahk',
    'src\lib\ConfigHotstrings.ahk',
    'src\lib\ConfigKeyRemaps.ahk'
)
foreach ($relCodec in $codecFiles) {
    $codecPath = Join-Path $repoRoot $relCodec
    Assert-Project (Test-Path -LiteralPath $codecPath -PathType Leaf) "$relCodec does not exist."
    if (Test-Path -LiteralPath $codecPath -PathType Leaf) {
        $codecCode = ((Get-Content -LiteralPath $codecPath) | Where-Object { $_ -notmatch '^\s*;' }) -join "`n"
        Assert-Project ($codecCode -notmatch '\b(IniRead|IniWrite|IniDelete|FileRead|FileExist|FileOpen|FileAppend|FileDelete|FileMove|FileCopy|DirCreate|DirDelete)\s*\(') `
            "Codec module $relCodec must use ConfigStore helpers instead of direct Ini*/File*/Dir* I/O."
    }
}

# 8. Include Reachability Check from src\SwiftDeck.ahk
$visitedIncludes = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$includeQueue = [Collections.Generic.Queue[string]]::new()
$mainFull = [IO.Path]::GetFullPath($mainPath)
$null = $visitedIncludes.Add($mainFull)
$includeQueue.Enqueue($mainFull)
while ($includeQueue.Count -gt 0) {
    $currentFile = $includeQueue.Dequeue()
    $currentDir = Split-Path -Parent $currentFile
    $relCurrent = $currentFile.Substring($repoRoot.Length + 1).Replace('/', '\')
    $lines = Get-Content -LiteralPath $currentFile
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*#Include(?:Again)?\s+(\*i\s+)?(.+?)\s*(?:;.*)?$') {
            $isOptional = [bool]$Matches[1]
            $incTarget = $Matches[2].Trim().Trim('"').Trim("'")
            if ($incTarget -match '^<.*>$') { continue }
            $candidate = if ([IO.Path]::IsPathRooted($incTarget)) { $incTarget } else { Join-Path $currentDir $incTarget }
            $resolved = [IO.Path]::GetFullPath($candidate)
            if (Test-Path -LiteralPath $resolved -PathType Leaf) {
                if ($visitedIncludes.Add($resolved)) {
                    $includeQueue.Enqueue($resolved)
                }
            } elseif (-not $isOptional) {
                Assert-Project $false "Missing #Include target '$incTarget' in ${relCurrent}:$($i + 1)"
            }
        }
    }
}
foreach ($ahkFile in $srcAhkFiles) {
    $fullPath = [IO.Path]::GetFullPath($ahkFile.FullName)
    if (-not $visitedIncludes.Contains($fullPath)) {
        Write-Warning "Unreferenced .ahk file under src/: $($ahkFile.FullName.Substring($repoRoot.Length + 1))"
    }
}

if ($failures.Count -gt 0) {
    foreach ($failure in $failures) {
        [Console]::Error.WriteLine("FAIL: $failure")
    }
    exit 1
}

Write-Host "SwiftDeck static checks: ALL PASSED" -ForegroundColor Green
