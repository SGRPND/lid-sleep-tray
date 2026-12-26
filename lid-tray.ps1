# LidSleepTray - AC時の「蓋を閉じたときの動作」とスリープタイマーをタスクトレイで切り替える
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$sub='4f971e89-eebd-4455-a8de-9e59040e7347'       # 電源ボタンとカバー
$lid='5ca83367-6e45-459f-a27b-476b1d01c936'       # カバーを閉じたときの動作
$sleepSub='238c9fa8-0aad-41ed-83f4-97be242c8f20'  # スリープ
$standby='29f6c1db-86da-48c5-9fdb-f2b67b1f44da'   # 次の時間が経過後スリープする
function Get-LidAC {
  $out = powercfg /qh SCHEME_CURRENT $sub $lid | Out-String
  if ($out -match 'AC[^\n]*0x([0-9a-fA-F]+)') { return [Convert]::ToInt32($Matches[1],16) }
  return 1
}
function New-Icon($sleep) {
  $name = if ($sleep) { 'lid-sleep.png' } else { 'lid-awake.png' }
  $bmp = New-Object System.Drawing.Bitmap (Join-Path $PSScriptRoot $name)
  $small = New-Object System.Drawing.Bitmap 32,32
  $g = [System.Drawing.Graphics]::FromImage($small)
  $g.InterpolationMode='HighQualityBicubic'
  $g.DrawImage($bmp,0,0,32,32)
  $g.Dispose(); $bmp.Dispose()
  return [System.Drawing.Icon]::FromHandle($small.GetHicon())
}
$notify = New-Object System.Windows.Forms.NotifyIcon
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$itemToggle = $menu.Items.Add('切り替え')
$itemExit = $menu.Items.Add('終了')
$notify.ContextMenuStrip = $menu
function Refresh {
  $ac = Get-LidAC
  $script:sleep = ($ac -ne 0)
  $notify.Icon = New-Icon $script:sleep
  if ($script:sleep) {
    $notify.Text = '蓋閉じ: スリープする (AC)'
    $itemToggle.Text = '閉じても寝ない (AC) にする'
  } else {
    $notify.Text = '蓋閉じ: 寝ない (AC)'
    $itemToggle.Text = '閉じたらスリープ (AC) に戻す'
  }
  $notify.Visible = $true
}
$itemToggle.Add_Click({
  $new = if ($script:sleep) { 0 } else { 1 }
  powercfg /setacvalueindex SCHEME_CURRENT $sub $lid $new | Out-Null
  $idle = if ($new -eq 0) { 0 } else { 300 }
  powercfg /setacvalueindex SCHEME_CURRENT $sleepSub $standby $idle | Out-Null
  powercfg /setactive SCHEME_CURRENT | Out-Null
  Refresh
  $msg = if ($script:sleep) { '蓋を閉じたらスリープする (AC) に戻しました' } else { '蓋を閉じてもスリープしない (AC) にしました' }
  $notify.ShowBalloonTip(2500,'蓋閉じスリープ切替',$msg,'Info')
})
$notify.Add_MouseDoubleClick({ $itemToggle.PerformClick() })
$itemExit.Add_Click({ $notify.Visible=$false; $notify.Dispose(); [System.Windows.Forms.Application]::Exit() })
Refresh
[System.Windows.Forms.Application]::Run()
