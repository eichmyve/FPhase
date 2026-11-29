FPHASE_TESTMODE = true
-- Test Demo-Modus: keine Flugsensoren vorhanden, Demo per gespeicherter Einstellung an
LOCALE = LOCALE_ARG
local store, t, played, txt = {sw = "SF", demo = 1}, 0, {}, {}
system = {
  pLoad = function(k, d) if store[k] ~= nil then return store[k] end return d end,
  pSave = function(k, v) store[k] = v end,
  getLocale = function() return LOCALE or "de" end,
  getSensors = function() return {{id = 2, param = 0, label = "Rx"}, {id = 2, param = 1, label = "U Rx", unit = "V"}} end,
  getSensorByID = function() return {valid = false} end,
  registerForm = function(a, b, c, f) FORMF = f end,
  registerTelemetry = function(a, b, c, f) TELEF = f end,
  getTimeCounter = function() return t end,
  getInputsVal = function() return SWV end,
  playFile = function(f) played[#played + 1] = f return true end,
  playNumber = function(n, d, u) played[#played + 1] = string.format("%.0f %s", n, u or "") end,
  playBeep = function() played[#played + 1] = "beep" end,
}
local formRows = {}
form = {addRow = function() end, addLabel = function(p) formRows[#formRows + 1] = p.label end,
  addInputbox = function() end, addIntbox = function() end,
  addSelectbox = function(l, i, b, cb) formRows[#formRows + 1] = "  [" .. tostring(l[i]) .. "]"; LASTCB = cb end}
lcd = {drawText = function(x, y, s, f) txt[#txt + 1] = string.format("(%d,%d) %s", x, y, s) end,
  getTextWidth = function(f, s) return #s * 5 end,
  drawRectangle = function() end, setColor = function() end, drawLine = function() end,
  drawFilledRectangle = function(x, y, w, h) txt[#txt + 1] = string.format("[BOX x=%d]", x) end}
MENU_APPS, FONT_NORMAL, FONT_BOLD, FONT_MINI, FONT_BIG, FONT_MAXI, AUDIO_QUEUE = 1, 0, 1, 3, 2, 4, 1

local app = dofile(APP_PATH)
app.init()
print("Version " .. app.version .. "  Sprache " .. (LOCALE or "de") .. "  Name " .. app.name)
local PH = {"T2", "T1", "Normal", "Speed 1", "Speed 2"}
local T = FPHASE_TEST

-- 2 Durchlaeufe (2 x 100 s), Takt 50 ms; Phase am Ende jeder Situation pruefen
local expect = {ruhig = 3, Saufen = 4, ["starkes Saufen"] = 5, ["gute Thermik"] = 2, ["schwache Thermik"] = 1,
  ["calm air"] = 3, sink = 4, ["strong sink"] = 5, ["good thermal"] = 2, ["weak thermal"] = 1}
local fails = 0
for step = 1, 4000 do
  t = t + 50
  SWV = -1
  app.loop()
  if t % 5000 == 0 then
    local rec, stf, netto, circ, avg, name = T.state()
    local tag = ""
    if t % 20000 == 0 then                       -- Ende einer Situation
      tag = (rec == expect[name]) and "  OK" or "  FEHLER (erwartet " .. PH[expect[name]] .. ")"
      if rec ~= expect[name] then fails = fails + 1 end
    end
    print(string.format("t=%5.1f s  %-16s %-8s Soll %3.0f km/h  Netto %+.2f  Mittel %+.2f  %s%s",
      t / 1000, name, rec and PH[rec] or "-", (stf or 0) * 3.6, netto or 0, avg or 0,
      circ and "Kreisen" or "gerade", tag))
  end
end

-- Ansage per Schalter im Demo
SWV = 1; t = t + 50; app.loop(); SWV = -1
print("Ansage: " .. table.concat(played, " | "))

-- Telemetriefenster
txt = {}; TELEF(318, 76)
print("Telemetrie: " .. table.concat(txt, " / "))

-- Formular: Demo-Zeile vorhanden, ausschalten -> ohne Sensoren 'keine Daten'
FORMF()
print("Formular: " .. table.concat(formRows, " | "))
LASTCB(1)   -- letzte Selectbox = Demo -> "Aus"
print("demo gespeichert = " .. tostring(store.demo))
t = t + 50; app.loop(); txt = {}; TELEF(318, 76)
print("Telemetrie nach Demo aus: " .. table.concat(txt, " / "))
print(fails == 0 and "ALLE SITUATIONEN OK" or (fails .. " FEHLER"))
