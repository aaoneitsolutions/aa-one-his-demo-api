param([Parameter(Mandatory=$true)][string]$ReleaseRoot,[string]$PublicKeyPath='release/development-signing-public.pem',[switch]$ValidateProductionConfig)
$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath $ReleaseRoot).Path
$manifest=Join-Path $root 'release\release-manifest.json';$signature=Join-Path $root 'release\release-manifest.sig';$public=Join-Path $root $PublicKeyPath
foreach($path in @($manifest,$signature,$public)){if(-not(Test-Path -LiteralPath $path)){throw "Required release evidence missing: $path"}}
$node=(node -p "Number(process.versions.node.split('.')[0])");if($LASTEXITCODE -ne 0 -or [int]$node -lt 22){throw 'Node.js 22 or later is required'}
node (Join-Path $root 'scripts\verify-release.mjs') $root $manifest $signature $public;if($LASTEXITCODE -ne 0){throw 'Release verification failed'}
if(Test-Path -LiteralPath (Join-Path $root 'node_modules')){throw 'Release root must not contain bundled node_modules'}
if($ValidateProductionConfig){node (Join-Path $root 'scripts\validate-config.mjs');if($LASTEXITCODE -ne 0){throw 'Production configuration failed validation'}}
$drive=[System.IO.DriveInfo]::new([System.IO.Path]::GetPathRoot($root));if($drive.AvailableFreeSpace -lt 10GB){throw 'At least 10 GiB free space is required for controlled staging'}
Write-Output 'AA ONE HIS release preflight passed. Database backup/restore and hospital change approval remain separate required gates.'
