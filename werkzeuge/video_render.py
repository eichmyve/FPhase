import json, math, subprocess, wave, numpy as np
from PIL import Image, ImageDraw, ImageFont
W,H,FPS=1280,720,25; SW=880
segs=json.load(open("segs.json"))
sens=[l.split() for l in open("sensors.txt")]
app=[l.rstrip("\n").split("|") for l in open("app_out.txt")]
N=len(sens)
F="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"; FB="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
def f(s,b=False): return ImageFont.truetype(FB if b else F,s)
fT,fS,fM,fB,fXL,fH=f(46,True),f(22),f(18),f(18,True),f(44,True),f(26,True)
FLAP={"Thermik 2":6.1,"Thermik 1":3.7,"Normal":0.0,"Speed 1":-1.0,"Speed 2":-2.0}
SAY={"t2.wav":"Thermik zwei","t1.wav":"Thermik eins","normal.wav":"Normal","speed1.wav":"Speed eins","speed2.wav":"Speed zwei"}
def seg_at(t):
    for s in segs:
        if t<s["t1"]: return s
    return segs[-1]
# --- Kamera, Hoehe, Kreisen ---
camX=np.zeros(N); alt=np.zeros(N); circ=np.zeros(N,bool); theta=np.zeros(N); amp=np.zeros(N)
x=0; a=200; th=0; am=0
for n in range(N):
    va,kmh,crs,sw,c=float(sens[n][0]),float(sens[n][1]),float(sens[n][2]),int(sens[n][3]),int(sens[n][4])
    circ[n]=bool(c)
    am = min(1,am+1/(1.5*FPS)) if c else max(0,am-1/(1.5*FPS))
    v = kmh*6*(1-am)
    x+=v/FPS; a+=va/FPS; th+= (2*math.pi/8/FPS) if am>0 else 0
    camX[n]=x; alt[n]=a; theta[n]=th; amp[n]=am
GX,GY=380,290
s4=[s for s in segs if s["key"]=="therm1"][0]
nC=int((s4["t0"]+2.0)*FPS); thermX=camX[nC]+GX+40
sky=Image.new("RGB",(SW,H))
sd=ImageDraw.Draw(sky)
for y in range(H): k=y/H; sd.line([(0,y),(SW,y)],fill=(int(70+120*k),int(130+90*k),int(210+35*k)))
def hills(d,off,base,amp_,col,freq):
    pts=[(0,H)]
    for xx in range(0,SW+20,20):
        wx=(xx+off)
        y=base-amp_*(0.6*math.sin(wx*freq)+0.4*math.sin(wx*freq*2.3+1))
        pts.append((xx,y))
    pts.append((SW,H)); d.polygon(pts,fill=col)
def cloud(d,cx,cy,s,col=(250,250,252)):
    for dx,dy,r in [(-40,0,30),(0,-18,38),(38,-4,30),(70,6,22),(-70,8,20)]:
        d.ellipse([cx+dx*s-r*s,cy+dy*s-r*s,cx+dx*s+r*s,cy+dy*s+r*s],fill=col)
    d.rectangle([cx-80*s,cy+4*s,cx+85*s,cy+28*s],fill=col)
def rot(pts,ang,sx,sy,sc,face):
    c,s=math.cos(ang),math.sin(ang); out=[]
    for px,py in pts:
        px*=face; X=px*c - py*s*face; Y=px*s*face + py*c
        out.append((sx+X*sc,sy+Y*sc))
    return out
FUSE=[(70,0),(62,-6),(40,-9),(10,-8),(-20,-4),(-110,-2),(-118,-3),(-118,2),(-20,4),(10,7),(40,8),(62,5)]
FIN=[(-100,-2),(-122,-34),(-112,-34),(-90,-2)]
NEAR=[(22,4),(-2,4),(-60,70),(-48,70)]
FARW=[(20,-6),(-2,-6),(-34,-52),(-26,-52)]
CANOPY=[(55,-6),(38,-12),(22,-10),(30,-7)]
def glider(d,sx,sy,sc,face,pitch):
    ang=math.radians(pitch)
    d.polygon(rot(FARW,ang,sx,sy,sc,face),fill=(200,205,215))
    d.polygon(rot(FIN,ang,sx,sy,sc,face),fill=(225,60,50))
    d.polygon(rot(FUSE,ang,sx,sy,sc,face),fill=(245,245,248),outline=(90,95,110))
    d.polygon(rot(CANOPY,ang,sx,sy,sc,face),fill=(60,80,110))
    d.polygon(rot(NEAR,ang,sx,sy,sc,face),fill=(250,250,252),outline=(90,95,110))
    tip=rot([(-54,70)],ang,sx,sy,sc,face)[0]; d.ellipse([tip[0]-3,tip[1]-3,tip[0]+3,tip[1]+3],fill=(225,60,50))
def airfoil(d,ox,oy,L,flap):
    pts=[]
    for i in range(41):
        xx=i/40; t=0.14*5*(0.2969*math.sqrt(xx)-0.126*xx-0.3516*xx**2+0.2843*xx**3-0.1015*xx**4)
        pts.append((xx,t))
    hinge=0.72; fd=math.atan2(flap*6/70,1)  # 6x ueberhoeht
    def tf(xx,y):
        if xx<=hinge: return (ox+xx*L, oy-y*L)
        dx=(xx-hinge); return (ox+(hinge+dx*math.cos(fd))*L+ y*L*math.sin(fd)*0, oy-(y- dx*math.sin(fd))*L)
    up=[tf(x_,y_) for x_,y_ in pts]; lo=[tf(x_,-y_*0.35) for x_,y_ in reversed(pts)]
    d.polygon(up+lo,fill=(235,238,242),outline=(40,45,55))
    hx=ox+hinge*L; d.line([(hx,oy-14),(hx,oy+10)],fill=(150,155,165))
s_n={s["key"]:s for s in segs}
ann=[(i,r[2].split("/")[-1]) for i,r in enumerate(app) if r[2]]
ff=subprocess.Popen(["ffmpeg","-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-",
    "-i","audio.wav","-c:v","libx264","-preset","medium","-crf","20","-pix_fmt","yuv420p","-c:a","aac","-b:a","128k","-shortest",
    "/home/user/FPhase_Erklaervideo.mp4"],stdin=subprocess.PIPE)
# --- Audio ---
SR=22050; buf=np.zeros(int((N/FPS+1)*SR))
def addwav(fn,t,g=1.0):
    w=wave.open(fn); x_=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)*g
    i=int(t*SR); buf[i:i+len(x_)]+=x_[:len(buf)-i]
for s in segs: addwav(s["nar"], s["t0"]+0.8)
for i,fn in ann: addwav("/home/user/jeti/Apps/FPhase/"+fn, i/FPS+0.15, 1.1)
buf=np.clip(buf,-32000,32000).astype(np.int16)
w=wave.open("audio.wav","w"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(buf.tobytes()); w.close()
# Video muss nach audio.wav starten -> ffmpeg neu starten
ff.kill(); ff=subprocess.Popen(ff.args,stdin=subprocess.PIPE)
rng=np.random.default_rng(1); parts=rng.random((60,2))
for n in range(N):
    t=n/FPS; s=seg_at(t); va=float(sens[n][0]); kmh=float(sens[n][1]); sw=int(sens[n][3])
    phase,line2=app[n][0],app[n][1]
    img=Image.new("RGB",(W,H),(24,28,36)); img.paste(sky,(0,0)); d=ImageDraw.Draw(img,"RGBA")
    cx=camX[n]; gshift=(alt[n]-200)*1.4
    for i in range(5):
        wx=i*520+180; X=(wx-cx*0.15)%(SW+400)-200; cloud(d,X,90+40*(i%2),0.8)
    tx=thermX-cx
    if -300<tx<SW+300:
        cloud(d,tx,70,1.3)
        strength=max(0,va)/1.6 if amp[n]>0 or t>=s4["t0"] else 0.6
        d.rectangle([tx-130,110,tx+130,H],fill=(255,190,90,int(55+40*strength)))
        for px,py in parts:
            yy=(py*H - t*90*(0.5+strength))%(H-120)+120; xx=tx-120+px*240
            d.polygon([(xx,yy-10),(xx-6,yy),(xx+6,yy)],fill=(255,140,30,150))
    if va<-0.8 and amp[n]==0:
        k=min(1,(-va-0.8)/2.2)
        d.rectangle([0,0,SW,H],fill=(40,70,160,int(40*k)))
        for px,py in parts[:40]:
            yy=(py*H + t*120*(0.5+k))%H; xx=(px*SW - cx*1.0)%SW
            d.polygon([(xx,yy+10),(xx-6,yy),(xx+6,yy)],fill=(30,60,170,int(170*k)))
    hills(d,cx*0.3,470+gshift*0.5,40,(110,150,120),0.004)
    hills(d,cx*1.0,560+gshift,25,(70,125,70),0.008)
    # Modell
    if amp[n]>0:
        th=theta[n]; R=75*amp[n]
        sx=tx + R*math.sin(th) if amp[n]>=1 else GX+(tx-GX)*0+R*math.sin(th)
        sx=GX+40*0+ R*math.sin(th) + (tx-GX)*amp[n]
        face=1 if math.cos(th)>=0 else -1; sc=0.9+0.25*math.cos(th)
        sy=GY-15*math.sin(th); pitch=3
        if abs(math.cos(th))<0.25: sc*=0.95
    else:
        sx,sy,face,sc=GX,GY+6*math.sin(t*1.3),1,1.0
        pitch=2-(kmh-34)/30*10
    glider(d,sx,sy,sc,face,pitch)
    # Panel
    d.rectangle([SW,0,W,H],fill=(28,33,43))
    d.text((SW+24,18),"Jeti-Sender",font=fB,fill=(170,180,195))
    d.rectangle([SW+20,46,W-20,250],fill=(232,236,240))
    d.rectangle([SW+20,46,W-20,72],fill=(36,72,120)); d.text((SW+30,49),"Prestige 2PK PRO",font=fB,fill="white")
    d.rectangle([SW+28,82,W-28,240],fill="white",outline=(150,160,170))
    d.rectangle([SW+28,82,W-28,100],fill=(210,216,224)); d.text((SW+34,83),"Flugphasen",font=f(13,True),fill=(20,24,30))
    d.text((SW+36,110),phase,font=fXL,fill=(20,24,30)); d.text((SW+36,205),line2,font=f(16),fill=(20,24,30))
    y=272
    for lab,val in [("Vario (TEK)",f"{va:+.1f} m/s"),("GPS-Geschw.",f"{kmh:.0f} km/h"),("Höhe",f"{alt[n]:.0f} m"),
                    ("Flug",("Kreisen" if circ[n] else "Geradeaus"))]:
        d.text((SW+24,y),lab,font=fM,fill=(170,180,195)); d.text((SW+220,y),val,font=fB,fill="white"); y+=30
    fl=FLAP.get(phase,0)
    d.text((SW+24,y+8),f"Klappe: {fl:+.1f} mm".replace(".",","),font=fB,fill=(255,200,90))
    d.text((SW+230,y+11),"(6× überhöht)",font=f(13),fill=(140,150,165))
    airfoil(d,SW+40,y+70,300,fl)
    # Schalter
    yS=620; on=sw>0
    d.text((SW+24,yS),"Schalter SF",font=fM,fill=(170,180,195))
    d.rounded_rectangle([SW+160,yS-2,SW+220,yS+26],radius=14,fill=(60,170,90) if on else (80,88,100))
    kx=SW+205 if on else SW+175; d.ellipse([kx-11,yS+1,kx+11,yS+23],fill="white")
    last=[(i,fn) for i,fn in ann if i<=n and n-i<FPS*2.5]
    if last:
        d.rounded_rectangle([SW+24,yS+40,W-20,yS+84],radius=10,fill=(255,200,90))
        sp=[(SW+38,yS+56),(SW+46,yS+56),(SW+56,yS+48),(SW+56,yS+76),(SW+46,yS+68),(SW+38,yS+68)]; d.polygon(sp,fill=(30,30,30))
        d.arc([SW+52,yS+50,SW+68,yS+74],-60,60,fill=(30,30,30),width=3)
        d.text((SW+80,yS+50),"Ansage: „"+SAY[last[-1][1]]+"“",font=fB,fill=(30,30,30))
    # Untertitel / Titel
    if s["key"] in ("title","outro"):
        al=min(1,(t-s["t0"])/0.6, (s["t1"]-t)/0.6) if s["key"]=="title" else min(1,(t-s["t0"])/0.6)
        d.rounded_rectangle([60,200,SW-60,380],radius=16,fill=(20,25,35,int(200*al)))
        if s["key"]=="title":
            d.text((90,225),"Flugphasen-App",font=fT,fill=(255,255,255,int(255*al)))
            d.text((92,290),"Prestige 2PK PRO  ·  Eagle 2 PRO  ·  Jeti",font=fS,fill=(255,200,90,int(255*al)))
            d.text((92,325),"Welche Flugphase passt gerade?",font=fS,fill=(220,225,235,int(255*al)))
        else:
            d.text((90,240),"Gute Flüge!",font=fT,fill=(255,255,255,int(255*al)))
            d.text((92,310),"Ansage jederzeit per Schalter",font=fS,fill=(255,200,90,int(255*al)))
    d.rectangle([0,H-62,SW,H],fill=(15,18,25,200))
    d.text((24,H-48),s["sub"],font=f(21),fill="white")
    ff.stdin.write(img.tobytes())
ff.stdin.close(); ff.wait(); print("ok")
