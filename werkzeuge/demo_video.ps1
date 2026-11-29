# Komplettablauf Demo-Video fuer die Sprache, auf die der Emulator gerade eingestellt ist.
# Aufruf: demo_video.ps1 -Lang de|en -Work <arbeitsordner> -Title <titelbild.png> -Video <ausgabe.mp4>
# Voraussetzung: Emulator laeuft, FPhase als Benutzer-App im Modell, Sa steht rechts.
# Demo und Ansage-Schalter setzt die Testkopie selbst (ab v1.8).
param([string]$Lang, [string]$Work, [string]$Title, [string]$Video)
$w = $PSScriptRoot
$src = Join-Path (Split-Path $w) "quelle\FPhase.lua"
$dst = "$env:LOCALAPPDATA\JETI-Studio\Emulator\Apps\FPhase.lua"
if (Test-Path $Work) { Remove-Item $Work -Recurse -Force }
# Testkopie: jede Ansage zusaetzlich in der Lua-Konsole
$t = [IO.File]::ReadAllText($src).Replace('local ok = system.playFile(AUDIO_DIR .. PF[rec], AUDIO_QUEUE)',
  'local ok = system.playFile(AUDIO_DIR .. PF[rec], AUDIO_QUEUE); print("ANSAGE " .. AUDIO_DIR .. PF[rec])')
# Demo und Ansage-Schalter Sa fest in der Testkopie (unabhaengig von den Einstellungen im Emulator-Modell)
$t = $t.Replace('demo  = system.pLoad("demo", 0)', 'demo  = 1').Replace('sw    = system.pLoad("sw")', 'sw    = system.createSwitch("Sa", "S", 1)')
[IO.File]::WriteAllText($dst, $t, (New-Object Text.UTF8Encoding $false))
& "$w\emu.ps1" Clear Reload | Out-Null
& "$w\record_demo.ps1" -Out $Work
& "$w\emu.ps1" "cap:console_$Lang" | Out-Null
Copy-Item $src $dst -Force                      # saubere App zurueck
& "$w\emu.ps1" Clear Reload | Out-Null
Add-Type -AssemblyName System.Drawing
$b = [System.Drawing.Bitmap]::FromFile("$w\cap\console_$Lang.png")
$b.Clone((New-Object System.Drawing.Rectangle 0, 555, 708, 85), $b.PixelFormat).Save("$Work\console.png"); $b.Dispose()
Copy-Item $Title "$Work\title.png"
& python -I "$w\make_demo_video.py" $Work (Join-Path (Split-Path $w) "jeti\Apps\FPhase\$Lang") "$Work\title.png" $Video
