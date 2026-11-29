-- ============================================================
-- FPhase.lua  -  Flugphasen-Empfehlung fuer Prestige 2PK PRO
-- Jeti DC/DS-16/24 (Firmware 4.x / 5.x, Lua 5.3)
-- Sensor: RC Electronics Eagle 2 PRO (JetiEx)
--
-- Prinzip:
--  * Kreisen erkannt (GPS-Kurs) oder deutliches Steigen -> Thermik 1/2
--  * Geradeausflug -> Sollfahrt nach MacCready aus Polare,
--    Luftmasse geschaetzt aus TEK-Vario + Polaren-Sinken bei der Fahrt
--    (IAS aus der TEK-Sonde, wenn gewaehlt, sonst GPS-Geschwindigkeit),
--    Sollfahrt -> Flugphase (Thermik 2 / Thermik 1 / Normal / Speed 1 / Speed 2)
--  * Ansage per Schalter (Flanke), optional mit Sollfahrt in km/h
--  * Sprache: Deutsch, wenn der Sender auf Deutsch steht, sonst Englisch
--  * Telemetrie als Vollbild (registerTelemetry Groesse 4)
-- ============================================================

local ver = "1.8"

-- ---------- Sprache ----------
local T = {
  de = {
    app = "Flugphasen",
    ph = {"Thermik 2", "Thermik 1", "Normal", "Speed 1", "Speed 2"},
    short = {"T2", "T1", "N", "S1", "S2"},
    vario = "TEK-Vario (Pflicht)", ias = "Fahrt IAS (empfohlen)", speed = "GPS-Geschw. (ohne IAS)",
    course = "GPS-Kurs (Kreiserk.)",
    sw = "Ansage-Schalter", mass = "Fluggewicht (g)", mc = "MacCready (m/s)",
    therm = "Thermik ab (m/s)", weak = "Thermik 2 unter (m/s)", sayV = "Sollfahrt ansagen",
    demo = "Demo-Modus", no = "Nein", yes = "Ja", off = "Aus", on = "Ein",
    hint = "Eagle: TEK-Sonde an Pte-Port!",
    nodata = "keine Daten", nodata2 = "Sensoren im App-Menue waehlen",
    stf = "Soll", ist = "Ist", net = "Netto %+.1f m/s", circ = "Kreisen", avg = "Mittel %+.1f m/s",
    demoNames = {"ruhig", "Saufen", "starkes Saufen", "gute Thermik", "schwache Thermik"},
  },
  en = {
    app = "Flight Modes",
    ph = {"Thermal 2", "Thermal 1", "Normal", "Speed 1", "Speed 2"},
    short = {"T2", "T1", "N", "S1", "S2"},
    vario = "TEK vario (required)", ias = "Airspeed IAS (recommended)", speed = "GPS speed (if no IAS)",
    course = "GPS course (circling)",
    sw = "Announce switch", mass = "Flying weight (g)", mc = "MacCready (m/s)",
    therm = "Thermal from (m/s)", weak = "Thermal 2 below m/s", sayV = "Announce speed",
    demo = "Demo mode", no = "No", yes = "Yes", off = "Off", on = "On",
    hint = "Eagle: TEK probe on Pte port!",
    nodata = "no data", nodata2 = "select sensors in app menu",
    stf = "Target", ist = "Actual", net = "Net %+.1f m/s", circ = "Circling", avg = "Avg %+.1f m/s",
    demoNames = {"calm air", "sink", "strong sink", "good thermal", "weak thermal"},
  },
}
local lang = (system.getLocale and system.getLocale() == "de") and "de" or "en"
local L = T[lang]
T = nil                  -- nur die gewaehlte Sprache bleibt im Speicher
local appName = L.app

-- ---------- Polare Prestige 2PK PRO, 2600 g (Herstellerdiagramm) ----------
local M0 = 2600
local PV = {6.3, 7.0, 8.0, 9.5, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 23.4} -- m/s
local PS = {0.37,0.27,0.27,0.29,0.41, 0.56, 0.76, 1.06, 1.45, 1.95, 2.36} -- m/s Sinken
-- Phasengrenzen (km/h bei 2600 g): T2|T1|Normal|Speed1|Speed2
local PB = {25, 30.5, 41.5, 58}

local PH = L.ph
local PF = {"t2.wav", "t1.wav", "normal.wav", "speed1.wav", "speed2.wav"}
local AUDIO_DIR = "/Apps/FPhase/" .. lang .. "/"

-- ---------- Einstellungen ----------
local sens = {}          -- Sensorliste {label, id, param, unit}
local sel = {}           -- gewaehlte Sensoren: vario, ias, speed, course  {id, param, unit}
local sw                 -- Ansageschalter
local mass, mc, therm, weak, sayV
local tau = 8            -- Mittelungszeit Vario (s)

-- ---------- Laufzeitzustand ----------
local avgVar, avgV, turnRate = nil, nil, 0
local lastCourse, lastT = nil, nil
local circling = false
local rec, stf, netto = nil, nil, nil
local src = nil          -- Fahrtquelle der letzten Rechnung: "IAS" oder "GPS"
local lastSw = nil      -- letzte Schalterstellung (nil = noch unbekannt)
local k = 1              -- Skalierung sqrt(m/m0)

-- ---------- Demo-Modus (simulierter Flug ohne Sensoren) ----------
-- {Name, Vario m/s, GPS-Fahrt km/h (bei 2600 g), Drehrate Grad/s}
local DEMO = {
  {L.demoNames[1], -0.3, 34,  0},   -- ruhig -> Normal
  {L.demoNames[2], -1.9, 52,  0},   -- Saufen -> Speed 1
  {L.demoNames[3], -3.0, 62,  0},   -- starkes Saufen -> Speed 2
  {L.demoNames[4],  1.6, 28, 25},   -- Kreisen, gutes Steigen -> Thermik 1
  {L.demoNames[5],  0.4, 25, 25},   -- Kreisen, schwach -> Thermik 2
}
local DEMO_SEG = 20      -- s je Situation, dann Wiederholung
local demo = 0
local demoT0, demoCrs, demoName = nil, 0, nil

-- ============================================================
-- Hilfsfunktionen
-- ============================================================
local function sinkAt(v)          -- v in m/s (bei aktuellem Gewicht)
  local vv, s = v / k, nil
  if vv <= PV[1] then return PS[1] * k end
  if vv >= PV[#PV] then return PS[#PS] * k end
  for i = 1, #PV - 1 do
    if vv <= PV[i + 1] then
      local f = (vv - PV[i]) / (PV[i + 1] - PV[i])
      s = PS[i] + f * (PS[i + 1] - PS[i])
      break
    end
  end
  return s * k
end

-- MacCready-Sollfahrt: maximiere v / (MC + s(v) - w)
local function speedToFly(w)
  local sMin = 0.27 * k
  if mc + sMin - w <= 0.01 then return 7.5 * k end  -- Luft steigt staerker als MC + min. Sinken: langsam
  local best, bestV = -1, PV[1] * k
  local v = PV[1] * k
  while v <= PV[#PV] * k do
    local d = mc + sinkAt(v) - w
    if d > 0.01 then
      local q = v / d
      if q > best then best, bestV = q, v end
    end
    v = v + 0.25
  end
  return bestV
end

local function phaseFromSpeed(v)
  local kmh = v * 3.6 / k                -- auf 2600-g-Grenzen zurueckskalieren
  for i = 1, #PB do
    if kmh < PB[i] then return i end
  end
  return 5
end

local function toMs(val, unit)
  if unit == "km/h" then return val / 3.6
  elseif unit == "kt" or unit == "kn" then return val * 0.5144
  elseif unit == "mph" then return val * 0.44704
  end
  return val
end

-- Sensor-IDs sind groesser als 32 bit -> gespeichert als Text "id,param,unit", "-" = bewusst keiner
local UNITS = {["km/h"] = true, ["m/s"] = true, ["kt"] = true, ["kn"] = true, ["mph"] = true}
local function packSel(e)
  if not e.id then return "-" end
  local u = UNITS[e.unit] and e.unit or ""        -- nur Fahrt-Einheiten (keine Sonderzeichen speichern)
  return tostring(e.id) .. "," .. e.param .. "," .. u
end

local function unpackSel(txt)
  if txt == "-" then return {} end
  local a = string.find(txt, ",", 1, true)
  local b = a and string.find(txt, ",", a + 1, true)
  if not b then return nil end
  return {sid = string.sub(txt, 1, a - 1), id = tonumber(string.sub(txt, 1, a - 1)),
          param = tonumber(string.sub(txt, a + 1, b - 1)), unit = string.sub(txt, b + 1)}
end

local function sameSensor(e, s)
  return e.id and s.sid and tostring(e.id) == s.sid and e.param == s.param
end

local function read(s)
  if not s or not s.id then return nil end
  local r = system.getSensorByID(s.id, s.param)
  if r and r.valid then return r.value end
  return nil
end

-- Demo: liefert Vario (m/s), Fahrt (m/s), Kurs (Grad); 3 s Uebergang
local function demoValues(now, dt)
  if not demoT0 then demoT0 = now end
  local tt = ((now - demoT0) / 1000) % (#DEMO * DEMO_SEG)
  local i = math.floor(tt / DEMO_SEG) + 1
  local s, p = DEMO[i], DEMO[(i - 2) % #DEMO + 1]
  local a = math.min(1, (tt - (i - 1) * DEMO_SEG) / 3)
  local va = p[2] + a * (s[2] - p[2]) + 0.15 * math.sin(tt * 1.3)  -- etwas Unruhe
  local v = (p[3] + a * (s[3] - p[3])) / 3.6 * k
  local rate = p[4] + a * (s[4] - p[4])
  demoCrs = (demoCrs + rate * dt) % 360
  demoName = s[1]
  return va, v, demoCrs
end

local function resetState()
  avgVar, avgV, turnRate = nil, nil, 0
  lastCourse, circling = nil, false
  rec, stf, netto, src = nil, nil, nil, nil
  demoT0, demoCrs, demoName = nil, 0, nil
end

-- ============================================================
-- Sensoren einlesen + Vorschlag (Eagle 2 PRO bevorzugt)
-- ============================================================
local function buildSensorList()
  sens = {{label = "---", id = nil}}
  local hdr = ""
  for _, s in ipairs(system.getSensors()) do
    if s.param == 0 then
      hdr = s.label or ""
    else
      sens[#sens + 1] = {label = hdr .. ": " .. (s.label or "?") .. " [" .. (s.unit or "") .. "]",
        raw = string.lower(s.label or ""), dev = string.lower(hdr),
        id = s.id, param = s.param, unit = s.unit or ""}
    end
  end
end

local function hasAny(txt, list)
  for _, kk in ipairs(list or {}) do
    if string.find(txt, kk, 1, true) then return true end
  end
  return false
end

local function suggest(keys, unitOk, excl)
  local best, score = 1, 0
  for i, s in ipairs(sens) do
    if s.id and not hasAny(s.raw, excl) then
      for _, kk in ipairs(keys) do
        if string.find(s.raw, kk, 1, true) then
          local sc = 2
          if string.find(s.dev, "eagle", 1, true) then sc = sc + 2 end
          if unitOk and unitOk[s.unit] then sc = sc + 1 end
          if sc > score then best, score = i, sc end
        end
      end
    end
  end
  return best
end

-- {Stichworte, passende Einheiten, Ausschluss-Stichworte}
-- Eagle 2 PRO liefert: Vario (TEK, m/s), Abs. Hoehe, Groundspeed (m/s), Track (Grad), Airspeed (m/s)
local KEYS = {
  vario  = {{"vario", "climb", "steig"}, {["m/s"] = true}},
  ias    = {{"ias", "airspeed", "air speed", "luftgeschw", "fahrt"}, {["km/h"] = true, ["m/s"] = true}, {"gps", "ground"}},
  speed  = {{"speed", "geschw", "gps v", "ground"}, {["km/h"] = true, ["m/s"] = true}, {"ias", "air", "luft", "fahrt"}},
  course = {{"course", "kurs", "heading", "cog", "track", "trk"}, {["°"] = true}},
}
local SENS = {"vario", "ias", "speed", "course"}

local function idxOf(name)
  local s = sel[name]
  if s and not s.id then return 1 end              -- bewusst "---" gewaehlt
  if s and s.id then
    for i, e in ipairs(sens) do
      if sameSensor(e, s) then return i end
    end
  end
  return suggest(KEYS[name][1], KEYS[name][2], KEYS[name][3])   -- Vorschlag
end

local function setSel(name, i)
  local e = sens[i]
  local txt = packSel(e)
  sel[name] = unpackSel(txt)
  if e.id then sel[name].id = e.id end            -- Zahl genau so, wie der Sender sie liefert
  system.pSave(name, txt)
end

-- ============================================================
-- Formular
-- ============================================================
local function closeForm()
  sens = nil                                      -- Sensorliste nur bei offenem Menue halten
  collectgarbage()
end

local function initForm()
  buildSensorList()
  local labels = {}
  for i, s in ipairs(sens) do labels[i] = s.label end

  local rows = {
    {"vario",  L.vario},
    {"ias",    L.ias},
    {"speed",  L.speed},
    {"course", L.course},
  }
  for _, r in ipairs(rows) do
    local name = r[1]
    local i = idxOf(name)
    if not sel[name] then setSel(name, i) end -- Vorschlag uebernehmen
    form.addRow(1); form.addLabel({label = r[2], font = FONT_BOLD})
    form.addRow(1)
    form.addSelectbox(labels, i, true, function(v) setSel(name, v) end, {width = 310})
  end

  form.addRow(2); form.addLabel({label = L.sw})
  form.addInputbox(sw, false, function(v) sw = v; system.pSave("sw", v) end)

  form.addRow(2); form.addLabel({label = L.mass})
  form.addIntbox(mass, 1000, 3000, 2600, 0, 10, function(v)
    mass = v; k = math.sqrt(mass / M0); system.pSave("mass", v) end)

  form.addRow(2); form.addLabel({label = L.mc})
  form.addIntbox(math.floor(mc * 10 + 0.5), 0, 30, 0, 1, 1, function(v) mc = v / 10; system.pSave("mc", v) end)
  -- Hinweis: mc intern in m/s, gespeichert als Zehntel

  form.addRow(2); form.addLabel({label = L.therm})
  form.addIntbox(therm, 0, 30, 5, 1, 1, function(v) therm = v; system.pSave("therm", v) end)

  form.addRow(2); form.addLabel({label = L.weak})
  form.addIntbox(weak, 0, 30, 8, 1, 1, function(v) weak = v; system.pSave("weak", v) end)

  form.addRow(2); form.addLabel({label = L.sayV})
  form.addSelectbox({L.no, L.yes}, sayV + 1, false, function(v) sayV = v - 1; system.pSave("sayV", sayV) end)

  form.addRow(2); form.addLabel({label = L.demo})
  form.addSelectbox({L.off, L.on}, demo + 1, false, function(v)
    demo = v - 1; system.pSave("demo", demo); resetState() end)

  form.addRow(1)
  form.addLabel({label = L.hint, font = FONT_MINI})
end

-- ============================================================
-- Telemetrie (Vollbild, ca. 318 x 159 px)
-- ============================================================
local function setCol(r, g, b) if lcd.setColor then lcd.setColor(r, g, b) end end
-- Vorder-/Hintergrundfarbe des Senders (helles oder dunkles Farbschema)
local function fgCol() if lcd.getFgColor then setCol(lcd.getFgColor()) else setCol(0, 0, 0) end end
local function bgCol() if lcd.getBgColor then setCol(lcd.getBgColor()) else setCol(255, 255, 255) end end

local function center(w, y, txt, font)
  lcd.drawText(math.floor((w - lcd.getTextWidth(font, txt)) / 2), y, txt, font)
end

local function printTele(w, h)
  fgCol()
  if demo == 1 then
    local t = "DEMO: " .. (demoName or "")
    lcd.drawText(w - 4 - lcd.getTextWidth(FONT_MINI, t), 2, t, FONT_MINI)
  elseif src then
    lcd.drawText(4, 2, src, FONT_MINI)          -- Fahrtquelle: IAS oder GPS
  end
  if not rec then
    center(w, 40, L.nodata, FONT_BIG)
    center(w, 75, L.nodata2, FONT_NORMAL)
    return
  end

  -- links Soll-, rechts Ist-Fahrt als grosse Zahl, dazwischen die empfohlene Phase
  local sT = tostring(math.floor(stf * 3.6 + 0.5))
  local iT = avgV and tostring(math.floor(avgV * 3.6 + 0.5)) or "--"
  local nw = math.max(lcd.getTextWidth(FONT_MAXI, sT), lcd.getTextWidth(FONT_MAXI, iT))
  lcd.drawText(6, 16, L.stf, FONT_MINI)
  lcd.drawText(6, 26, sT, FONT_MAXI)
  lcd.drawText(6, 68, "km/h", FONT_MINI)
  lcd.drawText(w - 6 - lcd.getTextWidth(FONT_MINI, L.ist), 16, L.ist, FONT_MINI)
  lcd.drawText(w - 6 - lcd.getTextWidth(FONT_MAXI, iT), 26, iT, FONT_MAXI)
  lcd.drawText(w - 6 - lcd.getTextWidth(FONT_MINI, "km/h"), 68, "km/h", FONT_MINI)
  local pf = FONT_MAXI
  if lcd.getTextWidth(pf, PH[rec]) > w - 2 * nw - 28 then pf = FONT_BIG end
  center(w, pf == FONT_MAXI and 30 or 40, PH[rec], pf)

  -- Phasenleiste T2 | T1 | N | S1 | S2, empfohlene Phase gefuellt
  local n, gap, y, bh = 5, 6, 94, 28
  local bw = math.floor((w - 8 - (n - 1) * gap) / n)
  for i = 1, n do
    local x = 4 + (i - 1) * (bw + gap)
    local tx = x + math.floor((bw - lcd.getTextWidth(FONT_BOLD, L.short[i])) / 2)
    if i == rec then
      lcd.drawFilledRectangle(x, y, bw, bh)
      bgCol()
      lcd.drawText(tx, y + 5, L.short[i], FONT_BOLD)
      fgCol()
      if not lcd.setColor then lcd.drawRectangle(x - 2, y - 2, bw + 4, bh + 4) end
    else
      lcd.drawRectangle(x, y, bw, bh)
      lcd.drawText(tx, y + 5, L.short[i], FONT_BOLD)
    end
  end

  -- unten: Netto bzw. beim Kreisen das Steigmittel
  if circling then
    lcd.drawText(6, h - 26, L.circ, FONT_BOLD)
    local b = string.format(L.avg, avgVar or 0)
    lcd.drawText(w - 6 - lcd.getTextWidth(FONT_BOLD, b), h - 26, b, FONT_BOLD)
  else
    center(w, h - 26, string.format(L.net, netto or 0), FONT_BOLD)
  end
end

-- ============================================================
-- Ansage
-- ============================================================
local function announce()
  if not rec then
    system.playBeep(2, 800, 200)
    return
  end
  local ok = system.playFile(AUDIO_DIR .. PF[rec], AUDIO_QUEUE)
  if ok == false then system.playNumber(rec, 0) end  -- Fallback: Zahl 1..5
  if sayV == 1 and stf and not circling then
    system.playNumber(stf * 3.6, 0, "km/h")
  end
end

-- ============================================================
-- Berechnung
-- ============================================================
local function update()
  local now = system.getTimeCounter()
  local dt = lastT and (now - lastT) / 1000 or 0
  lastT = now
  if dt <= 0 or dt > 2 then dt = 0.1 end
  local a = math.min(1, dt / tau)

  local var, spd, crs
  if demo == 1 then
    var, spd, crs = demoValues(now, dt)
    src = "DEMO"
  else
    var = read(sel.vario)
    local ias = read(sel.ias)
    if ias then
      spd, src = toMs(ias, sel.ias.unit), "IAS"
    else
      spd = read(sel.speed)
      if spd then spd, src = toMs(spd, sel.speed.unit), "GPS" end
    end
    if not var or not spd then rec = nil; src = nil; return end
    crs = read(sel.course)
  end

  avgVar = avgVar and (avgVar + a * (var - avgVar)) or var
  avgV = avgV and (avgV + math.min(1, dt / 4) * (spd - avgV)) or spd

  -- Kreiserkennung ueber Kursaenderung
  if crs then
    if lastCourse then
      local d = crs - lastCourse
      if d > 180 then d = d - 360 elseif d < -180 then d = d + 360 end
      local r = math.abs(d) / dt
      if r < 120 then turnRate = turnRate + math.min(1, dt / 3) * (r - turnRate) end
    end
    lastCourse = crs
    if turnRate > 10 then
      if not circling then avgVar = var end   -- Thermik-Mittel beim Einkreisen neu starten
      circling = true
    elseif turnRate < 5 then circling = false end
  else
    circling = avgVar > therm / 10
  end

  local vAir = math.max(PV[1] * k, math.min(PV[#PV] * k, avgV))
  netto = avgVar + sinkAt(vAir)      -- Luftmassenbewegung (mit GPS-Fahrt verfaelscht der Wind das Netto)

  if circling and avgVar > -0.2 then
    stf = 7.5 * k
    rec = (avgVar < weak / 10) and 1 or 2
  else
    stf = speedToFly(netto)
    rec = phaseFromSpeed(stf)
  end
end

-- ============================================================
-- Init / Loop
-- ============================================================
local function init()
  for _, n in ipairs(SENS) do
    local txt = system.pLoad(n)
    if txt then sel[n] = unpackSel(txt) end
  end
  -- gespeicherte Sensoren in der aktuellen Liste suchen (genaue ID-Zahl uebernehmen);
  -- ohne gespeicherte Wahl den Vorschlag direkt uebernehmen
  buildSensorList()
  for _, n in ipairs(SENS) do
    if not sel[n] then
      local i = suggest(KEYS[n][1], KEYS[n][2], KEYS[n][3])
      if sens[i].id then setSel(n, i) end
    elseif sel[n].sid then
      for _, e in ipairs(sens) do
        if sameSensor(e, sel[n]) then sel[n].id = e.id end
      end
    end
  end
  sens = nil
  sw    = system.pLoad("sw")
  mass  = system.pLoad("mass", 2600)
  mc    = system.pLoad("mc", 0) / 10
  therm = system.pLoad("therm", 5)
  weak  = system.pLoad("weak", 8)
  sayV  = system.pLoad("sayV", 0)
  demo  = system.pLoad("demo", 0)
  k = math.sqrt(mass / M0)
  system.registerForm(1, MENU_APPS, appName, initForm, nil, nil, closeForm)
  system.registerTelemetry(1, appName, 4, printTele)   -- 4 = Vollbild
  collectgarbage()
end

local function destroy()
  system.unregisterTelemetry(1)
end

local function loop()
  update()
  local s = sw and system.getInputsVal(sw) or 0
  -- nur bei Flanke; erster Durchlauf merkt sich die Stellung (keine Ansage beim Start)
  if s and s > 0 and lastSw and lastSw <= 0 then announce() end
  lastSw = s or 0
end

-- Nur fuer die Tests am PC (dort ist FPHASE_TESTMODE gesetzt); auf dem Sender
-- bleibt die gemeinsame Lua-Umgebung (_G aller Apps) unberuehrt
if FPHASE_TESTMODE then FPHASE_TEST = {sinkAt = sinkAt, speedToFly = speedToFly, phaseFromSpeed = phaseFromSpeed,
  setMc = function(v) mc = v end, setMass = function(m) mass = m; k = math.sqrt(m / M0) end,
  setDemo = function(d) demo = d; resetState() end,
  state = function() return rec, stf, netto, circling, avgVar, demoName, src, avgV end,
  sel = function(n) return sel[n] end, closeForm = closeForm} end

return {init = init, loop = loop, destroy = destroy, author = "YVES", version = ver, name = appName}
