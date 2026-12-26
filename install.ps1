# LidSleepTray インストーラ: ログオン時に自動起動するタスクを登録して今すぐ起動
$dir = $PSScriptRoot
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dir\lid-tray.ps1`""
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName 'LidSleepTray' -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName 'LidSleepTray'
Write-Host 'LidSleepTray を登録・起動しました。タスクトレイのタンブラーアイコンを確認してください。'
