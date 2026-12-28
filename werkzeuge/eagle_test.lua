FPHASE_TESTMODE = true
local LANG = LOCALE_ARG or "de"   -- drittes Argument von runlua.py: de oder en
-- Test mit den Sensorwerten, die der Eagle 2 PRO laut Nutzer liefert (28.11.2026):
-- Vario (TEK, m/s), Abs. Hoehe (m), Groundspeed (m/s), Track (Grad), Airspeed aus der TEK-Duese (m/s)
local store, t, vals = {}, 0, {}
system = {
  getLocale = function() return LANG end,
  pLoad = function(k, d) if store[k] ~= nil then return store[k] end return d end,
  pSave = function(k, v) store[k] = v end,
  getSensors = function() return {
    {id = 2, param = 0, label = "Rx R7"}, {id = 2, param = 1, label = "U Rx", unit = "V"},
    {id = 3500000001, param = 0, label = "Eagle 2 PRO"},
    {id = 3500000001, param = 1, label = "Vario", unit = "m/s"},
    {id = 3500000001, param = 2, label = "Abs. Höhe", unit = "m"},
    {id = 3500000001, param = 3, label = "Groundspeed", unit = "m/s"},
    {id = 3500000001, param = 4, label = "Track", unit = "°"},
    {id = 3500000001, param = 5, label = "Airspeed", unit = "m/s"}} end,
  getSensorByID = function(id, p) local v = vals[p]; return v and {valid = true, value = v} or {valid = false} end,
  registerForm = function(a, b, c, f) FORMF = f end, registerTelemetry = function(a, b, c, f) TELEF = f end,
  getTimeCounter = function() return t end, getInputsVal = function() return -1 end,
  playFile = function() return true end, playNumber = function() end, playBeep = function() end,
}
local rows = {}
form = {addRow = function() end, addLabel = function(p) rows[#rows + 1] = p.label end,
  addInputbox = function() end, addIntbox = function() end,
  addSelectbox = function(l, i) rows[#rows + 1] = "  -> " .. tostring(l[i]) end}
lcd = {drawText = function() end, getTextWidth = function(f, s) return #s * 5 end, drawRectangle = function() end,
  setColor = function() end, drawFilledRectangle = function() end, drawLine = function() end}
MENU_APPS, FONT_NORMAL, FONT_BOLD, FONT_MINI, FONT_BIG, FONT_MAXI, AUDIO_QUEUE = 1, 0, 1, 3, 2, 4, 1
local app = dofile(APP_PATH); app.init()
local T = FPHASE_TEST
local PH = {"Thermik 2", "Thermik 1", "Normal", "Speed 1", "Speed 2"}
local fails = 0
local function check(n, ok) print((ok and "  OK     " or "  FEHLER ") .. n); if not ok then fails = fails + 1 end end

print("Version " .. app.version .. "  Sprache " .. LANG)
check("App in der gewaehlten Sprache", app.name == ({de = "Flugphasen", en = "Flight Modes"})[LANG])
FORMF(); print("Vorschlag im Menue:"); for i = 1, 8 do print("  " .. rows[i]) end
check("TEK-Vario = Vario", T.sel("vario").param == 1)
check("Fahrt IAS = Airspeed", T.sel("ias").param == 5)
check("GPS-Geschw. = Groundspeed", T.sel("speed").param == 3)
check("GPS-Kurs = Track", T.sel("course") and T.sel("course").param == 4)
print("gespeichert: " .. store.vario .. " | " .. store.ias .. " | " .. store.speed .. " | " .. store.course)

-- Flug: alle Fahrten in m/s, Kurs dreht beim Kreisen 25 Grad/s
local crs = 90
local function fly(sec, vario, ias_kmh, gs_kmh, rate)
  for i = 1, sec * 10 do
    t = t + 100; crs = (crs + rate / 10) % 360
    vals[1] = vario; vals[5] = ias_kmh / 3.6; vals[3] = gs_kmh / 3.6; vals[4] = crs; app.loop()
  end
  local rec, stf, netto, circ, avg, dn, src = T.state()
  return rec, stf, netto, circ, src
end
local function show(name, rec, stf, netto, circ, src)
  print(string.format("  %-38s Quelle %s  %s  Soll %2.0f km/h  Netto %+.2f  -> %s", name, src,
    circ and "Kreisen" or "gerade ", stf * 3.6, netto, PH[rec]))
end
local rec, stf, netto, circ, src = fly(30, -0.29, 34, 54, 0)
show("ruhig, 34 km/h IAS, 20 km/h Rueckenwind", rec, stf, netto, circ, src)
check("ruhig -> Normal, Quelle IAS, m/s richtig umgerechnet", rec == 3 and src == "IAS" and math.abs(stf * 3.6 - 34) < 2)
rec, stf, netto, circ, src = fly(30, -1.9, 52, 52, 0)
show("Saufen, 52 km/h", rec, stf, netto, circ, src)
check("Saufen -> Speed 1", rec == 4)
rec, stf, netto, circ, src = fly(30, 1.6, 28, 28, 25)
show("Kreisen ueber Track, +1,6 m/s", rec, stf, netto, circ, src)
check("Kreisen ueber Track erkannt -> Thermik 1", circ and rec == 2)
rec, stf, netto, circ, src = fly(30, 0.4, 25, 25, 25)
show("Kreisen, schwach +0,4 m/s", rec, stf, netto, circ, src)
check("schwache Thermik -> Thermik 2", circ and rec == 1)
print(fails == 0 and "ALLE EAGLE-TESTS OK" or (fails .. " FEHLER"))
