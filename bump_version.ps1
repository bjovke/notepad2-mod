[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("major", "minor", "patch")]
    [string]$Kind
)

$ErrorActionPreference = "Stop"
$repoRoot = $PSScriptRoot
$versionFile = Join-Path $repoRoot "src\Version.h"

$content = [System.IO.File]::ReadAllText($versionFile)
$values = @{}
foreach ($name in @("MAJOR", "MINOR", "BUILD")) {
    $match = [regex]::Match($content, "(?m)^#define\s+VERSION_$name\s+(\d+)\s*$")
    if (-not $match.Success) {
        throw "Unable to find VERSION_$name in $versionFile"
    }
    $values[$name] = [int]$match.Groups[1].Value
}

$oldVersion = "{0}.{1}.{2}" -f $values["MAJOR"], $values["MINOR"], $values["BUILD"]
switch ($Kind.ToLowerInvariant()) {
    "major" {
        $values["MAJOR"]++
        $values["MINOR"] = 0
        $values["BUILD"] = 0
    }
    "minor" {
        $values["MINOR"]++
        $values["BUILD"] = 0
    }
    "patch" {
        $values["BUILD"]++
    }
}
$newVersion = "{0}.{1}.{2}" -f $values["MAJOR"], $values["MINOR"], $values["BUILD"]

foreach ($name in @("MAJOR", "MINOR", "BUILD")) {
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
