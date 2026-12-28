FPHASE_TESTMODE = true
local LANG = LOCALE_ARG or "de"   -- drittes Argument von runlua.py: de oder en
local store, t, vals, played, rows = {}, 0, {}, {}, {}
local fails = 0
local function check(n, ok) print((ok and "  OK     " or "  FEHLER ") .. n); if not ok then fails = fails + 1 end end
system = {
  getLocale=function() return LANG end,
  pLoad=function(k,d) if store[k]~=nil then return store[k] end return d end,
  pSave=function(k,v) store[k]=v end,
  getSensors=function() return {
    {id=1,param=0,label="Eagle2"},
    {id=1,param=1,label="Vario",unit="m/s"},
    {id=1,param=2,label="Altitude",unit="m"},
    {id=1,param=3,label="GPS speed",unit="km/h"},
    {id=1,param=4,label="Course",unit="°"},
    {id=2,param=0,label="Rx"},{id=2,param=1,label="U Rx",unit="V"}} end,
  getSensorByID=function(id,p) local v=vals[p]; return v and {valid=true,value=v} or {valid=false} end,
  registerForm=function() end, registerTelemetry=function() end,
  getTimeCounter=function() return t end,
  getInputsVal=function() return SWV end,
  playFile=function(f) played[#played+1]=f return true end,
  playNumber=function(n,d,u) played[#played+1]=string.format("%.0f %s",n,u or "") end,
  playBeep=function() played[#played+1]="beep" end,
}
form={addRow=function()end,addLabel=function()end,addInputbox=function()end,addIntbox=function()end,
  addSelectbox=function(l,i) rows[#rows+1]=l[i]; print("  Vorschlag:", l[i]) end}
MENU_APPS,FONT_BOLD,FONT_MINI,FONT_MAXI,AUDIO_QUEUE=1,1,1,1,1
local app=dofile(APP_PATH or "/home/user/jeti/Apps/FPhase.lua")
store.sw="SW"; app.init()
-- Formular simulieren -> Vorschlaege
local reg; system.registerForm=function(a,b,c,f) reg=f end; app.init(); reg()
check("App in der gewaehlten Sprache", app.name == ({de = "Flugphasen", en = "Flight Modes"})[LANG])
check("Vorschlaege Vario, kein IAS, GPS, Kurs", rows[1]=="Eagle2: Vario [m/s]" and rows[2]=="---"
  and rows[3]=="Eagle2: GPS speed [km/h]" and rows[4]=="Eagle2: Course [°]")
check("Auswahltexte in der gewaehlten Sprache", rows[5]==({de="Nein",en="No"})[LANG] and rows[6]==({de="Aus",en="Off"})[LANG])
local T=FPHASE_TEST
print("L/D max check, sink(9.5)=",T.sinkAt(9.5))
check("Polarensinken bei 9,5 m/s = 0,29 m/s", math.abs(T.sinkAt(9.5)-0.29)<0.001)
local mono, lastMc = true, {}   -- mehr Sinken oder hoeheres MacCready darf die Sollfahrt nie senken
for _,mc in ipairs({0,1,2}) do T.setMc(mc); local lastV = 0
  for _,w in ipairs({1.0,0.3,0,-0.5,-1,-2}) do local v=T.speedToFly(w)
    if v < lastV or v < (lastMc[w] or 0) then mono = false end
    lastV, lastMc[w] = v, v
    print(string.format("MC %.0f  w %+.1f -> %3.0f km/h  %s",mc,w,v*3.6,({"T2","T1","Normal","Speed1","Speed2"})[T.phaseFromSpeed(v)])) end end
check("Sollfahrt steigt mit Sinken und MacCready", mono)
T.setMc(1)
local function run(sec, var, kmh, rate)
  local c = vals[4] or 0
  for i=1,sec*10 do t=t+100; c=(c+rate/10)%360; vals[1]=var; vals[3]=kmh; vals[4]=c; app.loop() end
end
local function ask(name, wav, num)
  SWV=-1; app.loop(); SWV=1; app.loop(); SWV=-1
  local got = table.concat(played," | "); played={}
  local want = "/Apps/FPhase/" .. LANG .. "/" .. wav .. ".wav" .. (num and (" | " .. num) or "")
  print(name, got); check("Ansage " .. wav .. (num and " mit Sollfahrt" or ""), got == want)
end
run(20,1.5,30,25); ask("Kreisen, +1.5 m/s :","t1")
run(20,0.4,30,25); ask("Kreisen, +0.4 m/s :","t2")
run(20,-0.3,36,0); ask("Gleiten ruhig     :","speed1")
run(20,-1.8,50,0); ask("Gleiten Saufen    :","speed2")
store.sayV=1; app.init(); run(20,-1.8,50,0); ask("mit Sollfahrt     :","speed1","58 km/h")
print(fails == 0 and "ALLE GRUNDTESTS OK" or (fails .. " FEHLER"))
