<#
.SYNOPSIS
Packs the mod for a release: the installable folder build\ and a zip of it (build.zip).

.DESCRIPTION
The folder has the layout of the game folder, so the mod is installed by copying the folder's contents (or
extracting the zip) into "Cyberpunk 2077". It holds the same files deploy.ps1 copies to the game:

  bin\x64\plugins\cyber_engine_tweaks\mods\menu_mod\   every .lua of the mod and LICENSE
  archive\pc\mod\menu_mod.archive                      the mod's materials (see archive\build.py)
  r6\scripts\menu_mod\menu_mod.reds                    the mod's scripts, which redscript compiles
  red4ext\plugins\menu_mod\menu_mod.dll                the native library, which RED4ext loads

The native library is not built here: run native\build.ps1 first. .github\workflows\release.yml runs both when
a version tag is pushed, and publishes the zip as a GitHub release.

.EXAMPLE
.\build.ps1
.\build.ps1 -Zip "MenuMod-2.0.zip"
#>
[CmdletBinding()]
param(
    # The zip made of the installable folder: build.zip next to this script when it is not given
    [string]$Zip
)

$ErrorActionPreference = "Stop";

$source = $PSScriptRoot;
$folder = Join-Path $source "build";
$modFolder = "bin\x64\plugins\cyber_engine_tweaks\mods\menu_mod";

# The default is not in the param block: Windows PowerShell 5.1 has no $PSScriptRoot there yet
if (-not $Zip) {
    $Zip = Join-Path $source "build.zip";
}

# .NET resolves a relative path against the folder of the process, not against the one PowerShell is in
$Zip = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Zip);

# What the package is made of: path in the repository -> path in the game folder
$files = [ordered]@{};

# Folders which are not a part of the mod: the ones starting with a dot (.git, .idea), decompiled game scripts
# and the installable folder of an earlier run
Get-ChildItem -LiteralPath $source -Recurse -File -Filter *.lua | ForEach-Object {
    $_.FullName.Substring($source.Length)
} | Where-Object {
    $_ -notmatch '[\\/](\.[^\\/]*|game_scripts)[\\/]|^[\\/]build[\\/]'
} | Sort-Object | ForEach-Object {
    $relativePath = $_.Substring(1);
    $files[$relativePath] = Join-Path $modFolder $relativePath;
};

$files["LICENSE"] = Join-Path $modFolder "LICENSE";

# Materials of the mod (see archive\build.py). The game takes archives of the mods from this folder.
$files["archive\menu_mod.archive"] = "archive\pc\mod\menu_mod.archive";

# Scripts of the mod (see the file). The game compiles what is in this folder when redscript is installed.
$files["scripts\menu_mod.reds"] = "r6\scripts\menu_mod\menu_mod.reds";

# Native library of the mod (see native\src\Main.cpp). RED4ext loads what is in this folder.
$files["native\bin\menu_mod.dll"] = "red4ext\plugins\menu_mod\menu_mod.dll";

$missing = @($files.Keys | Where-Object { -not (Test-Path -LiteralPath (Join-Path $source $_) -PathType Leaf) });

if ($missing.Count -gt 0) {
    throw ("Nothing was packed, these files are missing: $($missing -join ', '). " +
        "The native library is built by native\build.ps1, the archive by archive\build.py.");
}

if (Test-Path -LiteralPath $folder) {
    Remove-Item -LiteralPath $folder -Recurse -Force;
}

if (Test-Path -LiteralPath $Zip) {
    Remove-Item -LiteralPath $Zip -Force;
}

Add-Type -AssemblyName System.IO.Compression;
Add-Type -AssemblyName System.IO.Compression.FileSystem;

$archive = [System.IO.Compression.ZipFile]::Open($Zip, 'Create');

try {
    foreach ($file in $files.GetEnumerator()) {
        $from = Join-Path $source $file.Key;
        $to = Join-Path $folder $file.Value;

        $null = New-Item -ItemType Directory -Path (Split-Path -Parent $to) -Force;
        Copy-Item -LiteralPath $from -Destination $to;

        # The zip format separates folders with forward slashes; tools outside Windows do not accept backslashes
        $null = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $from, ($file.Value -replace '\\', '/'));
    }
} finally {
    $archive.Dispose();
}

"Packed $($files.Count) files: '$folder' is the installable folder, '$Zip' is the zip of it." | Write-Host;
