# Dibuja la animacion Grafiti (1080x2340, 30 fps) y hace bootanimation.zip y shutdownanimation.zip.
# En /a: OneUISans-VF.ttf (de la ROM) y PermanentMarker-Regular.ttf (google/fonts). Necesita fonttools, pillow y cairosvg.
import math,os,sys,zipfile,io
from multiprocessing import Pool
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
import cairosvg
from PIL import Image
W,H,FPS,K=1080,2340,30,2.5
LEGS=["M86 100L70 100L50 80L50 28","M170 100L186 100L206 80L206 28","M86 120L52 120L16 84","M170 120L204 120L240 84","M86 142L52 142L16 178","M170 142L204 142L240 178","M86 162L70 162L50 182L50 234","M170 162L186 162L206 182L206 234"]
BODY="M98 74H158L178 94V168L158 188H98L78 168V94ZM92 108V130L118 156V134ZM164 108V130L138 156V134Z"
def text(font,s,size,cx,y):
    gs=font.getGlyphSet(); cm=font.getBestCmap(); k=size/font['head'].unitsPerEm
    w=sum(gs[cm[ord(c)]].width for c in s)*k; x=cx-w/2; d=[]
    for c in s:
        g=gs[cm[ord(c)]]; p=SVGPathPen(gs); g.draw(TransformPen(p,(k,0,0,-k,x,y))); d.append(p.getCommands()); x+=g.width*k
    return " ".join(d)
def length(d):
    v=[float(n) for n in d[1:].replace("L"," ").split()]; P=list(zip(v[::2],v[1::2])); return sum(math.dist(a,b) for a,b in zip(P,P[1:]))
def ease(x): x=min(max(x,0),1); return 1-(1-x)**2.6
def mix(f): return "#%02x%02x%02x"%tuple(round(a+(255-a)*f) for a in (0xe5,0x23,0x2e))
def back(x):
    x=min(max(x,0),1); c=1.4; return 1+(c+1)*(x-1)**3+c*(x-1)**2
def svg(t,P):
    fl=max([1-ease((t-s)/.55) if s<=t<s+.55 else 0 for s in (1.9,2.5,4.4)])
    body=max(fl,1-ease(t/.55) if t<.55 else 0); pop=1+.1*max([1-ease((t-s)/.55) if s<=t<s+.55 else 0 for s in (1.9,2.5)])
    o=['<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="2340" viewBox="0 0 432 936"><rect width="432" height="936" fill="#000"/>']
    o.append(f'<g transform="translate(70 230) scale(1.14) translate(128 131) scale({pop:.4f}) translate(-128 -131)">')
    for i,d in enumerate(LEGS):
        q=ease((t-.6-i*.13)/.22)
        if q>0:
            L=length(d); o.append(f'<path d="{d}" fill="none" stroke="{mix(fl)}" stroke-width="13" stroke-linejoin="round" stroke-linecap="round" stroke-dasharray="{L*q:.2f} {L+20:.2f}"/>')
    o.append(f'<path fill-rule="evenodd" fill="{mix(body)}" fill-opacity="{min(t/.15,1):.3f}" d="{BODY}"/></g>')
    n=(t-2.55)/.45
    if n>0: s=1.7-.7*back(n); o.append(f'<path fill="#fff" fill-opacity="{min(n*2.2,1):.3f}" transform="translate(216 600) scale({s:.4f}) translate(-216 -600)" d="{P[0]}"/>')
    a=ease((t-3.2)/.8)
    if a>0: o.append(f'<g fill-opacity="{a:.3f}"><path fill="#a9acb2" d="{P[1]}"/><path fill="#fff" d="{P[2]}"/></g>')
    return "".join(o)+"</svg>"
def frame(a):
    t,P=a; im=Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg(t,P).encode()))).convert("RGB")
    bb=im.getbbox() or (0,0,2,2); c=im.crop(bb); b=io.BytesIO(); c.save(b,"PNG",optimize=True); return b.getvalue(),bb
if __name__=="__main__":
    pm=TTFont("/a/PermanentMarker-Regular.ttf"); ou=TTFont("/a/OneUISans-VF.ttf"); ax={x.axisTag:(x.minValue,x.maxValue) for x in ou["fvar"].axes}; print("ejes",ax)
    def inst(w):
        f=TTFont("/a/OneUISans-VF.ttf"); return instantiateVariableFont(f,{k:(w if k=="wght" else f["fvar"].axes[[x.axisTag for x in f["fvar"].axes].index(k)].defaultValue) for k in ax})
    P=[text(pm,"Spidey ROM",58,216,620),text(inst(400),"Powered by",16,216,844),text(inst(600),"JeisonCadenaC",23,216,870)]
    N=132; LO=18; T=[i/FPS for i in range(N)]+[4.4+i/FPS for i in range(LO)]
    with Pool() as p: R=p.map(frame,[(t,P) for t in T],chunksize=4)
    # Bucle: 18 fotogramas de destello + pausa. El ultimo es la arana en reposo.
    with zipfile.ZipFile("/a/bootanimation.zip","w",zipfile.ZIP_STORED) as z:
        z.writestr("desc.txt",f"{W} {H} {FPS}\nc 1 0 part0\np 0 72 part1\n")
        for n,rs in (("part0",R[:N]),("part1",R[N:])):
            z.writestr(n+"/trim.txt","".join(f"{b[2]-b[0]}x{b[3]-b[1]}+{b[0]}+{b[1]}\n" for _,b in rs))
            for i,(d,_) in enumerate(rs): z.writestr(f"{n}/{i:03d}.png",d)
    # Apagado: las patas se recogen y la arana desaparece (la entrada al reves, al doble de velocidad)
    with Pool() as p: Q=p.map(frame,[(max(1.85-i*2/FPS,0),P) for i in range(29)],chunksize=4)
    with zipfile.ZipFile("/a/shutdownanimation.zip","w",zipfile.ZIP_STORED) as z:
        z.writestr("desc.txt",f"{W} {H} {FPS}\nc 1 0 part0\nc 0 30 part1\n"); z.writestr("part0/trim.txt","".join(f"{b[2]-b[0]}x{b[3]-b[1]}+{b[0]}+{b[1]}\n" for _,b in Q))
        for i,(d,_) in enumerate(Q): z.writestr(f"part0/{i:03d}.png",d)
        z.writestr("part1/000.png",Q[-1][0]); z.writestr("part1/trim.txt","2x2+0+0\n")
    print("zip MB",round(os.path.getsize("/a/bootanimation.zip")/1e6,2),"texturas bucle MB",round(sum((b[2]-b[0])*(b[3]-b[1])*4 for _,b in R[N:])/1e6))
    S=Image.new("RGB",(8*274,585),"#444")
    for j,t in enumerate((.1,.9,1.95,2.3,2.65,3.0,3.5,4.3)):
        d,b=R[round(t*FPS)]; f=Image.new("RGB",(W,H)); f.paste(Image.open(io.BytesIO(d)),b[:2]); S.paste(f.resize((270,585)),(j*274,0))
    S.save("/a/hoja.png")
