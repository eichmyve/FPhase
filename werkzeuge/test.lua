FPHASE_TESTMODE = true
local store, t, vals, played = {}, 0, {}, {}
system = {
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
  addSelectbox=function(l,i) print("  Vorschlag:", l[i]) end}
MENU_APPS,FONT_BOLD,FONT_MINI,FONT_MAXI,AUDIO_QUEUE=1,1,1,1,1
local app=dofile(APP_PATH or "/home/user/jeti/Apps/FPhase.lua")
store.sw="SW"; app.init()
-- Formular simulieren -> Vorschlaege
local reg; system.registerForm=function(a,b,c,f) reg=f end; app.init(); reg()
local T=FPHASE_TEST
print("L/D max check, sink(9.5)=",T.sinkAt(9.5))
for _,mc in ipairs({0,1,2}) do T.setMc(mc)
  for _,w in ipairs({1.0,0.3,0,-0.5,-1,-2}) do local v=T.speedToFly(w)
    print(string.format("MC %.0f  w %+.1f -> %3.0f km/h  %s",mc,w,v*3.6,({"T2","T1","Normal","Speed1","Speed2"})[T.phaseFromSpeed(v)])) end end
T.setMc(1)
local function run(sec, var, kmh, rate)
  local c = vals[4] or 0
  for i=1,sec*10 do t=t+100; c=(c+rate/10)%360; vals[1]=var; vals[3]=kmh; vals[4]=c; app.loop() end
end
local function ask(name) SWV=-1; app.loop(); SWV=1; app.loop(); SWV=-1; print(name, table.concat(played," | ")); played={} end
run(20,1.5,30,25); ask("Kreisen, +1.5 m/s :")
run(20,0.4,30,25); ask("Kreisen, +0.4 m/s :")
run(20,-0.3,36,0); ask("Gleiten ruhig     :")
run(20,-1.8,50,0); ask("Gleiten Saufen    :")
store.sayV=1; app.init(); run(20,-1.8,50,0); ask("mit Sollfahrt     :")
