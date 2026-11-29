# FPhase – Flugphasen / Flight Modes

Lua-App für Jeti-Sender (DC/DS-16/24). Sie empfiehlt für den **Prestige 2PK PRO** mit **Eagle 2 PRO**
laufend eine Flugphase (Thermik 2, Thermik 1, Normal, Speed 1, Speed 2) und zeigt Soll- und Ist-Fahrt.
Die Ansage kommt per Schalter. Die App ist deutsch oder englisch, je nach Spracheinstellung des Senders.

![Anzeige im Demo-Modus](FPhase_Anzeige.png)

## Demo-Videos

Aufgenommen im JETI-Studio-Emulator im Demo-Modus, mit den Ansagen der App (je ca. 1:48 min):

- **Deutsch:** [FPhase_Demo_DE.mp4 abspielen](https://github.com/eichmyve/FPhase/raw/main/FPhase_Demo_DE.mp4)
- **English:** [FPhase_Demo_EN.mp4 play](https://github.com/eichmyve/FPhase/raw/main/FPhase_Demo_EN.mp4)

## So rechnet die App

- Netto = TEK-Vario (8 s gemittelt) + Eigensinken aus der Polare bei der Ist-Fahrt (IAS, sonst GPS)
- Soll-Fahrt nach MacCready aus der Polare, angepasst ans Fluggewicht
- Phase aus der Soll-Fahrt. Beim Kreisen (GPS-Kurs) Thermik 1 oder 2 je nach Steigen

Ausführlich steht das in der Anleitung (siehe unten).

## Anleitungen

Installieren, Einrichten, Anzeige, Ansage und ausführlich, was die App rechnet:

- **Deutsch:** [Anleitung lesen](https://eichmyve.github.io/FPhase/FPhase_Anleitung.html) · [PDF](https://eichmyve.github.io/FPhase/FPhase_Anleitung.pdf)
- **English:** [Read the manual](https://eichmyve.github.io/FPhase/FPhase_Manual_EN.html) · [PDF](https://eichmyve.github.io/FPhase/FPhase_Manual_EN.pdf)

## Installieren

Den Inhalt von `jeti/Apps/` auf die SD-Karte des Senders nach `Apps/` kopieren:

- `FPhase.lc`
- `FPhase/de/*.wav` und `FPhase/en/*.wav`

Dann am Sender unter Benutzerapplikationen **FPhase** hinzufügen und den Lua-Bildschirm **Flugphasen** als Telemetrie wählen.

## Inhalt

| Pfad | Inhalt |
|---|---|
| `quelle/FPhase.lua` | Quelltext |
| `jeti/Apps/` | Fertig für den Sender: kompilierte App (`.lc`, mit LCDUMP im Emulator erzeugt) und Ansagen |
| `FPhase_Anleitung.html/.pdf`, `FPhase_Manual_EN.html/.pdf` | Anleitung deutsch / englisch, als Webseite und PDF |
| `FPhase_Demo_DE.mp4`, `FPhase_Demo_EN.mp4` | Demo-Videos aus dem Emulator, mit den Ansagen der App |
| `prestige_2pk_pro_uebergabe.md` | Entwicklungsnotiz: Polare, Flugphasen, Sensoren, Speicher, Testverlauf |
| `werkzeuge/` | Tests am PC (Lua 5.3 über `runlua.py`), Skripte für den Emulator und die Demo-Videos |

## Tests

```powershell
cd werkzeuge
python runlua.py layout_test.lua ..\quelle\FPhase.lua
```

Weitere Tests: `test.lua`, `demo_test.lua`, `ias_test.lua`, `eagle_test.lua`. `runlua.py` braucht das Python-Paket `lupa`.

## Stand

Version 1.8. Am PC und im JETI-Studio-Emulator getestet, am Sender (DC/DS-24) am Boden angesehen. Im Flug ist die App noch nicht getestet.
Die Polare ist aus dem Herstellerdiagramm abgelesen.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
