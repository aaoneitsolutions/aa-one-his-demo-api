$ErrorActionPreference='Stop'
$compose=Join-Path $PSScriptRoot 'docker-compose.integration.yml'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$env:DATABASE_URL='postgresql://aaone_integration:synthetic-integration-only@127.0.0.1:55432/aaone_his_integration'
$env:RUN_POSTGRES_INTEGRATION='1'
try {
  docker compose -f $compose up -d --wait
  Get-ChildItem (Join-Path $root 'db\migrations\*.sql') | Sort-Object Name | ForEach-Object {
    Get-Content -Raw $_.FullName | docker compose -f $compose exec -T postgres-integration psql -v ON_ERROR_STOP=1 -U aaone_integration -d aaone_his_integration
    if($LASTEXITCODE -ne 0){throw "Migration failed: $($_.Name)"}
  }
  Push-Location $root
  try { npm run test:integration; if($LASTEXITCODE -ne 0){throw 'Integration tests failed'} } finally { Pop-Location }
} finally {
  docker compose -f $compose down -v
}
