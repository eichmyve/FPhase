# Startet den Jeti-Emulator und bestaetigt "Start transmitter?" sofort ueber den Knopf 5
Add-Type @'
using System; using System.Runtime.InteropServices;
public class EmuW {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, IntPtr e);
}
'@
[EmuW]::SetProcessDPIAware() | Out-Null
Start-Process 'C:\Program Files (x86)\JETI Studio\dc-sim.exe'
$p = $null
for ($i=0; $i -lt 50; $i++) { Start-Sleep -Milliseconds 100; $p = Get-Process dc-sim -ErrorAction SilentlyContinue | Select-Object -First 1; if ($p -and $p.MainWindowHandle -ne 0) { break } }
Start-Sleep -Milliseconds 500
$r = New-Object EmuW+RECT; [EmuW]::GetWindowRect($p.MainWindowHandle, [ref]$r) | Out-Null
[EmuW]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
$x = $r.L + 482; $y = $r.T + 417
[EmuW]::SetCursorPos($x, $y) | Out-Null
foreach ($d in 700, 900) {
  Start-Sleep -Milliseconds $d
  [EmuW]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
  [EmuW]::SetCursorPos($x, $y) | Out-Null
  [EmuW]::mouse_event(2,0,0,0,[IntPtr]::Zero); Start-Sleep -Milliseconds 250; [EmuW]::mouse_event(4,0,0,0,[IntPtr]::Zero)
}
Start-Sleep -Milliseconds 6000
if (Get-Process dc-sim -ErrorAction SilentlyContinue) { "laeuft, Fenster bei $($r.L),$($r.T)" } else { "beendet" }
