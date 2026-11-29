# Baut aus einer Aufnahme von record_demo.ps1 das Demo-Video.
# Aufruf: python make_demo_video.py <aufnahme-ordner> <wav-ordner> <titelbild.png> <ausgabe.mp4> <wav1> <wav2> ...
#   wav1..n = Ansage-Dateien in der Reihenfolge der Schalter-Flanken (SW-Zeilen in log.txt);
#   ohne Angabe: Datei aus dem erkannten Feld der SW-Zeile (1..5 = t2, t1, normal, speed1, speed2)
# Bild: Display 320x180 -> 1152x648 auf 1280x720, dunkler Rand; Ton: App-WAVs an den Flanken-Zeitpunkten.
import os, subprocess, sys, wave, array

rec, wavdir, title, out = sys.argv[1:5]
files = sys.argv[5:]
TITLE_S = 3.0        # Dauer Titelbild
LATENCY = 0.05       # Flanke -> playFile (ein Loop-Durchlauf)
RATE = 22050

FIELD_WAV = {1: "t2.wav", 2: "t1.wav", 3: "normal.wav", 4: "speed1.wav", 5: "speed2.wav"}
frames, flips, fields, end = [], [], [], None
for line in open(os.path.join(rec, "log.txt")):
    p = line.split()
    if p[0] == "F": frames.append((int(p[1]), int(p[2])))
    elif p[0] == "SW":
        flips.append(int(p[1])); fields.append(int(p[2]) if len(p) > 2 else 0)
    elif p[0] == "END": end = int(p[1])
if not files: files = [FIELD_WAV[f] for f in fields]
assert len(flips) == len(files), "Anzahl Ansagen passt nicht zu den Flanken"
for t_ms, name in zip(flips, files): print("Ansage %6.1f s  %s" % (t_ms / 1000, name))

# --- Bildfolge mit echten Zeitabstaenden (concat demuxer) ---
lst = os.path.join(rec, "frames.txt")
with open(lst, "w") as f:
    for i, (n, t) in enumerate(frames):
        nxt = frames[i + 1][1] if i + 1 < len(frames) else end
        f.write("file '%s'\nduration %.3f\n" % (os.path.abspath(os.path.join(rec, "frames", "f%05d.png" % n)).replace("\\", "/"), (nxt - t) / 1000))
    f.write("file '%s'\n" % os.path.abspath(os.path.join(rec, "frames", "f%05d.png" % frames[-1][0])).replace("\\", "/"))

# --- Tonspur ---
total = TITLE_S + end / 1000 + 0.5
mix = array.array("i", [0]) * int(total * RATE)
for t_ms, name in zip(flips, files):
    w = wave.open(os.path.join(wavdir, name))
    assert w.getframerate() == RATE and w.getnchannels() == 1 and w.getsampwidth() == 2
    s = array.array("h", w.readframes(w.getnframes()))
    start = int((TITLE_S + t_ms / 1000 + LATENCY) * RATE)
    for i, v in enumerate(s):
        if start + i < len(mix): mix[start + i] += v
pcm = array.array("h", [max(-32768, min(32767, v)) for v in mix])
apath = os.path.join(rec, "audio.wav")
with wave.open(apath, "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(pcm.tobytes())

# --- Zusammenbau: Titelbild (1280x720) + Display-Bilder (skaliert, mittig auf dunklem Grund) ---
fc = ("[0:v]fps=25,format=yuv420p,setsar=1[t];"
      "[1:v]scale=1152:648:flags=lanczos,pad=1280:720:(ow-iw)/2:(oh-ih)/2:color=0x1b1f24,"
      "fps=25,format=yuv420p,setsar=1[m];[t][m]concat=n=2:v=1:a=0[v]")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-t", str(TITLE_S), "-i", title,
                "-f", "concat", "-safe", "0", "-i", lst, "-i", apath,
                "-filter_complex", fc, "-map", "[v]", "-map", "2:a",
                "-c:v", "libx264", "-crf", "18", "-preset", "slow", "-c:a", "aac", "-b:a", "160k",
                "-ar", "44100", "-shortest", "-movflags", "+faststart", out], check=True)
print("fertig:", out, "%.1f s" % total)
