[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
# Set below while this test runs the unsafe entry points. Seeing it here means
# one of them got past its guard into a build, which runs this test again:
# stop now rather than recurse until the CI time limit.
if ($env:SWIFTDECK_RELEASE_SAFETY_PROBE) { throw 'Test-ReleaseSafety.ps1 was started by its own guard probe: a guard let a build through.' }
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts\Common.ps1')
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts\ReleaseSafety.ps1')
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('swiftdeck-release-test-' + [guid]::NewGuid().ToString('N'))
$count = 0
function Assert-Test { param([bool]$Condition, [string]$Message); if (-not $Condition) { throw $Message }; $script:count++ }
function Expect-Failure { param([scriptblock]$Action, [string]$Message); $failed = $false; try { $null = & $Action } catch { $failed = $true }; Assert-Test $failed $Message }
$version = '9.8.7'
$commit = 'a' * 40
$digest = 'b' * 64
$provenance = [pscustomobject]@{ commit = $commit; sourceDigest = $digest; testsPassed = $true; workingTreeDirty = $false }
$script:signatureStatus = 'Valid'
$script:hasTimestamp = $true
$script:signer = 'fixture-signer'
function Get-AuthenticodeSignature {
    param([string]$LiteralPath)
    [pscustomobject]@{ Status = $script:signatureStatus; SignerCertificate = [pscustomobject]@{ Thumbprint = $script:signer }; TimeStamperCertificate = $(if ($script:hasTimestamp) { [pscustomobject]@{ Thumbprint = 'fixture-timestamp' } } else { $null }) }
}
function Reset-Set {
    param([string]$Directory)
    $names = @(Get-SuiteArtifactNames $version)
    [IO.File]::WriteAllText((Join-Path $Directory $names[0]), 'installer-fixture')
    Write-SuiteReleaseMetadata $Directory $version $provenance -Signed
}
try {
    New-Item -ItemType Directory -Path $fixture | Out-Null
    $stage = Join-Path $fixture 'stage'
    New-Item -ItemType Directory -Path $stage | Out-Null
    Reset-Set $stage
    $null = Assert-SuiteRelease $stage $version $commit $digest -RequireClean
    Assert-Test $true 'Valid fixture set must pass.'
    $names = @(Get-SuiteArtifactNames $version)
    $setup = Join-Path $stage $names[0]
    Assert-Test ($names.Count -eq 1) 'Official set must contain exactly one installer.'
    $exe = Join-Path $fixture 'missing-upload-fixture.exe'
    [IO.File]::WriteAllText($exe, 'non-public-fixture')
    Expect-Failure { Assert-SuiteRelease $stage $version ('c' * 40) $digest } 'Wrong commit accepted.'
    Expect-Failure { Assert-SuiteRelease $stage $version $commit ('c' * 64) } 'Wrong source digest accepted.'
    $provenance.testsPassed = $false; Write-SuiteReleaseMetadata $stage $version $provenance -Signed
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Skipped test gate accepted.'
    $provenance.testsPassed = $true; $provenance.workingTreeDirty = $true; Write-SuiteReleaseMetadata $stage $version $provenance -Signed
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest -RequireClean } 'Dirty publication accepted.'
    $provenance.workingTreeDirty = $false; Reset-Set $stage
    $script:signatureStatus = 'NotSigned'
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Unsigned executable accepted.'
    $script:signatureStatus = 'Valid'; $script:hasTimestamp = $false
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Missing timestamp accepted.'
    $script:hasTimestamp = $true; $script:signer = 'other-signer'
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Changed signer accepted.'
    $script:signer = 'fixture-signer'
    $draft = Find-SuiteReleaseByTag '[[{"tag_name":"v0","draft":false}],[{"tag_name":"v9.8.7","draft":true}]]' 'v9.8.7'
    Assert-Test ($draft.draft -eq $true) 'Draft on a later page was not found.'
    Assert-Test ($null -eq (Find-SuiteReleaseByTag '[[{"tag_name":"v0"}]]' 'v9.8.7')) 'Absent release was invented.'
    Expect-Failure { Find-SuiteReleaseByTag '[[{"tag_name":"v9.8.7"}],[{"tag_name":"v9.8.7"}]]' 'v9.8.7' } 'Duplicate remote release accepted.'
    Add-Content -LiteralPath $setup 'tampered'
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Tampered installer accepted.'
    Reset-Set $stage
    $manifestPath = Join-Path $stage 'build-manifest.json'
    $extraManifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $extraManifest.artifacts = @($extraManifest.artifacts) + @($extraManifest.artifacts[0])
    [IO.File]::WriteAllText($manifestPath, ($extraManifest | ConvertTo-Json -Depth 8), [Text.UTF8Encoding]::new($false))
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Duplicate installer metadata accepted.'
    Reset-Set $stage
    [IO.File]::WriteAllText((Join-Path $stage 'obsolete-alias.exe'), 'extra-public-file')
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Unexpected public file accepted.'
    Remove-Item -LiteralPath (Join-Path $stage 'obsolete-alias.exe')
    Reset-Set $stage
    Add-Content -LiteralPath (Join-Path $stage 'SHA256SUMS.txt') 'extra'
    Expect-Failure { Assert-SuiteRelease $stage $version $commit $digest } 'Extra checksum entry accepted.'
    Reset-Set $stage
    $remote = @([pscustomobject]@{ name = $names[0]; size = (Get-Item -LiteralPath $setup).Length; digest = 'sha256:' + (Get-FileHash -LiteralPath $setup).Hash.ToLowerInvariant(); state = 'uploaded' })
    $missing = @(Get-SuiteMissingAssets @($setup, $exe) $remote)
    Assert-Test ($missing.Count -eq 1 -and $missing[0] -eq $exe) 'Resume must return only missing assets.'
    $remote[0].digest = 'sha256:' + ('0' * 64)
    Expect-Failure { Get-SuiteMissingAssets @($setup) $remote } 'Remote digest conflict accepted.'
    Expect-Failure { Get-SuiteMissingAssets @($setup) @([pscustomobject]@{ name = $names[0]; size = 17 }) } 'Missing remote digest accepted.'
    Expect-Failure { Get-SuiteMissingAssets @($setup) @([pscustomobject]@{ name = $names[0]; size = (Get-Item -LiteralPath $setup).Length; digest = 'sha256:' + (Get-FileHash -LiteralPath $setup).Hash.ToLowerInvariant(); state = 'pending' }) } 'Pending remote state accepted.'
    $release = Join-Path $fixture 'release'
    New-Item -ItemType Directory -Path $release | Out-Null
    [IO.File]::WriteAllText((Join-Path $release 'previous.txt'), 'previous-release')
    [IO.File]::WriteAllText((Join-Path $release $names[0]), 'different-official-installer')
    Expect-Failure { Move-SuiteRelease $fixture $stage $release { param($path) Assert-SuiteRelease $path $version $commit $digest } } 'Existing versioned artifact collision accepted.'
    Assert-Test ((Get-Content -LiteralPath (Join-Path $release $names[0]) -Raw) -eq 'different-official-installer') 'Collision changed original official bytes.'
    Remove-Item -LiteralPath (Join-Path $release $names[0])
    Expect-Failure { Move-SuiteRelease $fixture $stage $release { throw 'injected verification failure' } } 'Verification failure did not stop promotion.'
    Assert-Test ((Get-Content -LiteralPath (Join-Path $release 'previous.txt') -Raw) -eq 'previous-release') 'Verification failure changed official files.'
    $collisionSource = Join-Path $fixture 'collision-source'
    $collisionDestination = Join-Path $fixture 'collision-destination'
    New-Item -ItemType Directory -Path $collisionSource, $collisionDestination | Out-Null
    Expect-Failure { Move-SuiteDirectory $collisionSource $collisionDestination } 'Existing archive destination was accepted.'
    Assert-Test (Test-Path -LiteralPath $collisionSource) 'Archive collision changed source.'
    $directoryMover = ${function:Move-SuiteDirectory}
    $script:failStage = $stage
    function Move-SuiteDirectory {
        param([string]$LiteralPath, [string]$Destination)
        if ($LiteralPath -eq $script:failStage) { throw 'Injected final rename failure.' }
        [IO.Directory]::Move($LiteralPath, $Destination)
    }
    Expect-Failure { Move-SuiteRelease $fixture $stage $release { param($path) Assert-SuiteRelease $path $version $commit $digest } } 'Injected rename failure did not stop.'
    Assert-Test ((Get-Content -LiteralPath (Join-Path $release 'previous.txt') -Raw) -eq 'previous-release') 'Rename failure did not restore old official files.'
    Assert-Test (Test-Path -LiteralPath (Join-Path $stage $names[0])) 'Rename failure lost diagnostic stage.'
    Set-Item Function:\Move-SuiteDirectory -Value $directoryMover
    Move-SuiteRelease $fixture $stage $release { param($path) Assert-SuiteRelease $path $version $commit $digest }
    Assert-Test (Test-Path -LiteralPath (Join-Path $release $names[0])) 'Successful promotion missing new files.'
    $archived = @(Get-ChildItem -LiteralPath (Join-Path $fixture 'build\release-history') -Filter 'previous.txt' -File -Recurse)
    Assert-Test ($archived.Count -eq 1 -and (Get-Content -LiteralPath $archived[0].FullName -Raw) -eq 'previous-release') 'Previous release was not preserved.'
    Expect-Failure { Move-SuiteRelease $fixture $release $release { } } 'Stage equal to release accepted.'
    Expect-Failure { Move-SuiteRelease $fixture $fixture $release { } } 'Ancestor stage accepted.'
    Expect-Failure { Move-SuiteRelease $fixture (Join-Path ([IO.Path]::GetTempPath()) 'outside') $release { } } 'Outside repository stage accepted.'
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $installerText = Get-Content -LiteralPath (Join-Path $repoRoot 'installer\setup.iss') -Raw
    $outputMatch = [regex]::Match($installerText, '(?m)^OutputBaseFilename=(.+)$')
    $outputName = $outputMatch.Groups[1].Value.Trim().Replace('{#MyAppVersion}', $version) + '.exe'
    Assert-Test ($outputName -ceq $names[0]) 'Installer output and signed artifact name differ.'
    $signText = Get-Content -LiteralPath (Join-Path $repoRoot 'scripts\sign.ps1') -Raw
    Assert-Test ($signText -match '\$setup = Join-Path \$stagePath "App02_SwiftDeck_Setup_v\$version\.exe"') 'Signer expects a historical installer name.'
    foreach ($scriptFile in @('build.ps1', 'sign.ps1', 'publish.ps1', 'release.ps1', 'ReleaseSafety.ps1', 'Verify-UpdateInstaller.ps1')) {
        $tokens = $null; $errors = $null
        $null = [Management.Automation.Language.Parser]::ParseFile((Join-Path $repoRoot "scripts\$scriptFile"), [ref]$tokens, [ref]$errors)
        Assert-Test ($errors.Count -eq 0) "PowerShell syntax failed: $scriptFile"
    }
    $signText = Get-Content -LiteralPath (Join-Path $repoRoot 'scripts\sign.ps1') -Raw
    Assert-Test ($signText -notmatch '--clobber|release delete|Start-Service') 'Unsafe signing/publication operation restored.'
    $signCodeOnly = (($signText -split "`r?`n") | Where-Object { $_ -notmatch '^\s*#' }) -join "`n"
    Assert-Test ($signCodeOnly -notmatch '\.GetNewClosure\(\)') 'sign.ps1 uses GetNewClosure(), which hides dot-sourced Common/ReleaseSafety functions in a fresh PowerShell session.'
    $probeScriptPath = Join-Path $fixture 'probe-sign-scope.ps1'
    $probeScriptBody = @'
param([string]$CommonPath, [string]$SafetyPath, [string]$ProjectRoot)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. $CommonPath
. $SafetyPath
$script:projectRoot = $ProjectRoot
$script:version = '1.5.2'
$validation = { param($directory) "$directory|$($script:version)|$(Get-GitHeadCommit $script:projectRoot)|$(Get-SuiteSourceDigest $script:projectRoot)" }
function Invoke-Probe { param([scriptblock]$Validate); & $Validate 'stage' }
$out = Invoke-Probe $validation
if ($out -notmatch '^stage\|1\.5\.2\|[0-9a-f]{40}\|[0-9a-f]{64}$') { throw "Unexpected validation output: $out" }
'@
    [IO.File]::WriteAllText($probeScriptPath, $probeScriptBody, [Text.UTF8Encoding]::new($false))
    $scopeRes = Invoke-Native powershell.exe @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $probeScriptPath, (Join-Path $repoRoot 'scripts\Common.ps1'), (Join-Path $repoRoot 'scripts\ReleaseSafety.ps1'), $repoRoot) -MergeStdErr
    Assert-Test ($scopeRes.ExitCode -eq 0) "Fresh PowerShell script-scope validation failed: $($scopeRes.Text)"
    $buildText = Get-Content -LiteralPath (Join-Path $repoRoot 'scripts\build.ps1') -Raw
    Assert-Test ($buildText -notmatch 'C:\\Dev\\GitHub\\06_Stepwise') 'Cross-project tool path restored.'
    $publishText = Get-Content -LiteralPath (Join-Path $repoRoot 'scripts\publish.ps1') -Raw
    Assert-Test ($publishText -notmatch 'Move-SuiteRelease|& \(Join-Path \$PSScriptRoot ["'']build\.ps1') 'Publication rebuilds or promotes local assets.'
    Assert-Test ($publishText -match "--repo" -and $publishText -match 'Assert-SuiteOrigin') 'Publication does not pin and validate its repository.'
    Assert-Test ($publishText -match '--draft' -and $publishText.IndexOf('Get-SuiteMissingAssets') -lt $publishText.LastIndexOf('--draft=false')) 'Publication exposes an unverified upload set.'
    $invokeGitOriginal = ${function:Invoke-Git}
    try {
        function Invoke-Git { param([string]$RepoRoot, [string[]]$Arguments, [switch]$Checked); [pscustomobject]@{ StdOut = @('https://github.com/KwangBeomPark/EXPECTED.git') } }
        Assert-SuiteOrigin $repoRoot 'KwangBeomPark/EXPECTED'
        Assert-Test $true 'Matching explicit origin rejected.'
        Expect-Failure { Assert-SuiteOrigin $repoRoot 'KwangBeomPark/DIFFERENT' } 'Wrong publication origin accepted.'
    } finally { Set-Item Function:\Invoke-Git -Value $invokeGitOriginal }
    # release\ is git-ignored, so a fresh checkout (CI) has none. There the
    # guard must not create it; where it exists, it must not change anything
    # in it: the root's kind, and every entry below it, hidden ones included.
    function Get-OfficialSnapshot {
        param([string]$Path)
        if (-not (Test-Path -LiteralPath $Path)) { return '<absent>' }
        $root = Get-Item -LiteralPath $Path -Force
        if (-not $root.PSIsContainer) { return "<file>:$((Get-FileHash -LiteralPath $root.FullName).Hash)" }
        $prefix = $root.FullName.TrimEnd('\') + '\'
        $entries = @(Get-ChildItem -LiteralPath $root.FullName -Recurse -Force | ForEach-Object {
            $relative = $_.FullName.Substring($prefix.Length)
            if ($_.PSIsContainer) { "dir:$relative" } else { "file:${relative}:$((Get-FileHash -LiteralPath $_.FullName).Hash)" }
        } | Sort-Object)
        return (@('<dir>') + $entries) -join "`n"
    }
    $official = Join-Path $repoRoot 'release'
    $before = Get-OfficialSnapshot $official
    # Each call must be stopped by its own guard. A non-zero exit alone would
    # also pass if the guard were gone and the call failed later, for example
    # on a missing compiler or certificate. A terminating error prints its
    # message as the first error line; the source line shown after it starts
    # with "+", so an exact first-line match cannot be met by quoted code.
    # publish.ps1 also gets -WhatIf: should its guard ever go, a checkout that
    # meets the publication conditions must still not publish from a test.
    $env:SWIFTDECK_RELEASE_SAFETY_PROBE = '1'
    try {
        foreach ($guard in @(
            @{ Arguments = @('-File', (Join-Path $repoRoot 'scripts\build.ps1'), '-OutputDirectory', 'release'); Refusal = 'Local build output must be inside build, dist or out.' },
            @{ Arguments = @('-File', (Join-Path $repoRoot 'scripts\build.ps1'), '-OutputDirectory', 'build\guard-test', '-Publish'); Refusal = 'Use publish.ps1 explicitly after a signed, verified release. build.ps1 never publishes.' },
            @{ Arguments = @('-File', (Join-Path $repoRoot 'scripts\release.ps1'), '-SkipSigning', '-Publish'); Refusal = 'Unsigned builds cannot be published.' },
            @{ Arguments = @('-File', (Join-Path $repoRoot 'scripts\publish.ps1'), '-AllowUnsigned', '-WhatIf'); Refusal = 'Unsigned official publication is prohibited.' },
            @{ Arguments = @('-File', (Join-Path $repoRoot 'scripts\sign.ps1'), '-ReleaseDir', 'build\not-official'); Refusal = 'The official output must be the repository release directory.' }
        )) {
            $result = Invoke-Native powershell.exe (@('-NoProfile', '-ExecutionPolicy', 'Bypass') + $guard.Arguments)
            Assert-Test ($result.ExitCode -ne 0) 'An unsafe entry point was accepted.'
            $errorLines = @($result.StdErr)
            $firstError = if ($errorLines.Count -gt 0) { $errorLines[0] } else { '' }
            Assert-Test ($firstError -ceq $guard.Refusal) "An unsafe entry point was not stopped by its guard: $($guard.Refusal)"
        }
    } finally {
        Remove-Item Env:\SWIFTDECK_RELEASE_SAFETY_PROBE -ErrorAction SilentlyContinue
    }
    $after = Get-OfficialSnapshot $official
    Assert-Test ($before -ceq $after) 'Safety guard checks created or changed official assets.'
    Write-Host "Release safety: $count assertions passed (mock signatures; no signing or publication)."
} finally {
    if (Test-Path Function:\Move-SuiteDirectory) { Remove-Item Function:\Move-SuiteDirectory }
    $resolved = [IO.Path]::GetFullPath($fixture)
    $tempPrefix = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\'
    if ($resolved.StartsWith($tempPrefix, [StringComparison]::OrdinalIgnoreCase) -and (Split-Path -Leaf $resolved) -match '^swiftdeck-release-test-[0-9a-f]{32}$') { Remove-Item -LiteralPath $resolved -Recurse -Force }
}
