# Installs the Android SDK command-line tools on D: for SmartRide.
# Run this yourself: sdkmanager asks you to accept Google's Android SDK licences.
# Terms: https://developer.android.com/studio/terms

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$sdk = 'D:\dev\android-sdk'
$dl = 'D:\dev\downloads\android'
$flutter = Join-Path $env:USERPROFILE 'flutter\bin\flutter.bat'
$javaHome = [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User')
if (-not $javaHome) { throw 'JAVA_HOME is not set. Java 17 setup is missing.' }
$env:JAVA_HOME = $javaHome

New-Item -ItemType Directory -Force $sdk, $dl | Out-Null

# Find the newest stable command-line tools in Google's own package list.
$repo = 'https://dl.google.com/android/repository'
[xml]$list = (Invoke-WebRequest "$repo/repository2-3.xml" -UseBasicParsing).Content
$candidates = $list.SelectNodes("//remotePackage[starts-with(@path,'cmdline-tools;')]") |
    Where-Object { $_.path -match '^cmdline-tools;\d+(\.\d+)*$' }
$package = $candidates | Sort-Object { [version](($_.path -split ';')[1] + '.0') } | Select-Object -Last 1
$archive = $package.SelectNodes('archives/archive') | Where-Object { $_.'host-os' -eq 'windows' } | Select-Object -First 1
$file = $archive.complete.url
$sizeMb = [math]::Round([double]$archive.complete.size / 1MB)
$checksum = $archive.complete.checksum
if ($checksum -isnot [string]) { $checksum = $checksum.'#text' }

Write-Host "Downloading $file (about $sizeMb MB) from $repo"
Invoke-WebRequest "$repo/$file" -OutFile "$dl\$file" -UseBasicParsing
$actual = (Get-FileHash "$dl\$file" -Algorithm SHA1).Hash.ToLower()
if ($actual -ne $checksum.Trim().ToLower()) { throw 'Checksum mismatch. Stopping.' }

$staging = "$dl\unpacked"
if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
Expand-Archive "$dl\$file" $staging
$latest = "$sdk\cmdline-tools\latest"
if (-not (Test-Path $latest)) {
    New-Item -ItemType Directory -Force "$sdk\cmdline-tools" | Out-Null
    Move-Item "$staging\cmdline-tools" $latest
}

$sdkmanager = "$latest\bin\sdkmanager.bat"
Write-Host 'Read each licence and answer y to accept it.'
& $sdkmanager --sdk_root=$sdk --licenses
& $sdkmanager --sdk_root=$sdk 'platform-tools' 'platforms;android-36' 'build-tools;36.0.0'
if ($LASTEXITCODE -ne 0) { throw 'sdkmanager failed. See the messages above.' }

[Environment]::SetEnvironmentVariable('ANDROID_HOME', $sdk, 'User')
$key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
$path = $key.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
$add = "$sdk\platform-tools"
if (($path -split ';') -notcontains $add) {
    $key.SetValue('Path', ($path.TrimEnd(';') + ';' + $add), $key.GetValueKind('Path'))
}
$key.Close()

& $flutter config --android-sdk $sdk
& $flutter doctor
Write-Host 'Done. Close and reopen your terminal and editor.'
