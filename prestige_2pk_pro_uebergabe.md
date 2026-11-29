# Übergabe: Prestige 2PK PRO – Polare, Flugphasen, Klappen

## Modell & Flächen (Hersteller)
- Spannweite 4000 mm (2PK: 3900 mm)
- Flügelfläche 2PK PRO: 81,26 dm² (2PK: 79,30 dm²)
- X-Leitwerk 7,33 dm², V-Leitwerk 8,84 dm²
- Gesamtfläche PRO: 88,59 dm² (X) / 90,10 dm² (V)
- Grenzen PRO: F5J 12 g/dm² → 1063 g (X) / 1081 g (V); GPS-Light 33 g/dm² → 2923 g (X) / 2973 g (V)

## Betrachteter Fall: PRO, 2600 g, GPS-Light
- Flächenbelastung Flügel: 32,0 g/dm²; Gesamtfläche: 29,3 (X) / 28,9 (V) g/dm²
- Ballast-Reserve bis GPS-Light-Limit: ~320 g (X) / ~370 g (V)
- CL = 2mg/(ρ·S·v²), ρ = 1,225 kg/m³ → CL ≈ 51,25 / v² (v in m/s)

## Polare (abgelesen aus Herstellerdiagramm, grüne durchgezogene Linie)
| v (m/s) | v (km/h) | L/D | Sinken (m/s, = v/(L/D)) | CL |
|---|---|---|---|---|
| 6,3 | 23 | ~17 | ~0,37 | 1,29 (Abriss) |
| 7 | 25 | ~26 | 0,27 | 1,05 |
| 8 | 29 | ~30 | 0,27 | 0,80 |
| 9,5 | 34 | 32,8 (max) | 0,29 | 0,57 |
| 12 | 43 | 29,5 | 0,41 | 0,36 |
| 14 | 50 | 25 | 0,56 | 0,26 |
| 16 | 58 | 21 | 0,76 | 0,20 |
| 18 | 65 | 17 | 1,06 | 0,16 |
| 20 | 72 | 13,8 | 1,45 | 0,13 |
| 22 | 79 | 11,3 | 1,95 | 0,11 |
| 23,4 | 84 | 9,9 | 2,36 | 0,09 |

## Flugphasen
Klappentiefe innen (gemessen): 70 mm → mm = 70 · sin(Winkel). Messung an der Klappen-Hinterkante innen.

| Phase | Klappen (zusätzl. zur Werkswölbung) | mm bei 70 mm Tiefe | v (km/h) | CL | L/D |
|---|---|---|---|---|---|
| Thermik 2 | +5° (bis 8°) | +6,1 mm (bis 9,7 mm) | 23–25 (geschätzt) | 1,21–1,05 | 22–26 |
| Thermik 1 | +3° | +3,7 mm | 25–29 | 1,05–0,80 | 26–30, min. Sinken |
| Normal | 0° | 0 mm | 32–40 | 0,63–0,42 | 31,5–32,8 |
| Speed 1 | −0,8° | −1 mm | 43–58 | 0,36–0,20 | 29,5–21 |
| Speed 2 | −1,6° | −2 mm | 58–72 | 0,20–0,13 | 21–14 |

Anleitung: Thermik +1…+5 mm = +0,8°…+4,1°; Snap-Flap max. 5 mm = 4,1°. Thermik 2 (+5° = 6,1 mm) liegt über dem Anleitungs-Maximum.
Aufteilung Speed 1/2 nach Geschwindigkeit ist eine Annahme (nicht vom Hersteller).

Klappenwerte von der 2PK-Seite; laut Hersteller ist das Setup des PRO sehr ähnlich.

## Weitere Herstellerangaben
- 2PK: Klappen/Querruder-Tiefe 28 % über die ganze Spannweite; Snap-Flap empfohlen
- 2PK gemessene Sinkrate: Strecke 0,35–0,4 m/s, volle Wölbung 0,25–0,3 m/s
- PRO V-Leitwerk-Setup (Jo Grini): SP 107–121 mm (getestet 1070–2800 g); Höhe 18/18 mm (25 mm hoch mit Bremse); Höhen-Beimischung Speed 1: 0,5 mm tief, Speed 2: 1 mm tief, Thermik: 0–1 mm tief; Bremse 7 mm halb / 9 mm voll
- PRO X-Leitwerk: Höhe ca. 20 mm tief / 12 mm hoch, Seite ca. 40 mm je Seite
- Randverbinder 8° empfohlen für sehr leichte Modelle und V-Leitwerk

## Bauanleitung 2025 (PDF, gilt für 2PK; V-Leitwerk-Teil ausdrücklich auch PRO)
- Wölbung Thermik: **+1 bis +5 mm** an den Klappen, gleichmässig über die ganze Hinterkante
- Reflex Strecke/Speed: **−1 mm und −2 mm** (→ Speed 1 / Speed 2)
- Snap-Flap: bis 5 mm Klappe bei vollem Höhenruder
- Butterfly: Klappen so weit wie möglich (70–85°, nie über 85–90° → Scharnierschaden); Querruder dabei 1 mm hoch
- Klappen-Servoarm ca. 20° Vorlauf Richtung Klappe, per Offset auf 90° trimmen
- SP Start: **110 mm** (alle Bedingungen), **112 mm** bei ruhiger Luft (bezieht sich auf das X-Leitwerk-Grundmodell)
- Höhe (X-Leitwerk, Anleitung): neutral = Hinterkante 24 mm vom Rumpf; **15 mm hoch / 17 mm tief**; bei voller Bremse ca. 11 mm tief, +6 mm Reserve tief einplanen
- Seite: ca. 30 mm (über 40 mm bremst eher, statt zu gieren)
- Nasenkonus hinten um bis zu 105 mm kürzbar (SP-Anpassung)
- V-Leitwerk zusätzlich: Seite 13 mm hoch / 14 mm tief
- Querruder-Ausschläge: im „Settings Sheet“ der Anleitung (Bild, nicht als Text auslesbar)

## Abweichungen zu klären
- Klappen in mm (Anleitung) statt Grad (2PK-Webseite): +3°/+5° ≈ ? mm hängt von der Klappentiefe ab – Klappentiefe am PRO messen und umrechnen (mm ≈ Tiefe · sin(Winkel); z. B. 50 mm Tiefe: 3° ≈ 2,6 mm, 5° ≈ 4,4 mm)
- X-Leitwerk Höhe: Anleitung 15 hoch / 17 tief vs. bisher notiert 20 tief / 12 hoch (PRO-Webseite) – PRO-Angabe hat Vorrang, Anleitung ist 2PK
- Seite: Anleitung 30 mm vs. PRO-Webseite ca. 40 mm

## Quellen
- https://cdn.shopify.com/s/files/1/0566/2762/6173/files/prestigeinstructions2025.pdf (Bauanleitung 2025)
- https://f3j.com/pages/prestige-pk2-pro
- https://f3j.com/pages/prestige-2pk
- Herstellerdiagramm L/D über Vx und Flächentabelle (vom Nutzer hochgeladen)

## Offen
- Instructions gelesen (s. o.). Separate „Settings“-Seite auf f3j.com nicht verlinkt gefunden; Querruder-Werte nur als Bild im PDF
- Ballast: keine Angaben zu Ballastpositionen/-gewichten in der Anleitung (nur: Rumpfboden für Ballaststab freihalten)
- Klappentiefe innen gemessen (70 mm), umgerechnet. Offen: Tiefe aussen/Querruder messen, falls gleiche mm über die ganze Hinterkante gewünscht

---

# Teil 2: Jeti-Lua-App „Flugphasen“ (FPhase)

## Paketinhalt (prestige_paket.zip)
- `prestige_2pk_pro_uebergabe.md` – diese Datei
- `jeti/Apps/FPhase.lc` – **die App für den Sender** (kompiliert mit LCDUMP im Emulator, ab v1.4)
- `quelle/FPhase.lua` – Quelltext der App (Lua 5.3). Nach jeder Änderung die .lc neu erzeugen. Nicht zusammen mit der .lc auf den Sender legen
- `jeti/Apps/FPhase/de/*.wav` und `jeti/Apps/FPhase/en/*.wav` – Ansagen t2, t1, normal, speed1, speed2 (Windows-Stimmen Hedda bzw. Zira, 16 Bit mono 22050 Hz; ab v1.2)
- `FPhase_Emulator.png` – echte Bilder aus dem Jeti-Studio-Emulator (v1.2, Vollbild, Demo-Modus, oben Deutsch, unten Englisch)
- `FPhase_Bildschirme.png` – frühere Nachbildung (v1.0); **veraltet**
- `FPhase_Erklaervideo.mp4` – Erklärvideo 93 s mit Ton (zeigt noch das Layout von v1.0; **veraltet**, ersetzt durch die Demo-Videos)
- `FPhase_Anleitung.html` – Anleitung (Deutsch, v1.8): Installieren inkl. USB-Verbindung, Einrichten, Anzeige, Ansage, ausführlich was gerechnet wird (Mittelung, Kreiserkennung, Polare/Gewicht, Netto, MacCready mit Beispielen, Phasengrenzen), Demo, Grenzen. Nur Jeti-taugliches HTML (h1/h2/p/ul/b/i, keine Tabellen/CSS)
- `FPhase_Manual_EN.html` – dieselbe Anleitung auf Englisch (Menünamen wie im englischen Emulator)
- `FPhase_Anleitung.pdf`, `FPhase_Manual_EN.pdf` – die Anleitungen als PDF (A4, je 4 Seiten), aus dem HTML mit Edge headless gedruckt, mit eigener Druck-Gestaltung
- `FPhase_Demo_EN.mp4` – Demo-Video v1.8 auf Englisch, 108 s, 1280×720: Titelbild, dann echtes Emulator-Display im Demo-Modus über einen ganzen Durchlauf, mit grossen Soll-/Ist-Zahlen; Ton = die englischen Ansagen der App, jeweils ca. 1 s nach dem Wechsel der Anzeige (Schalter automatisch umgelegt); ohne Untertitel, ohne Installation/Einrichtung
- `FPhase_Demo_DE.mp4` – dasselbe Demo-Video auf Deutsch (v1.8, 108 s): Titel „Flugphasen“, deutsches Display mit grossen Soll-/Ist-Zahlen, deutsche Ansagen der App (Hedda)
- `werkzeuge/` – Test- und Video-Skripte (Lua-Mock des Jeti-API, Simulation, Rendering)
  - `runlua.py` – führt die Lua-Tests unter Windows aus (Lua 5.3 über `pip install lupa`): `python runlua.py demo_test.lua ..\quelle\FPhase.lua de` (oder `en`)
  - `demo_test.lua` – Test des Demo-Modus ohne Sensoren
  - `eagle_test.lua` – Test mit den echten Eagle-Werten (Vario, Abs. Höhe, Groundspeed, Track, Airspeed, alle Fahrten in m/s): Vorschlag, Umrechnung, Kreiserkennung über Track
  - `layout_test.lua` – Test des Layouts (ab v1.8): Soll-Zahl links, Ist-Zahl rechts, Phase dazwischen, kein Balken, Senderfarben, Kreisen
  - `ias_test.lua` – Test der IAS (ab v1.3): Sensorvorschlag, Gleitflug mit Gegen-/Rückenwind mit und ohne IAS, bewusst „---“, ungültige IAS
  - `start_emu.ps1` – startet dc-sim und bestätigt „Start transmitter?“ (aus Projekt AirPlane)
  - `emu.ps1` – Emulator-Knöpfe per Maus drücken und Bilder nach `werkzeuge\cap` speichern, z. B. `emu.ps1 Menu "left*4" Enter "cap:apps"`
  - `record_demo.ps1` – nimmt das Emulator-Display (ohne Statuszeile) als Bildfolge auf, erkennt im Bild das gefüllte Feld der Phasenleiste und legt den Ansage-Schalter Sa um, sobald eine neue Phase 0,7 s steht (Ansage ≈ 1 s nach dem Wechsel); Log mit Zeitstempeln und Feld
  - `make_demo_video.py` – baut daraus mit ffmpeg das Video: Titelbild + Bildfolge in Echtzeit, die passende App-WAV (aus dem erkannten Feld) an jedem Schalter-Zeitpunkt
  - `demo_video.ps1` – ganzer Ablauf für eine Sprache (Testkopie mit Ansage-Ausgabe, Aufnahme, saubere App zurück, Video): `demo_video.ps1 -Lang de -Work <ordner> -Title titel_de.png -Video <datei.mp4>`; Emulator vorher auf die Sprache stellen, Demo = Ein, Sa = Ansage-Schalter und rechts
  - `titel_de.png`, `titel_en.png` – Titelbilder der Demo-Videos

## Sensoren (Eagle 2 PRO, RC Electronics, über JetiEx)
- Eagle 2 PRO: TEK-Sonde am Pte-Port. **Jeti berechnet daraus eine IAS (Fahrt)** – Hinweis des Nutzers, 28.11.2026 (frühere Annahme „keine Fahrtmessung“ war falsch)
- Benötigt: **Vario** (TEK-kompensiert, Pflicht), **Fahrt**: IAS (empfohlen) oder ersatzweise GPS-Geschwindigkeit, **GPS-Kurs** (empfohlen, Kreiserkennung)
- **Werte des Eagle 2 PRO (Angabe Nutzer, 28.11.2026):**
  | Wert | Einheit | Bedeutung | App-Zeile |
  |---|---|---|---|
  | Vario | m/s | TEK-Vario, mit Geschwindigkeit kompensiert, im Eagle 1,5 s gefiltert | TEK-Vario |
  | Abs. Höhe | m | absolute Höhe | – (nicht benutzt) |
  | Groundspeed | m/s | GPS-Geschwindigkeit über Grund | GPS-Geschw. |
  | Track | ° | GPS-Kurs | GPS-Kurs |
  | Airspeed | m/s | Fahrt, aus der TEK-Düse gerechnet | Fahrt IAS |
  - Der Vario-Wert ist schon kompensiert; die App rechnet nichts nach: Netto = Vario + Eigensinken laut Polare bei Airspeed. Zusätzlich mittelt die App das Vario über 8 s (Thermik-Entscheid, Netto)
  - Vor v1.5 kannte der Vorschlag „Track“ nicht (nur course/kurs/heading/cog) → behoben
- App schlägt per Stichwort vor, bevorzugt Gerät mit „eagle“ im Namen:
  - Vario: vario/climb/steig · IAS: ias/airspeed/luftgeschw/fahrt (nicht „gps“) · GPS: speed/geschw/ground (nicht „ias“/„air“) · Kurs: course/kurs/heading/cog/track/trk
- Variofilter im Eagle (Sekunden) glättet das Vario; ob er auch die IAS glättet, ist offen. Die App mittelt Vario (8 s) und Fahrt (4 s) zusätzlich selbst

## Logik der App
- Kreisen (Kursänderung > 10 °/s, aus < 5 °/s) → Thermik; Mittelwert (8 s) startet beim Einkreisen neu
  - Mittel < 0,8 m/s → Thermik 2, sonst Thermik 1
- Ohne Kurs-Sensor: Thermik, wenn Mittel > 0,5 m/s
- Geradeaus: Netto = Ø-Vario + Polarensinken(Fahrt), Fahrt = IAS wenn gewählt und gültig, sonst GPS-Geschwindigkeit (ab v1.3); Sollfahrt nach MacCready (max. v/(MC + s(v) − w)); steigt Luft stärker als MC + min. Sinken → 27 km/h
- Phasengrenzen (km/h bei 2600 g, skaliert mit √(m/2600)): <25 T2 | <30,5 T1 | <41,5 Normal | <58 Speed 1 | sonst Speed 2
- Ansage bei Schalter-Flanke (WAV aus `de/` oder `en/`, Fallback Zahl 1–5), optional Sollfahrt in km/h
- **Sprache (ab v1.2):** `system.getLocale()` = "de" → Deutsch, jede andere Sprache → Englisch (App-Name „Flugphasen“ / „Flight Modes“, Menü, Anzeige, Ansagen). Die Sprache wird beim Laden der App gelesen; nach dem Umstellen am Sender App neu laden bzw. Sender neu starten
- **Telemetrie als Vollbild (ab v1.2, `registerTelemetry` Grösse 4):** empfohlene Phase gross in der Mitte, darunter Leiste T2 | T1 | N | S1 | S2 mit der empfohlenen Phase schwarz gefüllt, unten links Soll-Fahrt bzw. „Kreisen“, unten rechts Netto bzw. Mittel. Auf Sendern ohne Farbe (kein `lcd.setColor`) wird die empfohlene Phase zusätzlich umrahmt
- Ansage-Schalter: keine Ansage beim Start, auch wenn der Schalter schon auf „ein“ steht (ab v1.1)
- **Ab v1.7 entfernt** (Wunsch nach Test am Sender). **Layout ab v1.8:** links die Soll-Fahrt, rechts die Ist-Fahrt (gemittelt, 4 s) als grosse Zahlen (FONT_MAXI, darüber „Soll“/„Ist“, darunter „km/h“), dazwischen die Phase (FONT_MAXI, wenn zu breit FONT_BIG); darunter Phasenleiste, unten Netto bzw. Kreisen/Mittel. (v1.7: Soll über, Ist unter der Phase.) Frühere Abweichungsanzeige (v1.5–1.6): waagrechter Balken unter der Phasenleiste. Mitte (senkrechte Marke) = Soll-Fahrt; Balken nach links = zu langsam, nach rechts = zu schnell; Bereich ±20 km/h, Teilstriche bei ±10 km/h. Farbe: grün bis ±3 km/h, orange bis ±8 km/h, darüber rot (ohne Farbdisplay schwarz). Ist-Fahrt = die gemittelte Fahrt (IAS bzw. GPS, 4 s), mit der auch das Netto gerechnet wird; gilt auch beim Kreisen (Soll dann ≈ 27 km/h)
- Vollbild zeigt links oben die Fahrtquelle („IAS“ oder „GPS“), im Demo rechts oben „DEMO: …“ (ab v1.3)
- Sensorwahl „---“ wird gespeichert (Schlüssel `<name>No` = 1): bewusst ohne IAS fliegen bleibt auch nach Neustart so (ab v1.3)
- Grenze nur noch ohne IAS: GPS-Fahrt ≠ Fahrt, Wind verfälscht Netto. Test mit 20 km/h Rückenwind: nur GPS → fälschlich Thermik 1, mit IAS → richtig Normal

## Speicherbedarf und Jeti-Regeln (Prüfung v1.4, 28.11.2026)
Regeln aus der Jeti-Lua-API, wie in JetiDeck/XC-Flight verwendet:
| Regel | FPhase v1.4 | |
|---|---|---|
| max. 10 Lua-Apps gleichzeitig | 1 App | ok |
| je App max. 2 Formulare / 2 Telemetriefenster | 1 Formular, 1 Telemetrie (Vollbild) | ok |
| gespeicherte Parameter (pSave) < 30 | 11 (4 Sensoren + 7 Werte) | ok |
| 50 kB Lua-Speicher – nur alte DC/DS-16/DC/DS-14 | .lc ≈ 21 kB | passt; als .lua (≈ 30 kB) neben weiteren Apps knapp |
| DS-12, DC/DS-24: gemeinsamer Speicher, keine feste Grenze dokumentiert | .lc ≈ 21 kB | ok |
| Ganzzahlen 32 bit: Sensor-IDs passen nicht | IDs als Text gespeichert | ok (ab v1.4) |
| keine Tabellen/Closures in `loop()`/Anzeige (kein Speicherwachstum) | Betrieb 3 × gemessen, konstant | ok |
| Rechenzeit je Aufruf begrenzt | Sollfahrt-Suche ≈ 70 Schritte je loop | ok, im Emulator ohne Abbruch |

Messung im Emulator (dc-sim FW 6.00), `collectgarbage("count")`, Grundlast 41,6 kB (Messprogramm + CH_Glide):
| | Datei | Speicher im Betrieb |
|---|---|---|
| v1.3 .lua (vor Optimierung) | 17,8 kB | ≈ 31 kB, Menü offen +1 kB |
| v1.4 .lua | 19,1 kB | ≈ 30,4 kB |
| v1.4 .lc | 13,1 kB | ≈ 20,5 kB (−33 %) |
| v1.5 .lc (mit Abweichungsanzeige, „Track“) | 13,6 kB | ≈ 21,1 kB |
| v1.6 .lc (Senderfarben) | 13,9 kB | ≈ 21 kB (nicht neu gemessen) |
| v1.7 .lc (Soll/Ist, ohne Balken) | 13,5 kB | ≈ 21 kB (nicht neu gemessen) |
| **v1.8 .lc** (grosse Zahlen links/rechts) | **13,8 kB** | ≈ 21 kB (nicht neu gemessen) |

Änderungen in v1.4:
- Sensoren als Text „id,param,einheit“ gespeichert (Schlüssel `vario`, `ias`, `speed`, `course`; „-“ = bewusst keiner). Vorher als Zahl → auf dem Sender (32 bit) wären grosse IDs nach Neustart nicht wiedergefunden worden. Alte Schlüssel (`varioId` …) werden ignoriert; nach dem Update schlägt die App die Sensoren neu vor
- Einheit wird mitgespeichert: ist der Empfänger beim Laden des Modells noch aus, rechnet die App trotzdem richtig (vorher wurde km/h dann als m/s genommen)
- nur die gewählte Sprache bleibt im Speicher; Sensorliste nur bei offenem Menü (`closeForm`); `destroy()` meldet das Telemetriefenster ab
- Testschnittstelle `FPHASE_TEST` nur noch, wenn `FPHASE_TESTMODE` gesetzt ist (Tests am PC); auf dem Sender bleibt das gemeinsame `_G` aller Apps sauber
- Im Emulator mit Sensoren nicht messbar: auf dem Sender belegt die Sensorliste bei offenem Menü zusätzlich ein paar kB (wird beim Schliessen freigegeben)

## Einstellungen / Settings (App-Menü)
| Deutsch | English | Bedeutung |
|---|---|---|
| TEK-Vario (Pflicht) | TEK vario (required) | Vario des Eagle, TEK-kompensiert (Sonde am Pte-Port) |
| Fahrt IAS (empfohlen) | Airspeed IAS (recommended) | IAS aus der TEK-Sonde; wenn gewählt, rechnet die App damit (windunabhängig) |
| GPS-Geschw. (ohne IAS) | GPS speed (if no IAS) | Ersatz, wenn keine IAS gewählt oder IAS ungültig |
| GPS-Kurs (Kreiserk.) | GPS course (circling) | Kursänderung > 10 °/s = Kreisen → Thermik |
| Ansage-Schalter | Announce switch | Ansage der Phase bei jedem Umlegen auf „ein“ |
| Fluggewicht (g) | Flying weight (g) | Std. 2600 g; skaliert Polare und Phasengrenzen (Ballast!) |
| MacCready (m/s) | MacCready (m/s) | Std. 0; erwartetes Steigen der nächsten Thermik, höher = schneller gleiten |
| Thermik ab (m/s) | Thermal from (m/s) | Std. 0,5; nur ohne Kurs-Sensor: ab diesem Mittel = Thermik |
| Thermik 2 unter (m/s) | Thermal 2 below m/s | Std. 0,8; Steigen im Kreis darunter → Thermik 2, sonst Thermik 1 |
| Sollfahrt ansagen | Announce speed | Ja: nach der Phase auch die Soll-Fahrt in km/h |
| Demo-Modus | Demo mode | Ein: simulierter 100-s-Ablauf ohne Sensoren; vor dem Flug **Aus**! |

## Demo-Modus (ab Version 1.1)
- Einstellung „Demo-Modus“ / „Demo mode“ = Ein: Sensoren werden ignoriert, die App fliegt einen simulierten Ablauf, 20 s je Situation, dann von vorne (100 s)
  1. ruhig (Vario −0,3, 34 km/h) → Normal
  2. Saufen (−1,9, 52 km/h) → Speed 1
  3. starkes Saufen (−3,0, 62 km/h) → Speed 2
  4. Kreisen, gutes Steigen (+1,6, 28 km/h, 25 °/s) → Thermik 1
  5. Kreisen, schwaches Steigen (+0,4, 25 km/h, 25 °/s) → Thermik 2
- 3 s weicher Übergang, leichte Unruhe im Vario (±0,15 m/s); die Fahrt wird mit dem eingestellten Gewicht skaliert
- Vollbild zeigt rechts oben „DEMO: <Situation>“
- Ansage per Schalter funktioniert auch im Demo
- Die Einstellung wird gespeichert → vor dem echten Flug wieder auf **Aus** stellen!

## Getestet
- Nur am PC mit Lua 5.3 und nachgebautem Jeti-API (werkzeuge/test.lua, run.lua) – alle 5 Situationen korrekt
- Demo-Modus (v1.1, 28.11.2026): demo_test.lua ohne Flugsensoren, 2 Durchläufe – alle 5 Situationen ergeben die erwartete Phase; Ansage, Telemetrie-Kennzeichnung und Abschalten („keine Daten“) geprüft; test.lua liefert unverändert dieselben Ergebnisse
- **Jeti-Studio-Emulator (dc-sim, FW 6.00), 28.11.2026:** App lädt (Status Ok, 3 %), Formular funktioniert, Demo zeigt alle 5 Phasen in der erwarteten Reihenfolge, Lua-Konsole ohne Fehler, Ansage per Schalter Sa spielt die passende WAV
  - Dabei behoben: Telemetrie-Layout war für 318 px gebaut (Fenster ist nur ca. 152 px breit); Menü-Beschriftungen gekürzt (wurden abgeschnitten); Ansage beim Start bei bereits eingeschaltetem Schalter
  - Erkenntnis: `system.playFile` liefert im Emulator `nil` statt `true/false` → der Fallback (Zahl ansagen, wenn WAV fehlt) greift nie
- **v1.2, Emulator 28.11.2026:** Vollbild auf Englisch und Deutsch je einen ganzen Demo-Durchlauf aufgenommen, alle 5 Phasen korrekt, Lua-Konsole ohne Fehler; Ansage spielt `/Apps/FPhase/de/t1.wav` bzw. en; PC-Tests (demo_test.lua de + en, test.lua) fehlerfrei
- **v1.3, 28.11.2026:** ias_test.lua (auch mit anderen Sensornamen „Airspeed“/„Speed“/„Climb“/„Heading“) und alle bisherigen PC-Tests fehlerfrei; englisches Menü im Emulator angesehen, alle Zeilen passen („Thermal 2 below m/s“ gekürzt); Lua-Konsole ohne Fehler. IAS selbst nur am PC getestet (Emulator hat keine Sensoren)
- **v1.4, 28.11.2026:** alle PC-Tests (ias_test.lua mit neuen Prüfungen: Speicherformat, Neustart, leere Sensorliste beim Laden, grosse ID; demo_test.lua de/en; test.lua) fehlerfrei; .lua und .lc im Emulator geladen und 50 Loops + Betrieb ohne Fehler, Speicher gemessen (siehe oben)
- **v1.5, 28.11.2026:** eagle_test.lua (echte Eagle-Werte), gauge_test.lua und alle bisherigen PC-Tests fehlerfrei; im Emulator einen Demo-Durchlauf angesehen (Balken grün/orange/rot, Richtung stimmt, Layout passt), Lua-Konsole ohne Fehler; .lc neu erzeugt und gemessen
- **v1.5 am echten Sender (DC/DS-24, 29.11.2026):** App lief, aber im dunklen Farbschema war fast nichts zu sehen (Phasenname, Rahmen, Soll/Netto schwarz auf schwarz); nur weisse Schrift im gefüllten Feld und der farbige Balken sichtbar
- **v1.6, 29.11.2026:** Telemetrie zeichnet mit Vorder-/Hintergrundfarbe des Senders (`lcd.getFgColor`/`lcd.getBgColor`, Rückfall schwarz/weiss); alle PC-Tests fehlerfrei; im Emulator helles Schema und nachgestelltes dunkles Schema (weiss auf schwarz) angesehen, alles lesbar; .lc (13,9 kB) im Emulator geladen, meldet Version 1.6

## Behobene Fehler
1. Ohne geöffnetes Menü keine Sensoren → Vorschlag wird jetzt in init() übernommen
2. Thermik-Mittel hing nach Saufen nach → Reset beim Einkreisen
3. Sollfahrt in steigender Luft war zu hoch → Sonderfall min. Sinken
4. Dunkles Farbschema am Sender: Anzeige unsichtbar → v1.6 nutzt die Farben des Senders
5. v1.6 am Sender (29.11.2026) im dunklen Schema lesbar (Foto vom Nutzer); auf Wunsch v1.7: Soll oben / Phase / Ist unten, Balken entfernt. layout_test.lua und alle PC-Tests fehlerfrei, im Emulator hell und nachgestellt dunkel angesehen, .lc lädt und meldet 1.7
7. Demo-Videos mit v1.8 neu aufgenommen (29.11.2026): Ansagen je ca. 1 s nach dem Wechsel der Anzeige (DE 16,2/26,4/52,1/66,6/93,9 s), Konsole bestätigt die WAVs. demo_video.ps1 setzt jetzt Demo = 1 und Sa als Ansage-Schalter (system.createSwitch) in der Testkopie selbst; record_demo.ps1 misst die Phasenleiste bei y = 126 (Leiste ab v1.8 tiefer)
6. v1.8 (29.11.2026): grosse Soll-/Ist-Zahlen links und rechts der Phase (Mockup vom Nutzer gewählt); layout_test.lua und alle PC-Tests fehlerfrei, im Emulator de/en, hell und nachgestellt dunkel angesehen, .lc lädt und meldet 1.8

## Offen / nächste Schritte
- ~~Demo-Modus einbauen~~ und ~~im Emulator testen~~ → erledigt in v1.1
- Im Emulator: Menu › Applications › User Applications › + › FPhase; Telemetriefenster: Timers/Sensors › Displayed Telemetry › + › Lua › Flugphasen
- Auf den Sender: `jeti/Apps/FPhase.lc` und Ordner `jeti/Apps/FPhase/` (de/, en/) nach `Apps/`. Eine alte `Apps/FPhase.lua` und alte WAVs direkt in `Apps/FPhase/` vorher löschen. Danach im Menü die Sensoren prüfen (neues Speicherformat ab v1.4)
- .lc neu erzeugen nach jeder Änderung: `quelle/FPhase.lua` als `Apps/FPHC.lua` in den Emulator, LCDUMP mit `FILES = { "FPHC" }` laufen lassen, `FPHC.lc` als `jeti/Apps/FPhase.lc` übernehmen
- Ob die .lc die mit der .lua gespeicherten Einstellungen übernimmt, ist nicht getestet (bei XC-Flight ebenfalls offen)
- Test am echten Sender, Layout ggf. anpassen
- Am Sender prüfen, ob die Labels genau so heissen wie oben (Vario, Groundspeed, Track, Airspeed) und der Vorschlag passt
- Im Flug prüfen: IAS bei langsamer Fahrt ruhig genug? Ggf. Variofilter im Eagle oder Fahrt-Mittelung in der App anpassen
- Ggf. bessere WAV-Ansagen (eigene Aufnahme, gleiche Dateinamen)
