[CmdletBinding()]
param(
    [ValidateSet("major", "minor", "patch")]
    [string]$Kind = "patch"
)

$ErrorActionPreference = "Stop"
$repoRoot = $PSScriptRoot
$versionFile = Join-Path $repoRoot "src\Version.h"

$content = [System.IO.File]::ReadAllText($versionFile)
$values = @{}
foreach ($name in @("MAJOR", "MINOR", "PATCH")) {
    $match = [regex]::Match($content, "(?m)^#define\s+VERSION_$name\s+(\d+)\s*$")
    if (-not $match.Success) {
        throw "Unable to find VERSION_$name in $versionFile"
    }
    $values[$name] = [int]$match.Groups[1].Value
}

$oldVersion = "{0}.{1}.{2}" -f $values["MAJOR"], $values["MINOR"], $values["PATCH"]
switch ($Kind.ToLowerInvariant()) {
    "major" {
        $values["MAJOR"]++
        $values["MINOR"] = 0
        $values["PATCH"] = 0
    }
    "minor" {
        $values["MINOR"]++
        $values["PATCH"] = 0
    }
    "patch" {
        $values["PATCH"]++
    }
}
$newVersion = "{0}.{1}.{2}" -f $values["MAJOR"], $values["MINOR"], $values["PATCH"]

foreach ($name in @("MAJOR", "MINOR", "PATCH")) {
    $content = [regex]::Replace(
        $content,
        "(?m)^#define\s+VERSION_$name\s+\d+\s*$",
        "#define VERSION_$name   $($values[$name])"
    )
}
[System.IO.File]::WriteAllText($versionFile, $content, [System.Text.UTF8Encoding]::new($false))

foreach ($relativePath in @("Readme.txt", "Notepad2.txt")) {
    $path = Join-Path $repoRoot $relativePath
    $text = [System.IO.File]::ReadAllText($path)
    $updated = $text.Replace($oldVersion, $newVersion)
    [System.IO.File]::WriteAllText($path, $updated, [System.Text.UTF8Encoding]::new($false))
}

Write-Output "Bumped $Kind version: $oldVersion -> $newVersion"
