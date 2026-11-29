from PIL import Image, ImageDraw, ImageFont
S=2
F="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"; FB="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
def f(sz,b=False): return ImageFont.truetype(FB if b else F, sz*S)
fonts={1:f(13,True),2:f(13),3:f(10),4:f(34,True),5:f(20,True)}
BG=(232,236,240); FG=(20,24,30); BAR=(36,72,120); SELBG=(255,255,255); ACC=(0,110,200)
lines=[l.rstrip("\n").split("|") for l in open("draw.txt",encoding="utf-8")]
form=[];teles=[];cur=None
for l in lines:
    if l[0]=="FORM": cur=form
    elif l[0]=="TELE": cur=[l[1]]; teles.append(cur)
    elif l[0]=="END": cur=None
    else: cur.append(l)
def screen(h): 
    im=Image.new("RGB",(320*S,h*S),BG); return im,ImageDraw.Draw(im)
# ---- Formular (scrollbar, zwei Seiten) ----
rows=[];r=None
for l in form:
    if l[0]=="ROW": r=[];rows.append(r)
    else: r.append(l)
def draw_form(rws,title):
    im,d=screen(240)
    d.rectangle([0,0,320*S,26*S],fill=BAR); d.text((8*S,4*S),title,font=f(14,True),fill="white")
    d.text((262*S,6*S),"12:04",font=f(11),fill="white")
    y=32
    for rw in rws:
        for i,e in enumerate(rw):
            if e[0]=="LABEL":
                fn={"B":fonts[1],"N":fonts[2],"M":fonts[3]}[e[2]]
                d.text((8*S,(y+3)*S),e[1],font=fn,fill=(180,40,30) if e[2]=="M" else FG)
            else:
                x0=8 if len(rw)==1 else 200
                d.rounded_rectangle([x0*S,y*S,312*S,(y+21)*S],radius=4*S,fill=SELBG,outline=(150,160,170),width=S)
                d.text(((x0+6)*S,(y+3)*S),e[1],font=fonts[2],fill=ACC if e[0]!="INT" else FG)
        y+=25
    return im
p1=draw_form(rows[:8],"Flugphasen  (1/2)"); p2=draw_form(rows[8:],"Flugphasen  (2/2)")
# ---- Telemetrie (Hauptbildschirm mit Fenster) ----
def tele(t):
    im,d=screen(110)
    d.rectangle([0,0,320*S,20*S],fill=BAR); d.text((8*S,3*S),"Prestige 2PK PRO",font=f(12,True),fill="white")
    ox,oy=1,24
    d.rectangle([ox*S,oy*S,(ox+318)*S,(oy+84)*S],fill="white",outline=(150,160,170),width=S)
    d.rectangle([ox*S,oy*S,(ox+318)*S,(oy+12)*S],fill=(210,216,224))
    d.text(((ox+4)*S,(oy+0)*S),"Flugphasen",font=f(9,True),fill=FG)
    for e in t[1:]:
        _,x,y,fn,s=e; d.text(((ox+int(x))*S,(oy+12+int(y)*0.95)*S),s,font=fonts[int(fn)],fill=FG)
    return im
ts=[(t[0],tele(t)) for t in teles]
# ---- Gesamtbild ----
W=320*S*2+60*S; H=(240*S+40*S)+ (110*S+30*S)*2+40*S
img=Image.new("RGB",(W,H),(250,250,250)); d=ImageDraw.Draw(img)
d.text((20*S,8*S),"App-Menü (Zubehör → Benutzer-Applikationen → Flugphasen)",font=f(13,True),fill=FG)
img.paste(p1,(20*S,30*S)); img.paste(p2,(40*S+320*S,30*S))
y=30*S+240*S+20*S
d.text((20*S,y),"Telemetriefenster im Flug (simulierte Eagle-Werte)",font=f(13,True),fill=FG); y+=22*S
for i,(cap,im) in enumerate(ts):
    x=20*S if i%2==0 else 40*S+320*S; yy=y+(i//2)*(110*S+30*S)
    d.text((x,yy),cap,font=f(11),fill=(80,90,100)); img.paste(im,(x,yy+16*S))
img.save("/home/user/FPhase_Bildschirme.png")
print(img.size)
