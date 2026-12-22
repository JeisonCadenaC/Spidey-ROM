"""Genera los conceptos de logo de Spidey-ROM (SVG, geometría a 45°)."""
def L(pts, w, close=False, join="round", cap="butt"):
    d="M"+" L".join(f"{x:g} {y:g}" for x,y in pts)+("Z" if close else "")
    return f'<path d="{d}" fill="none" stroke="#000" stroke-width="{w}" stroke-linejoin="{join}" stroke-linecap="{cap}"/>'
def mir(p): return [(256-x,y) for x,y in p]
def rot(p): return [(256-x,256-y) for x,y in p]
def svg(body,w=256): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:g} 256">{body}</svg>\n'

# A: chip cuyos pines son las patas
legs=[[(170,100),(186,100),(206,80),(206,28)],[(170,120),(204,120),(240,84)],[(170,142),(204,142),(240,178)],[(170,162),(186,162),(206,182),(206,234)]]
A='<path fill-rule="evenodd" d="M98 74H158L178 94V168L158 188H98L78 168V94Z M92 108V130L118 156V134Z M164 108V130L138 156V134Z" fill="#000"/>'
A+="".join(L(p,13,cap="round")+L(mir(p),13,cap="round") for p in legs)

# B: la S es el cuerpo, con simetría de giro
S=[(170,98),(170,78),(152,60),(104,60),(86,78),(86,110),(104,128),(152,128),(170,146),(170,178),(152,196),(104,196),(86,178),(86,158)]
lb=[[(162,74),(192,44),(192,16)],[(170,90),(204,90),(234,60)],[(170,152),(204,152),(234,182)],[(162,182),(192,212),(192,240)]]
B=L(S,26,join="miter")+"".join(L(p,12,cap="round")+L(rot(p),12,cap="round") for p in lb[:2]+lb[2:])

# C: botón de encendido; la barra es el hilo del que cuelga la araña
import math
cx,cy,r=128,140,92; a=math.radians(28)
x1,y1=cx+r*math.sin(a),cy-r*math.cos(a)
C=f'<path d="M{x1:.2f} {y1:.2f} A{r} {r} 0 1 1 {2*cx-x1:.2f} {y1:.2f}" fill="none" stroke="#000" stroke-width="20" stroke-linecap="round"/>'
C+=L([(128,20),(128,120)],9,cap="round")+'<circle cx="128" cy="121" r="13"/><ellipse cx="128" cy="155" rx="20" ry="25"/>'
for p in ([(128,125),(152,111),(160,88)],[(128,129),(162,129),(178,113)],[(128,133),(158,146),(172,170)],[(128,137),(152,161),(152,190)]):
    C+=L(p,8,cap="round")+L(mir(p),8,cap="round")

# Letras propias, monolínea y con chaflán de 45°
G={'S':(60,[[(60,0),(12,0),(0,12),(0,28),(12,40),(48,40),(60,52),(60,68),(48,80),(0,80)]]),
'P':(60,[[(0,87),(0,0),(48,0),(60,12),(60,36),(48,48),(0,48)]]),'I':(0,[[(0,-7),(0,87)]]),
'D':(60,[[(0,0),(44,0),(60,16),(60,64),(44,80),(0,80),(0,-7)]]),'E':(52,[[(59,0),(0,0),(0,80),(59,80)],[(0,40),(48,40)]]),
'Y':(60,[[(0,-7),(0,24),(16,40),(44,40),(60,24),(60,-7)],[(30,40),(30,87)]]),'-':(30,[[(0,40),(30,40)]]),
'R':(60,[[(0,87),(0,0),(48,0),(60,12),(60,34),(48,46),(0,46)],[(30,46),(60,76),(60,87)]]),
'O':(60,[[(12,0),(48,0),(60,12),(60,68),(48,80),(12,80),(0,68),(0,12),(12,0),(30,0)]]),
'M':(72,[[(0,87),(0,0),(6,0),(36,34),(66,0),(72,0),(72,87)]])}
def word(x,y,s=1):
    out=""
    for ch in "SPIDEY-ROM":
        w,ps=G[ch]
        for p in ps: out+=L([(x+a*s,y+b*s) for a,b in p],14*s,join="miter")
        x+=(w+32)*s
    return out,x-32*s
for n,b in zip("a",(A,)):
    open(f"{n}-simbolo.svg","w").write(svg(b))
    t,x=word(290,88); open(f"{n}-logo.svg","w").write(svg(b+t,x+16))
