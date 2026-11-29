import subprocess, wave, json, math
FPS=25
SEG=[ # key, vario, kmh, circling, narration (espeak), subtitle
 ("title", -0.3, 34, False,
  "Die Flugphasen App für den Prestige zwei P K PRO. Sie nutzt Vario und GPS des Eagle zwei PRO.",
  "Flugphasen-App für den Prestige 2PK PRO – mit Vario und GPS des Eagle 2 PRO"),
 ("normal", -0.3, 34, False,
  "Geradeausflug in ruhiger Luft. Die App empfiehlt Normal, etwa vierunddreissig Kilometer pro Stunde. Das ist das beste Gleiten.",
  "Ruhige Luft: Empfehlung „Normal“, ca. 34 km/h – bestes Gleiten"),
 ("speed1", -1.9, 52, False,
  "Das Modell gerät in sinkende Luft. Aus TEK Vario und Polare schätzt die App die Luftmasse und berechnet die Sollfahrt. Empfehlung: Speed eins.",
  "Sinkende Luft: aus TEK-Vario + Polare → Sollfahrt → „Speed 1“"),
 ("speed2", -3.0, 62, False,
  "Noch stärkeres Saufen. Jetzt lohnt sich mehr Fahrt: Speed zwei, Klappen zwei Millimeter hoch.",
  "Starkes Saufen: „Speed 2“, Klappen 2 mm hoch"),
 ("therm1", 1.6, 28, True,
  "Thermik! Das Modell kreist. Die App erkennt das Kreisen am GPS Kurs. Bei gutem Steigen empfiehlt sie Thermik eins.",
  "Kreisen erkannt (GPS-Kurs), gutes Steigen → „Thermik 1“"),
 ("therm2", 0.4, 25, True,
  "In schwacher, enger Thermik wird es Thermik zwei, mit maximaler Wölbung und langsamster Fahrt.",
  "Schwache, enge Thermik → „Thermik 2“: max. Wölbung, langsam"),
 ("outro", 0.4, 25, True,
  "Per Schalter sagt die App die Empfehlung jederzeit an. Gute Flüge!",
  "Ansage jederzeit per Schalter – gute Flüge!"),
]
def dur(f):
    w=wave.open(f); return w.getnframes()/w.getframerate()
segs=[]; t=0
for i,(k,va,kmh,circ,nar,sub) in enumerate(SEG):
    f=f"nar_{k}.wav"
    subprocess.run(["espeak-ng","-v","de","-s","145","-w",f,nar],check=True)
    d=dur(f)
    if k in ("title","outro"): L=d+2.5
    else: L=max(15.0, 1.0+d+1.0+2.5)   # Erzählung, dann Schalter + Ansage
    segs.append(dict(key=k,t0=t,t1=t+L,va=va,kmh=kmh,circ=circ,nar=f,nard=d,sub=sub,
                     flip=(t+L-2.8) if k not in ("title","outro") else None))
    t+=L
json.dump(segs,open("segs.json","w"),indent=1)
# Sensorverlauf pro Frame
N=int(t*FPS); rows=[]; course=90.0
def seg_at(tt):
    for s in segs:
        if tt<s["t1"]: return s
    return segs[-1]
prev=None
for n in range(N):
    tt=n/FPS; s=seg_at(tt)
    i=segs.index(s); p=segs[i-1] if i>0 else s
    a=min(1,(tt-s["t0"])/2.0)          # 2 s Uebergang
    va=p["va"]+(s["va"]-p["va"])*a; kmh=p["kmh"]+(s["kmh"]-p["kmh"])*a
    circ = s["circ"] and (tt-s["t0"]>2.0 or p["circ"])
    if circ: course=(course+45/FPS)%360
    sw = 1 if (s["flip"] and s["flip"]<=tt<s["flip"]+1.0) else -1
    rows.append(f"{va:.3f} {kmh:.2f} {course:.2f} {sw} {int(circ)}")
open("sensors.txt","w").write("\n".join(rows))
print("Dauer %.1f s, %d Frames"%(t,N))
for s in segs: print(s["key"],round(s["t0"],1),round(s["t1"],1),round(s["nard"],1))
