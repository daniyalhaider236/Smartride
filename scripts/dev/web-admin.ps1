# Dispatcher console (Task-4.8). Needs the backend running (scripts/dev/backend.ps1).
# Opens on http://localhost:5173 ; /api is proxied to the backend so the staff cookie stays same-origin.
# First time only: create your console account (the password is typed at a hidden prompt):
#   cd services/backend; .\.venv\Scripts\python.exe -m app.admin_cli create-staff --email you@example.com --name "Your Name" --role safety_officer
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\..\apps\web-admin')
if (-not (Test-Path node_modules)) { npm ci }
npm run dev
