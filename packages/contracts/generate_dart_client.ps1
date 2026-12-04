# Regenerates packages/contracts/clients/dart from openapi.yaml (ADR-0001 codegen).
# Needs Java 17 and openapi-generator-cli 7.28.0 at D:\dev\tools (see docs/DEPENDENCIES.md).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $root 'clients\dart'
if (Test-Path $out) { Remove-Item -Recurse -Force $out }
& "$env:JAVA_HOME\bin\java.exe" -jar 'D:\dev\tools\openapi-generator-cli-7.28.0.jar' generate `
  -i (Join-Path $root 'openapi.yaml') -g dart-dio -o $out `
  --additional-properties=pubName=smartride_api,pubDescription=Generated-SmartRide-API-client | Out-Null
Remove-Item -Recurse -Force (Join-Path $out 'test'), (Join-Path $out 'doc')
Push-Location $out
dart pub get | Out-Null
dart run build_runner build --delete-conflicting-outputs
Pop-Location
