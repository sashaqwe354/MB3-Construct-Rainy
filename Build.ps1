param([Parameter(Mandatory=$true)][ValidatePattern('^https://github\.com/[a-zA-Z0-9-]+/[a-zA-Z0-9_.-]+$')][string]$Repo,[string]$Gmad="${env:ProgramFiles(x86)}\Steam\steamapps\common\GarrysMod\bin\gmad.exe")
$ErrorActionPreference='Stop'
if(!(Test-Path -LiteralPath $Gmad)){throw 'Specify -Gmad path'}
$file=Join-Path $PSScriptRoot 'mb3\lua\autorun\client\mb3_panel.lua'
$code=[IO.File]::ReadAllText($file)
$code=$code -replace '(?m)^local repo\s*=\s*"[^"]*"',('local repo = "'+$Repo+'"')
[IO.File]::WriteAllText($file,$code,[Text.UTF8Encoding]::new($false))
& $Gmad create -folder (Join-Path $PSScriptRoot 'mb3') -out (Join-Path $PSScriptRoot 'MB3.gma')
if($LASTEXITCODE -ne 0){throw 'GMA creation failed'}
