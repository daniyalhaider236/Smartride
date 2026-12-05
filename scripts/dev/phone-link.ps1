# Keeps the phone's localhost:8000 forwarded to this laptop, including after the USB cable is replugged.
# Stop with Ctrl-C.
$adb = 'D:\dev\android-sdk\platform-tools\adb.exe'
$linked = $false
while ($true) {
    $state = (& $adb get-state 2>$null)
    if ($state -eq 'device') {
        $list = (& $adb reverse --list 2>$null) -join ' '
        if ($list -notmatch 'tcp:8000') {
            & $adb reverse tcp:8000 tcp:8000 | Out-Null
            Write-Host "$(Get-Date -Format HH:mm:ss) phone linked to backend"
        }
        $linked = $true
    } elseif ($linked) {
        Write-Host "$(Get-Date -Format HH:mm:ss) phone disconnected, waiting"
        $linked = $false
    }
    Start-Sleep -Seconds 3
}
