<#
.SYNOPSIS
Builds the mod's native library, native\bin\menu_mod.dll, which the root deploy.ps1 and build.ps1 pick up.

.DESCRIPTION
The library is a RED4ext plugin (see src\Main.cpp). Building it requires CMake 3.23 or newer and Visual Studio
with the C++ tools. CMake downloads the SDK the plugin is built against (RED4ext.SDK) on the first build.

The library is built for a single game version, and RED4ext does not load it into any other. After a game patch,
change GIT_TAG in CMakeLists.txt to a RED4ext.SDK commit that supports that patch, and rebuild.

.EXAMPLE
.\native\build.ps1
.\native\build.ps1 -CMake "D:\Tools\CMake\bin\cmake.exe"
#>
[CmdletBinding()]
param(
    # Path to CMake. The copy installed in Program Files is preferred when it is there, because the one on PATH
    # may belong to something else (Strawberry Perl ships an old one).
    [string]$CMake = $(if (Test-Path -LiteralPath "$env:ProgramFiles\CMake\bin\cmake.exe") { "$env:ProgramFiles\CMake\bin\cmake.exe" } else { "cmake" })
)

$ErrorActionPreference = "Stop";

$source = $PSScriptRoot;
$buildFolder = Join-Path $source ".build";
$binFolder = Join-Path $source "bin";

& $CMake -S $source -B $buildFolder -A x64;

if ($LASTEXITCODE -ne 0) {
    throw "CMake could not prepare the build (exit code $LASTEXITCODE).";
}

& $CMake --build $buildFolder --config Release;

if ($LASTEXITCODE -ne 0) {
    throw "The library was not built (exit code $LASTEXITCODE).";
}

if (-not (Test-Path -LiteralPath $binFolder -PathType Container)) {
    $null = New-Item -ItemType Directory -Path $binFolder -Force;
}

$library = Join-Path $binFolder "menu_mod.dll";

Copy-Item -LiteralPath (Join-Path $buildFolder "Release\menu_mod.dll") -Destination $library -Force;

"Built '$library'. deploy.ps1 copies it to the game: the game has to be restarted to load it." | Write-Host;
