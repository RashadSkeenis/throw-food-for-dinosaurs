# Runs after Claude edits a file. For game scripts in src/: tidy with StyLua, check with Selene.
# If Selene finds errors, they are sent back to Claude (exit 2) so they get fixed straight away.
$ErrorActionPreference = 'SilentlyContinue'
$data = [Console]::In.ReadToEnd() | ConvertFrom-Json
$file = $data.tool_input.file_path
if (-not $file) { exit 0 }
if ($file -notmatch '[\\/]src[\\/].+\.(lua|luau)$') { exit 0 }
if (-not (Test-Path $file)) { exit 0 }

$bin = Join-Path $HOME '.aftman\bin'
Set-Location (Split-Path $PSScriptRoot -Parent | Split-Path -Parent)

& (Join-Path $bin 'StyLua.exe') $file
$out = & (Join-Path $bin 'selene.exe') --display-style quiet $file
if ($LASTEXITCODE -ne 0) {
    [Console]::Error.WriteLine("Selene found errors in ${file}:`n" + ($out -join "`n"))
    exit 2
}
exit 0
