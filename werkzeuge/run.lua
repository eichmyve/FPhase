FPHASE_TESTMODE = true
local store, t, vals, played = {sw="SF"}, 0, {}, nil
system = {
  pLoad=function(k,d) if store[k]~=nil then return store[k] end return d end, pSave=function(k,v) store[k]=v end,
  getSensors=function() return {{id=1,param=0,label="Eagle2 PRO"},{id=1,param=1,label="Vario",unit="m/s"},
    {id=1,param=3,label="GPS speed",unit="km/h"},{id=1,param=4,label="Course",unit="°"}} end,
  getSensorByID=function(id,p) local v=vals[p]; return v and {valid=true,value=v} or {valid=false} end,
  registerForm=function() end, registerTelemetry=function(a,b,c,f) TELEF=f end,
  getTimeCounter=function() return t end, getInputsVal=function() return SWV end,
  playFile=function(f) played=f return true end, playNumber=function() end, playBeep=function() end }
FONT_BOLD,FONT_MINI,FONT_MAXI,AUDIO_QUEUE,MENU_APPS=1,3,4,1,1
local txt={}
lcd={drawText=function(x,y,s) txt[#txt+1]=s end}
form={}
local app=dofile(APP_PATH or "/home/user/jeti/Apps/FPhase.lua"); app.init()
for line in io.lines("sensors.txt") do
  local va,kmh,crs,sw=line:match("(%S+) (%S+) (%S+) (%S+)")
  vals[1]=tonumber(va); vals[3]=tonumber(kmh); vals[4]=tonumber(crs); SWV=tonumber(sw)
  t=t+40; played=nil; app.loop(); txt={}; TELEF(318,76)
  print((txt[1] or "").."|"..(txt[2] or "").."|"..(played or ""))
end
