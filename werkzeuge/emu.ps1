# Emulator fernbedienen und Bilder abgreifen.
# Aufruf: emu.ps1 Menu "left*4" Enter "cap:03_apps" "wait:800"
#   <Knopf>[*n]   Knopf n-mal druecken (1..5, Power, Menu, left, Enter, Right, Esc, Clear, Reload)
#   hold:<Knopf>:<ms>  Knopf gedrueckt halten
#   cap:<name>    ganzes Fenster nach werkzeuge\cap\<name>.png (Display = Ausschnitt 194,160 320x240)
#   wait:<ms>     warten
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Steps)
Add-Type @'
using System; using System.Runtime.InteropServices;
public class EmuC {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, IntPtr e);
}
'@
[EmuC]::SetProcessDPIAware() | Out-Null
$CapDir = Join-Path $PSScriptRoot "cap"; New-Item -ItemType Directory -Force $CapDir | Out-Null
Add-Type -AssemblyName System.Drawing
$p = Get-Process dc-sim -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $p) { 'EMULATOR LAEUFT NICHT'; exit 1 }
$h = $p.MainWindowHandle
$r = New-Object EmuC+RECT; [EmuC]::GetWindowRect($h, [ref]$r) | Out-Null
$B = @{
  '1'=@(222,417); '2'=@(287,417); '3'=@(352,417); '4'=@(417,417); '5'=@(482,417);
  'Power'=@(353,466); 'Menu'=@(326,523); 'left'=@(408,523); 'Enter'=@(488,523);
  'Right'=@(570,523); 'Esc'=@(651,523); 'Clear'=@(118,552); 'Reload'=@(199,552)
}
function Press($name, $ms) {
  $c = $B[$name]; if (-not $c) { throw "unbekannter Knopf $name" }
  [EmuC]::SetForegroundWindow($h) | Out-Null
  [EmuC]::SetCursorPos($r.L + $c[0], $r.T + $c[1]) | Out-Null
  [EmuC]::mouse_event(2,0,0,0,[IntPtr]::Zero); Start-Sleep -Milliseconds $ms
  [EmuC]::mouse_event(4,0,0,0,[IntPtr]::Zero); Start-Sleep -Milliseconds 350
}
function Cap($name) {
  $w = $r.R - $r.L; $hh = $r.B - $r.T
  $bmp = New-Object System.Drawing.Bitmap $w, $hh
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $dc = $g.GetHdc(); [EmuC]::PrintWindow($h, $dc, 2) | Out-Null; $g.ReleaseHdc($dc)
  $bmp.Save((Join-Path $CapDir "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose(); "cap $name"
}
foreach ($s in $Steps) {
  if ($s -like 'cap:*') { Start-Sleep -Milliseconds 500; Cap $s.Substring(4) }
  elseif ($s -like 'wait:*') { Start-Sleep -Milliseconds ([int]$s.Substring(5)) }
  elseif ($s -like 'hold:*') { $a = $s.Split(':'); Press $a[1] ([int]$a[2]) }
  else {
    $n = 1; $k = $s
    if ($s -match '^(.+)\*(\d+)$') { $k = $Matches[1]; $n = [int]$Matches[2] }
    for ($i = 0; $i -lt $n; $i++) { Press $k 180 }
  }
}

