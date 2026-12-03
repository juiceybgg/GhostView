# VHOLUME mod installer (shared by all mods; every mod folder carries an identical copy).
#   Install : add this mod, then rebuild the game's script file with every installed mod compiled together.
#   Remove  : take this mod out, rebuild with the others (or put the original file back if none are left).
#   Check   : build + verify with this mod added, but leave the game exactly as it was (use after a game update).
#   Auto    : Install only if the game updated or this mod is missing; otherwise says "up to date".
# Shared state lives in %LOCALAPPDATA%\VHOLUME-Mods: one copy of the game's original script cache, a copy of each installed
# mod's source (so a rebuild can include it), and the build log. Each mod folder has its own mod.json (name + main class).
param([ValidateSet('Install', 'Remove', 'Check', 'Auto')][string]$Action = 'Install', [switch]$StartGame)
$ErrorActionPreference = 'Stop'
$rel       = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. "$PSScriptRoot\Common.ps1"
$meta      = Get-Content "$rel\mod.json" -Raw | ConvertFrom-Json
$ModName   = [string]$meta.name
$game      = Find-Game $rel
$steamapps = Split-Path (Split-Path $game)
$script    = "$game\VHOLUME\Script"
$bin       = "$game\VHOLUME\Binaries\Win64"
$exe       = "$bin\VHOLUME-Win64-Shipping.exe"
$live      = "$script\PrecompiledScript.Cache"
$kit       = Join-Path $env:LOCALAPPDATA 'VHOLUME-Mods'
$stockDir  = "$kit\stock"
$stock     = "$stockDir\PrecompiledScript.Cache"
$stateFile = "$stockDir\state.json"
$modsDir   = "$kit\mods"
$build     = "$kit\build"
New-Item -ItemType Directory -Force $build, $stockDir, $modsDir | Out-Null
Start-Transcript -Path "$build\build-log.txt" | Out-Null

function Sha($p) { (Get-FileHash $p -Algorithm SHA256).Hash }
function Save-State($s) { $s | ConvertTo-Json | Set-Content $stateFile -Encoding UTF8 }
function Get-BuildId {
    $acf = "$steamapps\appmanifest_4131730.acf"
    if (Test-Path $acf) { $m = [regex]::Match((Get-Content $acf -Raw), '"buildid"\s+"(\d+)"'); if ($m.Success) { return $m.Groups[1].Value } }
    'unknown'
}
function Backup-File([string]$Path, [string]$Why) {
    $d = "$kit\backup\" + (Get-Date -Format 'yyyyMMdd-HHmmss') + "-$Why"
    New-Item -ItemType Directory -Force $d | Out-Null
    Copy-Item $Path $d -Force
    Write-Host "Backed up $(Split-Path $Path -Leaf) to $d"
}
# Main classes of every mod we know about (the registry plus this one): finding any of them means "a mod is installed".
function Known-Classes {
    $c = @('UShufflePercentSubsystem', [string]$meta.cls)
    foreach ($d in (Get-ChildItem $modsDir -Directory -ErrorAction SilentlyContinue)) {
        if (Test-Path "$($d.FullName)\mod.json") { $c += [string]((Get-Content "$($d.FullName)\mod.json" -Raw | ConvertFrom-Json).cls) }
    }
    $c | Select-Object -Unique
}
function Has-Mod($p) {
    $t = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($p))
    foreach ($c in (Known-Classes)) { if ($c -and $t.Contains($c)) { return $true } }
    $false
}

# Is this really the game's original script file? (#31) Another mod may already have changed it: InfiniRace
# patches the whole file in place, and other mods could too. Refuse if another known mod's code is in it, or if
# it is not the original SHA-256 we know for this Steam build. Only then may it be saved as the original.
function Known-Stock([string]$b) {
    switch ($b) {
        '26877153' { return '0172A3A8ED284EDDBFD82505B4B36566012A5D8E2B70FA557DD859D13A5B666D' }
    }
    ''
}
function Assert-Original([string]$p, [string]$b) {
    $t = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($p))
    foreach ($m in @(, @('InfiniRace', 'UInfiniRaceBootSubsystem'))) {   # one row per known mod: name, a class it adds
        if ($t.Contains($m[1])) { throw "$($m[0]) is installed (it changes the same game file). Uninstall $($m[0]) first (its Uninstall .bat), or in Steam: right-click VHOLUME > Properties > Installed Files > Verify integrity of game files. Then run this again. Nothing was changed." }
    }
    $k = Known-Stock $b
    if ($k -and (Sha $p) -ne $k) { throw 'The game''s script file is not the original for this game version (another mod has probably changed it). In Steam: right-click VHOLUME > Properties > Installed Files > Verify integrity of game files, then run this again. Nothing was changed.' }
}
# One entry per mod to build: this mod from its own folder, the others from their saved copies.
function Mod-Entry([string]$name, [string]$dir) {
    [pscustomobject]@{ Name = $name; Src = "$dir\src"; Stubs = "$dir\stubs"; Pre = "$dir\Prebuild.ps1" }
}
function Registered-Names { @(Get-ChildItem $modsDir -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path "$($_.FullName)\mod.json" } | ForEach-Object Name) }
function Register-Mod {
    $d = "$modsDir\$ModName"
    Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $d | Out-Null
    Copy-Item "$rel\src" "$d\src" -Recurse
    if (Test-Path "$rel\stubs") { Copy-Item "$rel\stubs" "$d\stubs" -Recurse }
    Copy-Item "$rel\mod.json" $d
    if (Test-Path "$rel\VERSION") { Copy-Item "$rel\VERSION" $d }
    if (Test-Path "$rel\scripts\Prebuild.ps1") { Copy-Item "$rel\scripts\Prebuild.ps1" "$d\Prebuild.ps1" }
}

$union = "$build\stubs-union"
$allNames = @()
function Clear-Staged {
    foreach ($n in $allNames) { Remove-Item "$script\$n" -Recurse -Force -ErrorAction SilentlyContinue }
    if (Test-Path $union) {
        foreach ($f in (Get-ChildItem $union -Recurse -File)) { Remove-Item ("$script\" + $f.FullName.Substring($union.Length + 1)) -Force -ErrorAction SilentlyContinue }
        foreach ($d in (Get-ChildItem $union -Directory -Recurse | Sort-Object { $_.FullName.Length } -Descending)) {
            $t = "$script\" + $d.FullName.Substring($union.Length + 1)
            if ((Test-Path $t) -and -not (Get-ChildItem $t -Force)) { Remove-Item $t -Force }
        }
    }
}

$before = "$build\live-before.Cache"
$touched = $false
$result = 'FAILED'
try {
    if (Get-Process 'VHOLUME-Win64-Shipping' -ErrorAction SilentlyContinue) { throw 'VHOLUME is running. Close it first.' }
    if ($Action -ne 'Remove' -and -not (Test-Path "$rel\src")) { throw "No mod source at $rel\src" }
    $buildId = Get-BuildId

    # ---- 1. Which original (stock) cache are we building against? -----------------------------
    if (-not (Test-Path $stock) -or -not (Test-Path $stateFile)) {
        if (Has-Mod $live) { throw 'The game''s script cache is already modded by something this installer does not know. In Steam: right-click VHOLUME > Properties > Installed Files > Verify integrity of game files, then run this again.' }
        Assert-Original $live $buildId
        Backup-File $live 'original'
        Copy-Item $live $stock -Force
        Save-State ([pscustomobject]@{ stockSha = (Sha $stock); stockBuildId = $buildId; mergedSha = ''; installedBuildId = ''; mods = @() })
        Write-Host 'Original script cache saved.'
    }
    $state = Get-Content $stateFile -Raw | ConvertFrom-Json
    if (-not ($state.PSObject.Properties.Name -contains 'mods')) { $state | Add-Member -NotePropertyName mods -NotePropertyValue @() }
    $liveSha = Sha $live
    $updated = $false
    if ($liveSha -eq $state.stockSha) {
        if ($state.stockBuildId -ne $buildId) { $state.stockBuildId = $buildId; Save-State $state }
    }
    elseif ($state.mergedSha -and $liveSha -eq $state.mergedSha) {
        # our own merged cache is installed: original unchanged
    }
    elseif ((Has-Mod $live) -and (Test-Path $stock) -and $buildId -ne 'unknown' -and $state.stockBuildId -eq $buildId) {
        # One of our mods' builds whose install record was not saved: the saved original is still right
        # for this game build, so carry on as if it were ours (it gets rebuilt or the original goes back).
        Write-Host 'Installed script file is a mod build without an install record; continuing from the saved original.'
    }
    else {
        if (Has-Mod $live) { throw 'The installed script file is a modded file this installer did not make. Run RESTORE.cmd of the mod that made it (or Steam > Verify integrity of game files), then try again.' }
        if ($buildId -ne 'unknown' -and $state.stockBuildId -eq $buildId) {
            Backup-File $live 'changed-by-other'
            throw 'The game''s script file was changed by something else (the game itself has not updated). A backup copy was saved and nothing was touched. If another mod replaces that file it cannot share it - remove that mod or run Steam > Verify integrity, then try again.'
        }
        Assert-Original $live $buildId
        New-Item -ItemType Directory -Force "$stockDir\old" | Out-Null
        Copy-Item $stock ("$stockDir\old\PrecompiledScript." + $state.stockSha.Substring(0, 8) + '.Cache') -Force
        Copy-Item $live $stock -Force
        Write-Host "GAME UPDATE DETECTED: new original cache $liveSha (Steam build $buildId, was $($state.stockBuildId))."
        $state.stockSha = $liveSha; $state.stockBuildId = $buildId; $state.mergedSha = ''; $state.installedBuildId = ''
        Save-State $state
        $updated = $true
    }
    $installedNow = $state.mergedSha -and ((Sha $live) -eq $state.mergedSha)
    $registered = Registered-Names
    Write-Host "Steam build $buildId | original $($state.stockSha.Substring(0, 8)) | mods installed: $(if ($registered.Count) { $registered -join ', ' } else { 'none' }) | last built on: $($state.installedBuildId)"

    $isReg = $registered -contains $ModName
    if ($Action -eq 'Auto') {
        if ($installedNow -and $isReg -and $state.installedBuildId -eq $buildId -and -not $updated) { Write-Host 'Up to date - nothing to do.'; $result = 'UP TO DATE'; return }
        Write-Host 'Rebuilding for the current game build...'
        $Action = 'Install'
    }
    if ($Action -eq 'Remove' -and -not $isReg) {
        Write-Host "$ModName is not installed."
        $result = 'NOT INSTALLED'; return
    }

    # The set of mods to compile: everyone installed, with this one added (Install/Check) or taken out (Remove).
    $set = @()
    foreach ($n in $registered) { if ($n -ne $ModName) { $set += (Mod-Entry $n "$modsDir\$n") } }
    if ($Action -ne 'Remove') { $set += (Mod-Entry $ModName $rel) }
    $allNames = @($registered) + $ModName | Select-Object -Unique
    Copy-Item $live $before -Force

    if ($set.Count -eq 0) {
        # Nothing left: the original file goes back.
        $touched = $true
        Copy-Item $stock $live -Force
        $newMerged = ''
    }
    else {
        # ---- 2. Stage every mod's source + stand-ins next to the original cache ----------------
        Remove-Item $union -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Force $union | Out-Null
        $owner = @{}
        foreach ($m in $set) {
            if (-not (Test-Path $m.Stubs)) { continue }
            foreach ($f in (Get-ChildItem $m.Stubs -Recurse -File)) {
                $relPath = $f.FullName.Substring($m.Stubs.Length + 1)
                $dest = "$union\$relPath"
                if (Test-Path $dest) {
                    if ((Sha $dest) -ne (Sha $f.FullName)) { throw "$($owner[$relPath]) and $($m.Name) both declare Script\$relPath but differently. Update both mods to the same version." }
                    continue
                }
                New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
                Copy-Item $f.FullName $dest
                $owner[$relPath] = $m.Name
            }
        }
        $ours = $false
        foreach ($n in $allNames) { if (Test-Path "$script\$n") { $ours = $true } }       # leftovers of an interrupted run
        foreach ($f in (Get-ChildItem $union -Recurse -File)) {
            $relPath = $f.FullName.Substring($union.Length + 1)
            if ((Test-Path "$script\$relPath") -and -not $ours) { throw "Another mod already has Script\$relPath - not touching it. Remove that file or mod first." }
        }
        $others = @(Get-ChildItem $script -Directory | Where-Object { $n = $_.Name; ($allNames -notcontains $n) -and -not (Test-Path "$union\$n") })
        if ($others.Count) { Write-Host ('Other script folders found (left untouched): ' + (($others | ForEach-Object Name) -join ', ')) }
        $touched = $true
        Clear-Staged
        foreach ($m in $set) {
            Copy-Item $m.Src "$script\$($m.Name)" -Recurse
            if (Test-Path $m.Pre) { & $m.Pre -Stage "$script\$($m.Name)" -Steamapps $steamapps }
        }
        Copy-Item "$union\*" $script -Recurse -Force
        Copy-Item $stock $live -Force
        if (-not (Test-Path "$bin\steam_appid.txt")) { Set-Content "$bin\steam_appid.txt" '4131730' -NoNewline; Set-Content "$stockDir\created-appid.flag" '1' }

        # ---- 3. Compile with the game ----------------------------------------------------------
        Write-Host ('Compiling with the game: ' + (($set | ForEach-Object Name) -join ' + ') + ' (it closes itself once the compiled cache is written)...')
        $stockLen = (Get-Item $stock).Length
        $attempts = @(
            @('-as-generate-precompiled-data', '-unattended', '-nosplash', '-nosound', '-windowed', '-ResX=960', '-ResY=540'),
            @('-as-generate-precompiled-data', '-windowed', '-ResX=1280', '-ResY=720')
        )
        foreach ($launch in $attempts) {
            $p = Start-Process $exe -ArgumentList $launch -WorkingDirectory $bin -PassThru
            $t0 = Get-Date; $lastSize = -1; $stable = 0
            while (-not $p.HasExited -and ((Get-Date) - $t0).TotalSeconds -lt 240) {
                Start-Sleep -Milliseconds 100
                $len = (Get-Item $live).Length
                if ($len -ne $stockLen -and $len -eq $lastSize) { $stable++ } else { $stable = 0 }
                $lastSize = $len
                # The game itself crashes right after it writes the cache (its own fatal-error window): close it the moment the file is done.
                if ($stable -ge 5) { Write-Host 'Compiled cache written; closing the game.'; break }
            }
            Get-Process 'VHOLUME-Win64-Shipping', 'CrashReportClient' -ErrorAction SilentlyContinue | Stop-Process -Force
            Start-Sleep 1
            if ((Sha $live) -ne $state.stockSha) { break }
            Write-Host 'No cache from this launch; trying the next launch mode...'
        }
        if ((Sha $live) -eq $state.stockSha) { throw ('No cache was generated - this game version is not supported by this mod yet (compile errors: see the error window or the log in ' + $build + '). The game is left as it was. What to do: run UPDATE.cmd, look for a newer version of the mod, or see the README.') }
        Copy-Item $live "$build\generated.Cache" -Force
        Copy-Item $stock $live -Force

        # ---- 4. Merge + verify -----------------------------------------------------------------
        $py = Find-Python $rel
        Write-Host "Using Python: $py"
        # Optional stock-function patches declared in any installed mod's mod.json ("patches").
        $patchList = @()
        if ($Action -ne 'Remove' -and $meta.patches) { $patchList += @($meta.patches) }
        foreach ($d in (Get-ChildItem $modsDir -Directory -ErrorAction SilentlyContinue)) {
            if ($d.Name -eq $ModName) { continue }
            if (Test-Path "$($d.FullName)\mod.json") {
                $mj = Get-Content "$($d.FullName)\mod.json" -Raw | ConvertFrom-Json
                if ($mj.patches) { $patchList += @($mj.patches) }
            }
        }
        ConvertTo-Json -InputObject @($patchList) -Depth 5 | Set-Content "$build\patches.json" -Encoding UTF8
        & $py -I "$rel\tools\merge.py" $stock "$build\generated.Cache" "$build\PrecompiledScript.Cache" "$build\patches.json"
        if ($LASTEXITCODE -ne 0) { throw ('Merge/verification failed - the game changed something these mods use. The game is left as it was. What to do: run UPDATE.cmd, look for a newer version of the mod, or see the README.') }
        Clear-Staged
        $newMerged = $null
        if ($Action -eq 'Install' -or $Action -eq 'Remove') {
            Copy-Item "$build\PrecompiledScript.Cache" $live -Force
            $newMerged = Sha $live
        }
        else { Copy-Item $before $live -Force }
    }

    # ---- 5. Record what is installed ---------------------------------------------------------
    if ($Action -eq 'Check') {
        $result = 'CHECK PASSED'
        Write-Host "`nCheck passed for Steam build ${buildId}: it compiles and merges. Nothing was installed."
    }
    else {
        if ($Action -eq 'Install') { Register-Mod }
        else { Remove-Item "$modsDir\$ModName" -Recurse -Force -ErrorAction SilentlyContinue }
        $state.mergedSha = $newMerged
        $state.installedBuildId = $(if ($newMerged) { $buildId } else { '' })
        $state.mods = @(Registered-Names)
        Save-State $state
        if (-not (Registered-Names).Count -and (Test-Path "$stockDir\created-appid.flag") -and (Test-Path "$bin\steam_appid.txt")) {
            Remove-Item "$bin\steam_appid.txt", "$stockDir\created-appid.flag" -Force
        }
        if ($Action -eq 'Install') {
            $result = 'INSTALLED'
            Write-Host "`nInstalled $ModName for Steam build $buildId. Mods now installed: $((Registered-Names) -join ', '). RESTORE.cmd takes it out again."
        }
        else {
            $result = 'REMOVED'
            $left = @(Registered-Names)
            Write-Host "`nRemoved $ModName. $(if ($left.Count) { 'Still installed: ' + ($left -join ', ') } else { 'The original game script file is back.' })"
        }
    }
}
catch {
    Write-Host "FAILED: $_"
    # Never leave the game half-modded: put back exactly what was there.
    try {
        if ($touched) {
            Clear-Staged
            if (Test-Path $before) { Copy-Item $before $live -Force } elseif (Test-Path $stock) { Copy-Item $stock $live -Force }
        }
    } catch { }
}
finally {
    Add-Content "$build\last-result.txt" ("{0}  {1}  {2}  {3}" -f (Get-Date -Format 's'), $ModName, $result, $Action)
    Stop-Transcript | Out-Null
    if ($StartGame -and ($result -eq 'INSTALLED' -or $result -eq 'UP TO DATE')) {
        # The compile step's game (and its crash reporter) must be fully gone, or Steam ignores the launch.
        for ($i = 0; $i -lt 50 -and (Get-Process 'VHOLUME-Win64-Shipping', 'CrashReportClient' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 200 }
        Start-Sleep 2
        Write-Host 'Starting VHOLUME through Steam...'
        Start-Process 'steam://rungameid/4131730'
        for ($i = 0; $i -lt 40 -and -not (Get-Process 'VHOLUME-Win64-Shipping' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 500 }
        if (-not (Get-Process 'VHOLUME-Win64-Shipping' -ErrorAction SilentlyContinue)) {
            Write-Host 'Steam did not start it; starting the game directly...'
            Start-Process $exe -WorkingDirectory $bin
        }
    }
}
