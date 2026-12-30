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
        'README.pl.md'        = 'App02_SwiftDeck_Setup_v(\d+\.\d+\.\d+)\.exe'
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

# 2.2 Relative links, images and heading links in the documents
$docFiles = @(Get-ChildItem -LiteralPath $repoRoot -Filter '*.md' -File | Where-Object { $_.Name -match '^(README|CHANGELOG|RELEASE_)' }) +
    @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'docs') -Filter '*.md' -File -Recurse)
# Windows ignores case in file names, GitHub does not: compare every part with the name on disk.
function Test-ExactPath([string]$Path) {
    try {
        $full = [IO.Path]::GetFullPath($Path).TrimEnd('\')
        while ($full.Length -gt $repoRoot.Length) {
            $parent = [IO.Path]::GetDirectoryName($full)
            $names = @([IO.Directory]::GetFileSystemEntries($parent) | ForEach-Object { [IO.Path]::GetFileName($_) })
            if (-not ([string[]]$names).Contains([IO.Path]::GetFileName($full))) { return $false }
            $full = $parent
        }
        return $true
    } catch { return $false }
}
# The names GitHub gives the headings: lower case, punctuation and emoji dropped, spaces to hyphens.
# The invisible U+FE0F and U+200D inside an emoji stay, so a link to such a heading needs %EF%B8%8F or %E2%80%8D.
function Get-HeadingAnchors([string]$Path) {
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) -replace '(?ms)^```.*?^```', ''
    $list = New-Object 'System.Collections.Generic.List[string]'
    foreach ($heading in [regex]::Matches($text, '(?m)^#{1,6}[ \t]+(.+?)[ \t#]*\r?$')) {
        $list.Add((($heading.Groups[1].Value.ToLowerInvariant() -replace '[^\p{L}\p{M}\p{N}\p{Pc}\u200D\- ]', '') -replace ' ', '-'))
    }
    return , $list
}
$rawAddress = 'https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/'
foreach ($doc in $docFiles) {
    $docName = $doc.FullName.Substring($repoRoot.Length + 1)
    $docText = [IO.File]::ReadAllText($doc.FullName, [Text.Encoding]::UTF8)
    # Code samples may show link syntax that is not a link.
    $docText = $docText -replace '(?ms)^```.*?^```', '' -replace '`[^`\r\n]+`', ''
    foreach ($match in [regex]::Matches($docText, '\]\(([^)\s]+)|\b(?:src|href)="([^"]+)"')) {
        $target = $match.Groups[1].Value + $match.Groups[2].Value
        # A click on a github.com address of a PowerPoint file, relative ones included, ends in
        # "Error loading page": GitHub opens it as a page. Only the raw address downloads it.
        $fromRoot = $target.StartsWith($rawAddress, [StringComparison]::Ordinal)
        if ($fromRoot) { $target = $target.Substring($rawAddress.Length) }
        Assert-Project ($fromRoot -or $target -notmatch '\.pptx?(?:[?#]|$)') "PowerPoint link in $docName must start with ${rawAddress}: $target"
        if ($target -match '^[a-z][a-z0-9+.-]+:') { continue }
        $path, $anchor = $target -split '#', 2
        $path = [Uri]::UnescapeDataString(($path -replace '\?.*$', ''))
        $file = $doc.FullName
        if ($path) {
            $file = Join-Path $(if ($fromRoot) { $repoRoot } else { $doc.DirectoryName }) $path
            $exists = Test-ExactPath $file
            Assert-Project $exists "Broken link in ${docName}: $target"
            if (-not $exists) { continue }
        }
        # List.Contains compares character by character; -contains skips invisible ones.
        if ($anchor -and $file -like '*.md') {
            Assert-Project (Get-HeadingAnchors $file).Contains([Uri]::UnescapeDataString($anchor)) "Broken heading link in ${docName}: $target"
        }
    }
}

# 2.3 The README has the same sections in every language, so a translation cannot fall behind unnoticed.
$readmeOutlines = [ordered]@{}
foreach ($readme in 'README.md', 'README.ko.md', 'README.pl.md') {
    $readmeText = [IO.File]::ReadAllText((Join-Path $repoRoot $readme), [Text.Encoding]::UTF8) -replace '(?ms)^```.*?^```', ''
    $readmeOutlines[$readme] = @([regex]::Matches($readmeText, '(?m)^(#{1,6})[ \t]') | ForEach-Object { $_.Groups[1].Value.Length }) -join ' '
}
foreach ($readme in 'README.ko.md', 'README.pl.md') {
    Assert-Project ($readmeOutlines[$readme] -eq $readmeOutlines['README.md']) "$readme does not have the same sections as README.md (heading levels: $($readmeOutlines[$readme]) / $($readmeOutlines['README.md']))."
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

# 9. In-app manual: every language explains the same things
# The text of one language is easy to update without the others, so every language must
# have the same number of lines, and each line must name the same keys, buttons and tags.
$manualText = [IO.File]::ReadAllText((Join-Path $repoRoot 'src\lib\Manual.ahk'), [Text.Encoding]::UTF8).Replace("`r`n", "`n")

$manualLangs = @([regex]::Matches([regex]::Match($manualText, '(?s)supportedLanguages := Map\((.*?)\)').Groups[1].Value, '"([A-Z]{2})"') | ForEach-Object { $_.Groups[1].Value })
Assert-Project ($manualLangs.Count -ge 14 -and @($manualLangs | Sort-Object -Unique).Count -eq $manualLangs.Count) "The supported manual languages are missing or repeated in src\lib\Manual.ahk."
# Both drop-down maps must pair each language with its position in that list.
$codeToIndex = @(for ($i = 0; $i -lt $manualLangs.Count; $i++) { '"{0}", {1}' -f $manualLangs[$i], ($i + 1) }) -join ', '
$indexToCode = @(for ($i = 0; $i -lt $manualLangs.Count; $i++) { '{1}, "{0}"' -f $manualLangs[$i], ($i + 1) }) -join ', '
Assert-Project ($manualText.Contains("langMapRev := Map($codeToIndex)")) "langMapRev in src\lib\Manual.ahk differs from supportedLanguages."
Assert-Project ($manualText.Contains("langMap := Map($indexToCode)")) "langMap in src\lib\Manual.ahk differs from supportedLanguages."

# What each line must contain, by line number within the part.
$manualTokens = @(
    @{
        2 = 'F1'; 3 = 'F1'; 4 = 'F1'; 5 = '0~9'; 7 = 'Win'; 8 = 'Win|Esc|Nothing'; 9 = 'Win'; 10 = 'Win'; 12 = '_usd|$'; 14 = 'Caps Lock'
    },
    @{
        2 = '[Folders]|[Prompts]'; 3 = '[New]|[Edit]|[Delete]'; 4 = '[Prompts]'; 5 = '{Clipboard}|{Date}|{Time}'
        6 = '[Hotstrings]|[Key Remap]'; 7 = '[Hotstrings]'; 8 = '[Key Remap]'; 9 = '[General]'
        11 = 'Numpad 0~9|Standard 0~9|[Save & Apply Hotkeys (Restarts)]'; 13 = 'Folders|Prompts|Hotstrings|Key Remap'; 14 = 'General|[Save & Apply Hotkeys (Restarts)]'
        15 = '[Backup Saved]'; 16 = '[Catalog]'; 17 = '[Export mine]|[Save as file...]'; 18 = '[Import]|[Add checked to mine]'
    }
)
# Keep General Save button label synchronized with the in-app manual token.
$expectedSaveButtonLabel = 'Save && Apply Hotkeys (Restarts)'
$utilsText = [IO.File]::ReadAllText((Join-Path $repoRoot 'src\lib\Utils.ahk'), [Text.Encoding]::UTF8)
$prefText = [IO.File]::ReadAllText((Join-Path $repoRoot 'src\lib\PreferencesManager.ahk'), [Text.Encoding]::UTF8)
Assert-Project ($utilsText.Contains($expectedSaveButtonLabel)) "src\lib\Utils.ahk UpdateSaveButtonState must match the manual button name ($expectedSaveButtonLabel)."
Assert-Project ($prefText.Contains($expectedSaveButtonLabel)) "src\lib\PreferencesManager.ahk btnSave must match the manual button name ($expectedSaveButtonLabel)."
# The README names these buttons too; compare them with the labels in the source so a renamed button is noticed.
$folderMenuText = [IO.File]::ReadAllText((Join-Path $repoRoot 'src\lib\FolderMenu.ahk'), [Text.Encoding]::UTF8)
$folderMenuLabels = @([regex]::Matches($folderMenuText, 'UniqueMenuLabel\("((?:Load|Refresh) subfolders[^"]*)"') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
Assert-Project (($folderMenuLabels -replace ' .*$' -join ',') -eq 'Load,Refresh') "Expected the Load and Refresh subfolders menu labels in src\lib\FolderMenu.ahk, found: $($folderMenuLabels -join ', ')."
foreach ($readme in 'README.md', 'README.ko.md', 'README.pl.md') {
    $readmeText = [IO.File]::ReadAllText((Join-Path $repoRoot $readme), [Text.Encoding]::UTF8)
    foreach ($label in @($expectedSaveButtonLabel.Replace('&&', '&')) + $folderMenuLabels) {
        Assert-Project ($readmeText.Contains("**$label**")) "$readme does not name the button **$label** as the app shows it."
    }
}
# The one-page slide has less room, so it may leave out the part in brackets.
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
foreach ($lang in 'en', 'ko', 'pl') {
    $zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $repoRoot "docs\manual\SwiftDeck_Manual.$lang.pptx"))
    try {
        $reader = New-Object IO.StreamReader($zip.GetEntry('ppt/slides/slide1.xml').Open(), [Text.Encoding]::UTF8)
        try { $slideXml = $reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
    $slideText = [Net.WebUtility]::HtmlDecode((@([regex]::Matches($slideXml, '<a:t>([^<]*)</a:t>|</a:p>') | ForEach-Object { if ($_.Value -eq '</a:p>') { "`n" } else { $_.Groups[1].Value } }) -join ''))
    foreach ($label in $expectedSaveButtonLabel.Replace('&&', '&'), @($folderMenuLabels -like 'Load*')) {
        $shortLabel = ($label -replace '\s*\(.*$', '')
        Assert-Project ($slideText.Contains($shortLabel)) "docs\manual\SwiftDeck_Manual.$lang.pptx slide 1 does not mention '$shortLabel' as the app shows it."
    }
}
$manualBody = [regex]::Match($manualText, '(?s)\n    GetManualTexts\(langCode\) \{\n(.*?)\n    \}\n').Groups[1].Value
# Reading one branch at a time keeps a broken text from borrowing the next language's.
# Element 0 is empty; after it, language and branch alternate.
$manualBlocks = [regex]::Split($manualBody, '(?m)^        (?:\} else )?(?:if \(langCode == "([A-Z]{2})"\) \{|\{ ; (EN) \(default\))$')
$manualParts = @{}
for ($i = 1; $i + 1 -lt $manualBlocks.Count; $i += 2) {
    $lang = $manualBlocks[$i]
    $fields = @(foreach ($name in 'part1', 'part2') {
        $found = [regex]::Matches($manualBlocks[$i + 1], '(?m)^ +' + $name + ': "\n +\(\n +(.*)\n +\)"')
        Assert-Project ($found.Count -eq 1) "In-app manual $lang must have exactly one $name."
        if ($found.Count -gt 0) { $found[0].Groups[1].Value } else { '' }
    })
    Assert-Project (-not $manualParts.ContainsKey($lang)) "The in-app manual has two texts for $lang."
    $manualParts[$lang] = $fields
}
$foundLangs = @($manualParts.Keys | Sort-Object) -join ','
Assert-Project ($foundLangs -eq (@($manualLangs | Sort-Object) -join ',')) "The in-app manual texts do not match supportedLanguages (found: $foundLangs)."
foreach ($lang in @($manualParts.Keys | Sort-Object)) {
    foreach ($part in 0, 1) {
        $where = "In-app manual $lang part$($part + 1)"
        $lines = @($manualParts[$lang][$part] -split '`n')
        $expectedCount = ($manualTokens[$part].Keys | Measure-Object -Maximum).Maximum
        if ($lines.Count -ne $expectedCount) {
            Assert-Project $false "$where has $($lines.Count) lines; expected $expectedCount."
            continue
        }
        foreach ($number in $manualTokens[$part].Keys) {
            foreach ($token in $manualTokens[$part][$number].Split('|')) {
                Assert-Project ($lines[$number - 1].Contains($token)) "$where line $number does not mention $token."
            }
        }
        if ($part -eq 0) {
            # German keyboards print Strg for Ctrl. Shift and Space are translated, but the
            # symbol menu on line 10 uses the same Space, so the two names must agree.
            Assert-Project ($lines[3] -match 'Ctrl|Strg') "$where line 4 does not mention Ctrl."
            $symbolKey = [regex]::Match($lines[9], '(?:Ctrl|Strg) \+ Win \+ ([^\s)]+)').Groups[1].Value
            Assert-Project ($symbolKey -ne '') "$where line 10 must give the symbol menu hotkey as Ctrl + Win + Space."
            Assert-Project ($lines[8] -cmatch ('(?:Shift|Umschalt|Maj|May.s|Maiusc) \+ Win \+ ' + [regex]::Escape($symbolKey))) "$where line 9 must give the prompt list hotkey as Shift + Win + Space."
        } else {
            Assert-Project ($lines[10].IndexOf('Numpad 0~9') -lt $lines[10].IndexOf('Standard 0~9')) "$where line 11 must change Numpad 0~9 to Standard 0~9."
            Assert-Project ($lines[3] -match '^\D*1\D+3\D+4\D*$') "$where line 4 must say slots 1 to 3 hold samples and slot 4 is empty."
        }
    }
}

if ($failures.Count -gt 0) {
    foreach ($failure in $failures) {
        [Console]::Error.WriteLine("FAIL: $failure")
    }
    exit 1
}

Write-Host "SwiftDeck static checks: ALL PASSED" -ForegroundColor Green
