# Runs the SmartRide backend for phone testing. Stop with Ctrl-C.
Set-Location (Join-Path $PSScriptRoot '..\..\services\backend')
& .\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000
