param([string]$GameDir = "${env:ProgramFiles(x86)}\Steam\steamapps\common\GarrysMod\garrysmod",[switch]$Uninstall)
$ErrorActionPreference="Stop"
if(Get-Process -Name gmod,gmod_win64 -ErrorAction SilentlyContinue){throw 'Close Garrys Mod first'}
$root=(Resolve-Path -LiteralPath $GameDir).Path
$m=Join-Path $root 'lua\menu\menu.lua'
$bytes=[IO.File]::ReadAllBytes($m)
$tag=[Text.Encoding]::ASCII.GetBytes("`n-- MB3 BEGIN`npcall(function() include(`"mb3.lua`") end)`n-- MB3 END`n")
$ascii=[Text.Encoding]::ASCII
$at=$ascii.GetString($bytes).IndexOf($ascii.GetString($tag),[StringComparison]::Ordinal)
$paths=@('cfg\mb3_pose.json','cfg\mb3_scene.json','lua\menu\mb3.lua')
if($Uninstall){
 if($at -lt 0){throw "MB3 block not found. See manual removal in README."}
 if($at -ge 0){
  $stream=New-Object IO.MemoryStream
  $stream.Write($bytes,0,$at)
  $end=$at+$tag.Length
  $stream.Write($bytes,$end,$bytes.Length-$end)
  [IO.File]::WriteAllBytes($m,$stream.ToArray())
 }
 foreach($p in $paths){
  $to=Join-Path $root $p
  if((Test-Path -LiteralPath $to) -and ((Get-FileHash -LiteralPath $to).Hash -eq (Get-FileHash -LiteralPath (Join-Path $PSScriptRoot $p)).Hash)){
   Remove-Item -LiteralPath $to
  }
 }
 return
}
foreach($p in $paths){
 $to=Join-Path $root $p
 $src=Join-Path $PSScriptRoot $p
 if((Test-Path -LiteralPath $to) -and ((Get-FileHash -LiteralPath $to).Hash -ne (Get-FileHash -LiteralPath $src).Hash)){throw "Existing file differs: $to"}
}
foreach($p in $paths){
 $to=Join-Path $root $p
 New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
 Copy-Item -LiteralPath (Join-Path $PSScriptRoot $p) -Destination $to -Force
}
if($at -lt 0){
 $backup=$m+'.mb3-'+[DateTime]::Now.ToString('yyyyMMddHHmmssfff')+[guid]::NewGuid().ToString('N')+'.bak'
 [IO.File]::Copy($m,$backup)
 [IO.File]::AppendAllText($m,$ascii.GetString($tag),$ascii)
}
Write-Output 'MB3 installed'





