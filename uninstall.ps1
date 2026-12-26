# LidSleepTray アンインストーラ: タスクを解除して常駐を終了
Stop-ScheduledTask -TaskName 'LidSleepTray' -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName 'LidSleepTray' -Confirm:$false -ErrorAction SilentlyContinue
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -match 'lid-tray\.ps1' -and $_.ProcessId -ne $PID } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Write-Host 'LidSleepTray を解除しました。フォルダごと削除してOKです。'
