@echo off
setlocal
set TargetFramework=%1
set ProjectName=%2

"..\..\oqtane.framework\oqtane.package\nuget.exe" pack "%ProjectName%.nuspec" -Properties targetframework=%TargetFramework%;projectname=%ProjectName%
if errorlevel 1 exit /b %errorlevel%
powershell -NoProfile -NonInteractive -Command "$ErrorActionPreference = 'Stop'; $version = ([xml](Get-Content -Raw -LiteralPath ($env:ProjectName + '.nuspec'))).package.metadata.version; if ($version -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$') { throw 'Expected a numeric release version in the nuspec.' }; $current = $env:ProjectName + '.' + $version + '.nupkg'; if (-not (Test-Path -LiteralPath $current -PathType Leaf)) { throw ('New package not found: ' + $current) }; $pattern = '^' + [regex]::Escape($env:ProjectName) + '\.(\d+\.\d+\.\d+(?:\.\d+)?)(?:-[0-9A-Za-z.-]+)?\.nupkg$'; Get-ChildItem -LiteralPath . -File | Where-Object { if ($_.Name -match $pattern) { $packageVersion = [version]$Matches[1]; $packageVersion -lt [version]$version -or ($packageVersion -eq [version]$version -and $_.Name -ne $current) } } | Remove-Item -ErrorAction Stop"
if errorlevel 1 exit /b %errorlevel%
