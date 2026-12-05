# Runs the SmartRide nightly worker (20:00 rides, 22:00 lock, 22:15 matching, Asia/Karachi). Stop with Ctrl-C.
Set-Location (Join-Path $PSScriptRoot '..\..\services\backend')
& .\.venv\Scripts\python.exe -m app.worker
