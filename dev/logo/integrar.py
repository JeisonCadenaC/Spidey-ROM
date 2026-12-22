"""Lleva el logo elegido (a-simbolo.svg / a-logo.svg) a los recursos de Ajustes."""
import re
RED="#e5202b"
R="unica/mods/settings/SecSettings.apk/res/"
t=open("dev/logo/a-simbolo.svg").read(); body=""
for p in re.findall(r"<path[^>]*/>",t):
    d=re.search(r'\bd="([^"]+)"',p)[1]
    if "stroke-width" in p:
        w=re.search(r'stroke-width="([^"]+)"',p)[1]
        body+=f'        <path android:pathData="{d}" android:strokeColor="#ffffff" android:strokeWidth="{w}" android:strokeLineCap="round" android:strokeLineJoin="round" />\n'
    else: body+=f'        <path android:fillColor="#ffffff" android:pathData="{d}" android:fillType="evenOdd" />\n'
f=R+"drawable/sec_ic_settings_unica.xml"; s=open(f,encoding="utf-8",newline="").read()
s,n=re.subn(r"    <group .*?</group>\n",lambda m:f'    <group android:scaleX="0.08" android:scaleY="0.08" android:translateX="3.76" android:translateY="3.52">\n{body}    </group>\n',s,flags=re.S); assert n==1
open(f,"w",encoding="utf-8",newline="").write(s)
f=R+"values/colors.xml"; s=open(f,encoding="utf-8",newline="").read()
s,n=re.subn(r'(sec_dashboard_unica_color">)#\w+',r"\g<1>"+RED,s); assert n==1
open(f,"w",encoding="utf-8",newline="").write(s)
t=open("dev/logo/a-logo.svg").read(); open("dev/logo/cabecera.svg","w").write(t.replace("#000",RED))
