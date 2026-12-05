# Puts the development database into demo state in one command (Task-2.8, Phase F1):
# applies migrations, removes old demo accounts and upcoming trips, seeds the Lahore demo city and demo people
# around the real accounts, creates the coming week's rides and runs matching for each day.
# Real accounts, their commutes, driver routes, skips and past trips are kept.
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\..\services\backend')
& .\.venv\Scripts\python.exe -m alembic upgrade head
if ($LASTEXITCODE -ne 0) { throw 'alembic upgrade failed' }
& .\.venv\Scripts\python.exe -m app.dev_seed --reset --match
if ($LASTEXITCODE -ne 0) { throw 'demo seed failed' }
