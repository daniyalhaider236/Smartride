# Adds demo drivers and riders around the real accounts on this machine so matching has someone to match.
Set-Location (Join-Path $PSScriptRoot '..\..\services\backend')
& .\.venv\Scripts\python.exe -m app.dev_seed
