FPHASE_TESTMODE = true
local store, t, vals = {sw="SF"}, 0, {}
local out = io.open("draw.txt","w")
system = {
  pLoad=function(k,d) if store[k]~=nil then return store[k] end return d end,
  pSave=function(k,v) store[k]=v end,
  getSensors=function() return {
    {id=1,param=0,label="Eagle2 PRO"},{id=1,param=1,label="Vario",unit="m/s"},
    {id=1,param=2,label="Altitude",unit="m"},{id=1,param=3,label="GPS speed",unit="km/h"},
    {id=1,param=4,label="Course",unit="°"},{id=2,param=0,label="Rx"},{id=2,param=1,label="U Rx",unit="V"}} end,
  getSensorByID=function(id,p) local v=vals[p]; return v and {valid=true,value=v} or {valid=false} end,
  registerForm=function(a,b,c,f) FORMF=f end, registerTelemetry=function(a,b,c,f) TELEF=f end,
  getTimeCounter=function() return t end, getInputsVal=function() return -1 end,
  playFile=function() return true end, playNumber=function() end, playBeep=function() end,
}
local function w(s) out:write(s,"\n") end
form={addRow=function(n) w("ROW|"..n) end,
  addLabel=function(p) w("LABEL|"..p.label.."|"..((p.font==1) and "B" or (p.font==3 and "M" or "N"))) end,
  addSelectbox=function(l,i) w("SEL|"..l[i]) end,
  addInputbox=function() w("SW|SF ↓") end,
  addIntbox=function(v,mi,ma,de,dec) w("INT|"..(dec>0 and string.format("%."..dec.."f",v/10^dec) or tostring(v))) end}
FONT_BOLD,FONT_NORMAL,FONT_MINI,FONT_MAXI,FONT_BIG,AUDIO_QUEUE,MENU_APPS=1,2,3,4,5,1,1
lcd={drawText=function(x,y,s,f) w(string.format("TXT|%d|%d|%d|%s",x,y,f or 2,s)) end}
local app=dofile(APP_PATH or "/home/user/jeti/Apps/FPhase.lua"); app.init()
w("FORM"); FORMF(); w("END")
local function run(sec,var,kmh,rate) local c=vals[4] or 0
  for i=1,sec*10 do t=t+100; c=(c+rate/10)%360; vals[1]=var; vals[3]=kmh; vals[4]=c; app.loop() end end
local sc={{"Kreisen in starker Thermik",1.6,28,25},{"Kreisen in schwacher Thermik",0.4,26,25},
  {"Gleitflug, ruhige Luft",-0.3,34,0},{"Gleitflug im Saufen",-1.9,52,0}}
for _,s in ipairs(sc) do run(25,s[2],s[3],s[4]); w("TELE|"..s[1]); TELEF(318,76); w("END") end
out:close()
