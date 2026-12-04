# Starts the GrapeRoot MCP daemon for the Heisenberg / SmartRide workspace.
# Idempotent: exits if the port is already serving.
$ErrorActionPreference = "Stop"
$Proj = "D:\UBERMENSCH"
$Data = Join-Path $Proj ".dual-graph"
$Exe  = Join-Path $env:USERPROFILE ".dual-graph\venv\Scripts\mcp-graph-server.exe"
$Port = 8080

if (-not (Test-Path $Exe)) { Write-Error "GrapeRoot not installed: $Exe missing. Run: irm https://graperoot.dev/install.ps1 | iex"; exit 1 }

# Already up?
try { $t = New-Object System.Net.Sockets.TcpClient; $t.Connect("127.0.0.1", $Port); $t.Close(); Write-Host "GrapeRoot already listening on $Port"; exit 0 } catch {}

New-Item -ItemType Directory -Force -Path $Data | Out-Null

# Rebuild the index if it is missing
if (-not (Test-Path (Join-Path $Data "info_graph.json"))) {
    $gb = Join-Path $env:USERPROFILE ".dual-graph\venv\Scripts\graph-builder.exe"
    & $gb --root $Proj --out (Join-Path $Data "info_graph.json")
}

$env:PORT = "$Port"
$env:DG_DATA_DIR = $Data
$env:DUAL_GRAPH_PROJECT_ROOT = $Proj
$env:DG_TOOLNAME = "opencode"

$p = Start-Process -FilePath $Exe `
    -RedirectStandardOutput (Join-Path $Data "mcp_server.log") `
    -RedirectStandardError  (Join-Path $Data "mcp_server.log.err") `
    -PassThru -WindowStyle Hidden
Set-Content -Path (Join-Path $Data "mcp_server.pid") -Value $p.Id

$deadline = (Get-Date).AddSeconds(30)
while ((Get-Date) -lt $deadline) {
    try { $t = New-Object System.Net.Sockets.TcpClient; $t.Connect("127.0.0.1", $Port); $t.Close(); break } catch { Start-Sleep -Milliseconds 500 }
}

try { $t = New-Object System.Net.Sockets.TcpClient; $t.Connect("127.0.0.1", $Port); $t.Close(); Write-Host "READY  http://127.0.0.1:$Port/mcp/  (PID $($p.Id))"; exit 0 }
catch { Write-Host "FAILED to start. See $Data\mcp_server.log.err"; Get-Content (Join-Path $Data "mcp_server.log.err") -Tail 20; exit 1 }
