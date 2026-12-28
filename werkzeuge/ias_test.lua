FPHASE_TESTMODE = true
local LANG = LOCALE_ARG or "de"   -- drittes Argument von runlua.py: de oder en
-- Test IAS (ab v1.3): Sensorvorschlag, Wind mit/ohne IAS, bewusst "---", IAS ungueltig
local store, t, vals, valid = {}, 0, {}, {}
local SENSORS = SENSORS_ARG or {
  {id = 1, param = 0, label = "Eagle2 PRO"},
  {id = 1, param = 1, label = "Vario", unit = "m/s"},
  {id = 1, param = 2, label = "Altitude", unit = "m"},
  {id = 1, param = 3, label = "GPS speed", unit = "km/h"},
  {id = 1, param = 4, label = "Course", unit = "°"},
  {id = 1, param = 5, label = "IAS", unit = "km/h"},
  {id = 4301021878, param = 0, label = "Rx"}, {id = 2, param = 1, label = "U Rx", unit = "V"}}
system = {
  getLocale = function() return LANG end,
  pLoad = function(k, d) if store[k] ~= nil then return store[k] end return d end,
  pSave = function(k, v) store[k] = v end,
  getSensors = function() return SENSORS end,
  getSensorByID = function(id, p)
    local v = vals[p]; if v == nil or valid[p] == false then return {valid = false} end
    return {valid = true, value = v} end,
  registerForm = function(a, b, c, f) FORMF = f end, registerTelemetry = function(a, b, c, f) TELEF = f end,
  getTimeCounter = function() return t end, getInputsVal = function() return -1 end,
  playFile = function() return true end, playNumber = function() end, playBeep = function() end,
}
local rows, cbs = {}, {}
form = {addRow = function() end, addLabel = function(p) rows[#rows + 1] = p.label end,
  addInputbox = function() end, addIntbox = function() end,
  addSelectbox = function(l, i, b, cb) rows[#rows + 1] = "  -> " .. tostring(l[i]); cbs[#cbs + 1] = cb end}
local txt = {}
lcd = {drawText = function(x, y, s) txt[#txt + 1] = s end, getTextWidth = function(f, s) return #s * 5 end,
  drawRectangle = function() end, setColor = function() end, drawFilledRectangle = function() end, drawLine = function() end}
MENU_APPS, FONT_NORMAL, FONT_BOLD, FONT_MINI, FONT_BIG, FONT_MAXI, AUDIO_QUEUE = 1, 0, 1, 3, 2, 4, 1

local app = dofile(APP_PATH)
app.init()
local T = FPHASE_TEST
local PH = {"Thermik 2", "Thermik 1", "Normal", "Speed 1", "Speed 2"}
local fails = 0
local function check(name, ok) print((ok and "  OK     " or "  FEHLER ") .. name); if not ok then fails = fails + 1 end end

print("Version " .. app.version .. "  Sprache " .. LANG)
check("App in der gewaehlten Sprache", app.name == ({de = "Flugphasen", en = "Flight Modes"})[LANG])
FORMF()
print("Formular (Sensoren):"); for i = 1, 8 do print("  " .. rows[i]) end
check("Vorschlag Vario = param 1", T.sel("vario").param == 1)
check("Vorschlag IAS = param 5", T.sel("ias") and T.sel("ias").param == 5)
check("Vorschlag GPS = param 3", T.sel("speed").param == 3)
check("Vorschlag Kurs = param 4", T.sel("course").param == 4)

-- Gleitflug ruhige Luft: Fahrt 34 km/h, Eigensinken der Polare dort ca. 0,29 m/s
local function glide(ias, gps, sec)
  for i = 1, sec * 10 do t = t + 100; vals[1] = -0.29; vals[5] = ias; vals[3] = gps; vals[4] = 90; app.loop() end
  local rec, stf, netto, circ, avg, dn, src = T.state()
  return rec, stf, netto, src
end
print("Gleitflug in ruhiger Luft, IAS 34 km/h:")
for _, c in ipairs({{"kein Wind", 34}, {"20 km/h Gegenwind", 14}, {"20 km/h Rueckenwind", 54}}) do
  local rec, stf, netto, src = glide(34, c[2], 30)
  print(string.format("  %-20s GPS %2d km/h  -> Quelle %s  Netto %+.2f  Soll %d km/h  %s",
    c[1], c[2], src, netto, math.floor(stf * 3.6 + 0.5), PH[rec]))
  check("mit IAS: " .. c[1] .. " -> Normal", rec == 3 and src == "IAS")
end

-- IAS bewusst abwaehlen ("---") -> Rechnung mit GPS, Wahl bleibt nach Neustart
cbs[2](1)
print("IAS auf '---' gestellt, gespeichert: ias = " .. tostring(store.ias))
app.init()
check("nach Neustart kein neuer IAS-Vorschlag", T.sel("ias") and T.sel("ias").id == nil)
print("Gleitflug in ruhiger Luft, nur GPS (zum Vergleich):")
for _, c in ipairs({{"kein Wind", 34}, {"20 km/h Gegenwind", 14}, {"20 km/h Rueckenwind", 54}}) do
  local rec, stf, netto, src = glide(34, c[2], 30)
  print(string.format("  %-20s GPS %2d km/h  -> Quelle %s  Netto %+.2f  Soll %d km/h  %s",
    c[1], c[2], src, netto, math.floor(stf * 3.6 + 0.5), PH[rec]))
end

-- IAS wieder waehlen, dann IAS-Wert ungueltig -> Rueckfall auf GPS
rows, cbs = {}, {}; FORMF()   -- Menue wie am Sender neu oeffnen
cbs[2](6)   -- Liste: 1 ---, 2 Vario, 3 Altitude, 4 GPS speed, 5 Course, 6 IAS, 7 U Rx
local s = T.sel("ias"); check("IAS wieder gewaehlt", s and s.param == 5)
valid[5] = false
local rec, stf, netto, src = glide(34, 34, 10)
check("IAS ungueltig -> Quelle GPS", src == "GPS")
valid[5] = nil
txt = {}; TELEF(318, 159)
check("Telemetrie zeigt Quelle", txt[1] == "IAS" or txt[1] == "GPS")
print("Telemetrie: " .. table.concat(txt, " / "))
-- Speicherformat und Neustart: Sensoren werden als Text "id,param,unit" gespeichert
print("gespeichert: vario=" .. tostring(store.vario) .. "  speed=" .. tostring(store.speed) .. "  ias=" .. tostring(store.ias))
check("Format id,param,unit", store.speed == "1,3,km/h")
check("Kurs ohne Sonderzeichen-Einheit", store.course == "1,4,")
app.init()
check("nach Neustart gleiche Sensoren", T.sel("speed").param == 3 and T.sel("ias").param == 5 and T.sel("speed").unit == "km/h")
-- Empfaenger beim Laden noch aus (leere Sensorliste): Einheit kommt aus dem Speicher
local saveS = SENSORS; SENSORS = {}
app.init()
check("ohne Sensorliste: Einheit km/h bekannt", T.sel("speed").unit == "km/h" and T.sel("speed").id == 1)
SENSORS = saveS
-- grosse ID (ueber 32 bit) bleibt erhalten
SENSORS[#SENSORS + 1] = {id = 4301021878, param = 1, label = "Fahrt", unit = "km/h"}
store.ias = tostring(4301021878) .. ",1,km/h"
print("IAS mit grosser ID gespeichert: " .. store.ias)
app.init()
check("grosse ID nach Neustart gefunden", T.sel("ias").id == 4301021878 and T.sel("ias").param == 1)
vals[1] = 0; local rec, stf, netto, src = glide(34, 34, 5)
check("Wert ueber grosse ID gelesen", src == "IAS")
T.closeForm()
print(fails == 0 and "ALLE IAS-TESTS OK" or (fails .. " FEHLER"))
