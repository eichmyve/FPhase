# Nimmt einen Demo-Durchlauf von FPhase im laufenden Emulator auf.
# - Display (ohne Statuszeile) als PNG-Folge mit Zeitstempeln nach <Out>\frames
# - erkennt im Bild, welches Feld der Phasenleiste (T2 T1 N S1 S2) gefuellt ist; steht eine neue
#   Phase StableMs lang, wird der Ansage-Schalter Sa umgelegt (Mitte -> rechts = Flanke), damit die
#   Ansage kurz nach dem Wechsel der Anzeige kommt. Die Phase beim Start wird nicht angesagt.
# - schreibt <Out>\log.txt:  "F <nr> <ms> <feld>"  bzw.  "SW <ms> <feld>"  (Flanke; Feld 1..5 = T2..S2)
# Voraussetzung: Emulator laeuft, FPhase mit Demo = Ein, Sa = Ansage-Schalter und steht rechts.
# Nach der Aufnahme steht Sa wieder rechts.
param([string]$Out, [int]$Seconds = 104, [int]$StableMs = 700)
Add-Type @'
using System; using System.Runtime.InteropServices;
public class RecW {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern void keybd_event(byte k, byte s, uint f, IntPtr e);
}
'@
[RecW]::SetProcessDPIAware() | Out-Null
Add-Type -AssemblyName System.Drawing
$p = Get-Process dc-sim | Select-Object -First 1
$h = $p.MainWindowHandle
$r = New-Object RecW+RECT; [RecW]::GetWindowRect($h, [ref]$r) | Out-Null
$winW = $r.R - $r.L; $winH = $r.B - $r.T   # nicht $H: PowerShell kennt keine Gross/klein bei Variablen
$crop = New-Object System.Drawing.Rectangle 194, 192, 320, 180     # Display ohne Statuszeile
$boxX = @(14, 77, 140, 203, 266); $boxY = 126                       # Messpunkte der 5 Felder im Ausschnitt (Leiste ab v1.8 bei y=94)
New-Item -ItemType Directory -Force "$Out\frames" | Out-Null
$log = New-Object System.Collections.Generic.List[string]

function Key($down, $shift) {
  [RecW]::SetForegroundWindow($h) | Out-Null
  if ($down) { if ($shift) { [RecW]::keybd_event(0x10,0,0,[IntPtr]::Zero) }; [RecW]::keybd_event(0x41,0,0,[IntPtr]::Zero) }
  else { [RecW]::keybd_event(0x41,0,2,[IntPtr]::Zero); if ($shift) { [RecW]::keybd_event(0x10,0,2,[IntPtr]::Zero) } }
}

# geplante Tastenereignisse: @(zeit_ms, art, feld)
$ev = New-Object System.Collections.Generic.List[object]
$ev.Add(@(0, 'sd', 0)); $ev.Add(@(450, 'su', 0))       # Sa vorab in die Mitte (scharf)
$cur = $null; $cand = 0; $candSince = 0; $flips = 0
$sw = [Diagnostics.Stopwatch]::StartNew()
$n = 0
while ($sw.ElapsedMilliseconds -lt $Seconds * 1000) {
  $now = $sw.ElapsedMilliseconds
  while ($ev.Count -gt 0 -and $now -ge $ev[0][0]) {
    switch ($ev[0][1]) {
      'sd' { Key $true $true }
      'su' { Key $false $true }
      'ad' { Key $true $false; $log.Add("SW $($sw.ElapsedMilliseconds) $($ev[0][2])") }
      'au' { Key $false $false }
    }
    $ev.RemoveAt(0)
  }
  $bmp = New-Object System.Drawing.Bitmap $winW, $winH
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $dc = $g.GetHdc(); [RecW]::PrintWindow($h, $dc, 2) | Out-Null; $g.ReleaseHdc($dc); $g.Dispose()
  $c = $bmp.Clone($crop, $bmp.PixelFormat)
  $ph = 0
  for ($i = 0; $i -lt 5; $i++) { if ($c.GetPixel($boxX[$i], $boxY).GetBrightness() -lt 0.3) { $ph = $i + 1 } }
  $c.Save(("{0}\frames\f{1:D5}.png" -f $Out, $n), [System.Drawing.Imaging.ImageFormat]::Png)
  $c.Dispose(); $bmp.Dispose()
  $log.Add("F $n $now $ph"); $n++

  # Phasenwechsel erkennen: neue Phase muss StableMs lang stehen, dann Ansage
  if ($ph -gt 0) {
    if ($null -eq $cur) { $cur = $ph }                                   # Startphase nicht ansagen
    elseif ($ph -ne $cur) {
      if ($ph -ne $cand) { $cand = $ph; $candSince = $now }
      elseif ($now - $candSince -ge $StableMs -and $ev.Count -eq 0) {
        $t = $sw.ElapsedMilliseconds
        $ev.Add(@($t, 'ad', $ph)); $ev.Add(@(($t + 450), 'au', 0))         # Flanke -> Ansage
        $ev.Add(@(($t + 1500), 'sd', 0)); $ev.Add(@(($t + 1950), 'su', 0)) # wieder scharf machen
        $cur = $ph; $cand = 0; $flips++
      }
    } else { $cand = 0 }
  }
  $wait = 100 - ($sw.ElapsedMilliseconds - $now); if ($wait -gt 5) { Start-Sleep -Milliseconds $wait }
}
# offene Tastenereignisse abschliessen, dann Sa wieder nach rechts
foreach ($e in $ev) { switch ($e[1]) { 'sd' { Key $true $true } 'su' { Key $false $true } 'au' { Key $false $false } } ; Start-Sleep -Milliseconds 450 }
Key $true $false; Start-Sleep -Milliseconds 450; Key $false $false
$log.Add("END $($sw.ElapsedMilliseconds)")
[IO.File]::WriteAllLines("$Out\log.txt", $log)
"$n Bilder, $flips Ansagen"
