<#
.SYNOPSIS
Copies the mod to the game: the same files build.ps1 packs (every .lua, LICENSE, the archive, the scripts and the native library).

.DESCRIPTION
The mod folder of the game is made to match the repository: .lua files which are not in the repository anymore
are removed from it. Everything else in there (settings.json, menu_mod.log, db.sqlite3) is left alone.

archive\menu_mod.archive (materials of the mod, see archive\build.py) goes to archive\pc\mod folder of the game.
The game reads archives when it starts, so it has to be restarted after the archive was changed.
While the game runs it keeps the archive open, and the archive can't be replaced: the rest of the mod is deployed
anyway, and a warning tells that the archive is still the old one.

scripts\menu_mod.reds (what Lua can't do through Cyber Engine Tweaks, see the file) goes to r6\scripts\menu_mod folder
of the game. The game compiles its scripts when it starts, and only when redscript is installed
(https://github.com/jac3km4/redscript): a warning tells when it is not. Only the features which need the scripts
(Aimbot) do not work without it.

native\bin\menu_mod.dll (what neither Lua nor the scripts can do, see native\src\Main.cpp; native\build.ps1 builds it)
goes to red4ext\plugins\menu_mod folder of the game. It is loaded when the game starts, and only when RED4ext
is installed (https://github.com/wopss/RED4ext): a warning tells when it is not. Only what needs the library
(the steady snap of Aimbot, Gravity gun) does not work without it. The game keeps the library open while it runs,
the same as the archive.

.EXAMPLE
.\deploy.ps1
.\deploy.ps1 -WhatIf
.\deploy.ps1 -GamePath "D:\Games\Cyberpunk 2077"
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    # Folder the game is installed to. CYBERPUNK_PATH environment variable is used when it is set, Steam's default folder otherwise.
    [string]$GamePath = $(if ($env:CYBERPUNK_PATH) { $env:CYBERPUNK_PATH } else { "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077" })
)

$ErrorActionPreference = "Stop";

$source = $PSScriptRoot;
$modsPath = Join-Path $GamePath "bin\x64\plugins\cyber_engine_tweaks\mods";
$target = Join-Path $modsPath "menu_mod";

if (-not (Test-Path -LiteralPath $modsPath -PathType Container)) {
    throw "Cyber Engine Tweaks was not found in '$GamePath' (there is no '$modsPath'). Pass the game folder with -GamePath.";
}

# Folders which are not a part of the mod: the ones starting with a dot (.git, .idea), decompiled game scripts
# and the installable folder build.ps1 makes
$sourceFiles = @(Get-ChildItem -LiteralPath $source -Recurse -File -Filter *.lua | Where-Object {
    $_.FullName.Substring($source.Length) -notmatch '[\\/](\.[^\\/]*|game_scripts)[\\/]|^[\\/]build[\\/]'
});

$sourceFiles += Get-Item -LiteralPath (Join-Path $source "LICENSE");

$relativePaths = @($sourceFiles | ForEach-Object { $_.FullName.Substring($source.Length + 1) });

# Removing .lua files which are gone from the repository, so the game does not keep the old code around
$removed = 0;

if (Test-Path -LiteralPath $target -PathType Container) {
    Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.lua | ForEach-Object {
        $relativePath = $_.FullName.Substring($target.Length + 1);

        if ($relativePaths -notcontains $relativePath) {
            Remove-Item -LiteralPath $_.FullName;
            $removed++;
        }
    };
}

foreach ($relativePath in $relativePaths) {
    $destination = Join-Path $target $relativePath;
    $destinationFolder = Split-Path -Parent $destination;

    if (-not (Test-Path -LiteralPath $destinationFolder -PathType Container)) {
        $null = New-Item -ItemType Directory -Path $destinationFolder -Force;
    }

    Copy-Item -LiteralPath (Join-Path $source $relativePath) -Destination $destination -Force;
}

# The archive is copied only when it differs from the one the game has: the game needs a restart to see a new one
$archiveSource = Join-Path $source "archive\menu_mod.archive";
$archiveFolder = Join-Path $GamePath "archive\pc\mod";
$archiveTarget = Join-Path $archiveFolder "menu_mod.archive";
$archiveChanged = $false;
# Why the archive could not be copied, when it could not
$archiveError = $null;

if (Test-Path -LiteralPath $archiveSource -PathType Leaf) {
    $archiveChanged = (-not (Test-Path -LiteralPath $archiveTarget -PathType Leaf)) -or
        ((Get-FileHash -LiteralPath $archiveSource).Hash -ne (Get-FileHash -LiteralPath $archiveTarget).Hash);

    if ($archiveChanged) {
        # The game keeps its archives open while it runs, so the archive can't be replaced then.
        # The rest of the mod is deployed already, and it is of use without the new archive: this is not a failure.
        try {
            if (-not (Test-Path -LiteralPath $archiveFolder -PathType Container)) {
                $null = New-Item -ItemType Directory -Path $archiveFolder -Force;
            }

            Copy-Item -LiteralPath $archiveSource -Destination $archiveTarget -Force;
        } catch {
            $archiveError = $_.Exception.Message;
        }
    }
} else {
    Write-Warning "There is no '$archiveSource': features which need it (Chams) will not work. It is built by archive\build.py.";
}

# The scripts are copied only when they differ from the ones the game has: the game needs a restart to compile new ones.
# The game does not keep them open, so they can be replaced while it runs.
$scriptsSource = Join-Path $source "scripts\menu_mod.reds";
$scriptsFolder = Join-Path $GamePath "r6\scripts\menu_mod";
$scriptsTarget = Join-Path $scriptsFolder "menu_mod.reds";
$scriptsChanged = (-not (Test-Path -LiteralPath $scriptsTarget -PathType Leaf)) -or
    ((Get-FileHash -LiteralPath $scriptsSource).Hash -ne (Get-FileHash -LiteralPath $scriptsTarget).Hash);

if ($scriptsChanged) {
    if (-not (Test-Path -LiteralPath $scriptsFolder -PathType Container)) {
        $null = New-Item -ItemType Directory -Path $scriptsFolder -Force;
    }

    Copy-Item -LiteralPath $scriptsSource -Destination $scriptsTarget -Force;
}

# redscript is what compiles the scripts: the game runs its compiler (which redscript puts here) when it starts
$isRedscriptInstalled = Test-Path -LiteralPath (Join-Path $GamePath "engine\tools\scc.exe") -PathType Leaf;

# The native library is copied only when it differs from the one the game has: the game needs a restart to load a new one.
# RED4ext keeps it open while the game runs, so it can't be replaced then, the same as the archive.
$nativeSource = Join-Path $source "native\bin\menu_mod.dll";
$nativeFolder = Join-Path $GamePath "red4ext\plugins\menu_mod";
$nativeTarget = Join-Path $nativeFolder "menu_mod.dll";
$nativeChanged = $false;
# Why the library could not be copied, when it could not
$nativeError = $null;

if (Test-Path -LiteralPath $nativeSource -PathType Leaf) {
    $nativeChanged = (-not (Test-Path -LiteralPath $nativeTarget -PathType Leaf)) -or
        ((Get-FileHash -LiteralPath $nativeSource).Hash -ne (Get-FileHash -LiteralPath $nativeTarget).Hash);

    if ($nativeChanged) {
        try {
            if (-not (Test-Path -LiteralPath $nativeFolder -PathType Container)) {
                $null = New-Item -ItemType Directory -Path $nativeFolder -Force;
            }

            Copy-Item -LiteralPath $nativeSource -Destination $nativeTarget -Force;
        } catch {
            $nativeError = $_.Exception.Message;
        }
    }
} else {
    Write-Warning "There is no '$nativeSource': what needs it (the steady snap of Aimbot) will not work. It is built by native\build.ps1.";
}

# RED4ext is what loads the library when the game starts
$isRed4extInstalled = Test-Path -LiteralPath (Join-Path $GamePath "red4ext\RED4ext.dll") -PathType Leaf;
$nativeCopied = $nativeChanged -and -not $nativeError;

if ($WhatIfPreference) {
    "Nothing was changed: $($relativePaths.Count) files would be copied to '$target', $removed old files would be removed." | Write-Host;

    if ($archiveChanged) {
        "The archive would be copied to '$archiveTarget'." | Write-Host;
    }

    if ($scriptsChanged) {
        "The scripts would be copied to '$scriptsTarget'." | Write-Host;
    }

    if ($nativeChanged) {
        "The native library would be copied to '$nativeTarget'." | Write-Host;
    }
} else {
    "Deployed $($relativePaths.Count) files to '$target', $removed old files removed." | Write-Host;

    if ($scriptsChanged) {
        "The scripts were copied to '$scriptsTarget': the game compiles them when it starts." | Write-Host;
    }

    if ($nativeCopied) {
        "The native library was copied to '$nativeTarget': RED4ext loads it when the game starts." | Write-Host;
    }

    if ($archiveChanged -and -not $archiveError) {
        "The archive was copied to '$archiveTarget': restart the game, it reads archives only when it starts." | Write-Host;
    } elseif ($scriptsChanged -or $nativeCopied) {
        "Restart the game: 'Reload all mods' in CET overlay is enough for everything but the scripts and the native library." | Write-Host;
    } else {
        "Restart the game, or press 'Reload all mods' in CET overlay." | Write-Host;
    }
}

if (-not $isRedscriptInstalled) {
    Write-Warning ("redscript is not installed in '$GamePath' (there is no 'engine\tools\scc.exe'), so the game does not compile " +
        "the scripts of the mod, and the features which need them (Aimbot) will not work. Get it from " +
        "https://github.com/jac3km4/redscript/releases, extract it into the game folder and restart the game.");
}

if (-not $isRed4extInstalled) {
    Write-Warning ("RED4ext is not installed in '$GamePath' (there is no 'red4ext\RED4ext.dll'), so the game does not load " +
        "the native library of the mod, and what needs it (the steady snap of Aimbot, Gravity gun) will not work. " +
        "Get it from https://github.com/wopss/RED4ext/releases, extract it into the game folder and restart the game.");
}

# These go last, so they are not lost among the rest of the output
if ($nativeError) {
    Write-Warning ("The native library was NOT copied to '$nativeTarget': $nativeError`n" +
        "The game still has the old one. If the game is running, close it and deploy again: it keeps the library open.");
}

if ($archiveError) {
    Write-Warning ("The archive was NOT copied to '$archiveTarget': $archiveError`n" +
        "The game still has the old archive, so the features which need the new one (Chams) may not work. " +
        "If the game is running, close it and deploy again: it keeps its archives open.");
}
