FPHASE_TESTMODE = true
local LANG = LOCALE_ARG or "de"   -- drittes Argument von runlua.py: de oder en
-- Test Layout (ab v1.8): Soll links, Ist rechts als grosse Zahl, Phase dazwischen, kein Abweichungsbalken
local store, t, vals = {}, 0, {}
system = {
  getLocale = function() return LANG end,
  pLoad = function(k, d) if store[k] ~= nil then return store[k] end return d end,
  pSave = function(k, v) store[k] = v end,
  getSensors = function() return {
    {id = 1, param = 0, label = "Eagle2 PRO"}, {id = 1, param = 1, label = "Vario", unit = "m/s"},
    {id = 1, param = 3, label = "Groundspeed", unit = "m/s"}, {id = 1, param = 4, label = "Track", unit = "°"},
    {id = 1, param = 5, label = "Airspeed", unit = "m/s"}} end,
  getSensorByID = function(id, p) local v = vals[p]; return v and {valid = true, value = v} or {valid = false} end,
  registerForm = function() end, registerTelemetry = function(a, b, c, f) TELEF = f end,
  getTimeCounter = function() return t end, getInputsVal = function() return -1 end,
  playFile = function() return true end, playNumber = function() end, playBeep = function() end,
}
form = {}
local texts, fills, col = {}, {}, "0,0,0"
lcd = {drawText = function(x, y, s, f) texts[#texts + 1] = {x = x, y = y, s = s, f = f} end,
  getTextWidth = function(f, s) return #s * 5 end, drawRectangle = function() end, drawLine = function() end,
  setColor = function(r, g, b) col = r .. "," .. g .. "," .. b end,
  getFgColor = function() return 255, 255, 255 end, getBgColor = function() return 0, 0, 0 end,
  drawFilledRectangle = function(x, y, w, h) fills[#fills + 1] = {y = y, c = col} end}
MENU_APPS, FONT_NORMAL, FONT_BOLD, FONT_MINI, FONT_BIG, FONT_MAXI, AUDIO_QUEUE = 1, 0, 1, 3, 2, 4, 1
local app = dofile(APP_PATH); app.init()
local fails = 0
local function check(n, ok) print((ok and "  OK     " or "  FEHLER ") .. n); if not ok then fails = fails + 1 end end
local function find(p) for _, e in ipairs(texts) do if e.s:find(p) then return e end end end
local crs = 90
local function fly(ias_kmh, vario, rate)
  for i = 1, 300 do t = t + 100; vals[1] = vario; vals[5] = ias_kmh / 3.6; vals[3] = ias_kmh / 3.6; crs = (crs + (rate or 0) / 10) % 360; vals[4] = crs; app.loop() end
  texts, fills = {}, {}; TELEF(318, 159)
end
print("Version " .. app.version .. "  Sprache " .. LANG)
check("App in der gewaehlten Sprache", app.name == ({de = "Flugphasen", en = "Flight Modes"})[LANG])
-- erwartete Beschriftungen je Sprache
local W = ({de = {soll = "Soll", ist = "Ist", net = "^Netto", circ = "^Kreisen", avg = "^Mittel", ph = "^Thermik 1"},
            en = {soll = "Target", ist = "Actual", net = "^Net ", circ = "^Circling", avg = "^Avg", ph = "^Thermal 1"}})[LANG]
fly(52, -1.9)
for _, e in ipairs(texts) do print(string.format("  y=%3d  %s", e.y, e.s)) end
local function at(s) for _, e in ipairs(texts) do if e.s == s then return e end end end
local soll, ist, ph, net = at(W.soll), at(W.ist), find("^Speed"), find(W.net)
local nS, nI = at("58"), at("52")
check("Soll/Ist-Beschriftung, Phase und Netto vorhanden", soll and ist and ph and net)
check("Soll-Zahl 58 links gross", nS and nS.x < 20 and nS.f == FONT_MAXI)
check("Ist-Zahl 52 rechts gross", nI and nI.x > 250 and nI.f == FONT_MAXI)
check("Phase zwischen den Zahlen, gleiche Hoehe", ph and nS and nI and ph.x > nS.x + 20 and ph.x + #ph.s * 5 < nI.x and math.abs(ph.y - nS.y) <= 15)
check("Netto unten", net and net.y > 120)
local colored = false
for _, f in ipairs(fills) do if f.c ~= "255,255,255" and f.c ~= "0,0,0" then colored = true end end
check("kein farbiger Abweichungsbalken mehr", not colored)
check("Senderfarben verwendet (gefuelltes Feld in Vordergrundfarbe)", #fills == 1 and fills[1].c == "255,255,255")
fly(28, 1.6, 25)
local kr = find(W.circ)
check("beim Kreisen: Kreisen + Mittel unten", kr and find(W.avg) and kr.y > 120)
check("beim Kreisen: Thermikphase in der gewaehlten Sprache", find(W.ph))
print(fails == 0 and "ALLE LAYOUT-TESTS OK" or (fails .. " FEHLER"))
