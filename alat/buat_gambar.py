"""Menggambar maskot Paman Haji, pion, dan ikon petak (SVG -> PNG)."""
import cairosvg, os, re
G=os.path.join(os.path.dirname(__file__),'..','aset','gambar'); os.makedirs(G,exist_ok=True)
T='#2a1a12'
def rapi(m):
    # atribut yang ditulis dua kali: yang terakhir menang
    d=dict(re.findall(r'([\w:-]+)="([^"]*)"',m.group(2)))
    return '<'+m.group(1)+''.join(f' {k}="{v}"' for k,v in d.items())+(m.group(3) or '')+'>'
def simpan(nama,svg,w):
    svg=re.sub(r'<([a-zA-Z]+)((?:\s+[\w:-]+="[^"]*")+)\s*(/)?>',rapi,svg)
    cairosvg.svg2png(bytestring=svg.encode(),write_to=f'{G}/{nama}.png',output_width=w)

def paman(muka):
    # muka: senyum, kaget, licik, sedih
    alis={'senyum':('M168 212 q28 -20 56 -6','M288 206 q28 -14 56 6'),
          'kaget':('M166 190 q28 -26 56 -10','M290 180 q28 -16 56 10'),
          'licik':('M166 200 q30 2 58 20','M288 206 q24 -30 58 -22'),
          'sedih':('M166 220 q24 -26 56 -26','M290 194 q32 0 56 26')}[muka]
    pupil={'senyum':(200,252,312,252,11),'kaget':(200,250,312,250,7),'licik':(210,254,322,254,10),'sedih':(200,260,312,260,11)}[muka]
    mata=''.join(f'<ellipse cx="{x}" cy="250" rx="25" ry="{28 if muka=="kaget" else 22}" fill="#fff"/>' for x in(200,312))
    p=pupil
    mata+=f'<circle cx="{p[0]}" cy="{p[1]}" r="{p[4]}" fill="{T}"/><circle cx="{p[2]}" cy="{p[3]}" r="{p[4]}" fill="{T}"/><circle cx="{p[0]-4}" cy="{p[1]-5}" r="4" fill="#fff"/><circle cx="{p[2]-4}" cy="{p[3]-5}" r="4" fill="#fff"/>'
    if muka=='licik':
        mata+='<path d="M172 246 q28 -26 58 -2 l0 -26 l-58 0z M284 244 q28 -24 58 2 l0 -28 l-58 0z" fill="#d99a66"/>'
    mulut={'senyum':f'<path d="M212 342 q44 46 88 0 q-44 14 -88 0z" fill="#7c2322" stroke="{T}" stroke-width="6" stroke-linejoin="round"/><path d="M222 347 q34 10 68 0 l-4 8 q-30 8 -60 0z" fill="#fff"/>',
           'kaget':f'<ellipse cx="256" cy="360" rx="20" ry="25" fill="#7c2322" stroke="{T}" stroke-width="6"/><ellipse cx="256" cy="374" rx="11" ry="8" fill="#e0716a"/>',
           'licik':f'<path d="M222 352 q46 22 86 -18" fill="none" stroke="{T}" stroke-width="8" stroke-linecap="round"/><rect x="284" y="338" width="13" height="12" rx="2" fill="#f7c948" stroke="{T}" stroke-width="3" transform="rotate(-28 290 344)"/>',
           'sedih':f'<path d="M222 368 q34 -28 68 0" fill="none" stroke="{T}" stroke-width="8" stroke-linecap="round"/><path d="M172 284 q-12 20 0 28 q14 -8 0 -28z" fill="#7cc8ee" stroke="{T}" stroke-width="3"/>'}[muka]
    # motif kawung buatan sendiri
    motif=''.join(f'<g transform="translate({x} {y})" fill="#f2c14e" opacity=".85"><ellipse rx="5" ry="12" cy="-14"/><ellipse rx="5" ry="12" cy="14"/><ellipse rx="12" ry="5" cx="-14"/><ellipse rx="12" ry="5" cx="14"/></g>' for y in range(450,680,58) for x in range(80+(y//58%2)*29,460,58))
    lengan_kanan={'kaget':'M392 486 q74 -30 62 -118','senyum':'M392 486 q70 -20 66 -96'}.get(muka,'M392 490 q60 40 6 86')
    import math
    def jr(w,b): return ''.join(f'<path d="M459 370 L{459+r*math.sin(math.radians(a)):.0f} {370-r*math.cos(math.radians(a)):.0f}" stroke="{w}" stroke-width="{b}" fill="none"/>' for a,r in((-22,72),(-4,80),(14,76),(32,64),(-66,54)))
    jari=jr(T,30)+f'<circle cx="459" cy="374" r="34" fill="#e8ad78"/>'+jr('#e8ad78',16)
    tk={'kaget':(454,352),'senyum':(459,374)}.get(muka,(392,582))
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 680">
<defs><clipPath id="b"><path d="M108 680 q-20 -190 60 -236 q88 -36 176 0 q80 46 60 236z"/></clipPath></defs>
<g stroke-linejoin="round" stroke-linecap="round">
<path d="{lengan_kanan}" fill="none" stroke="{T}" stroke-width="70"/><path d="{lengan_kanan}" fill="none" stroke="#11695c" stroke-width="54"/>
<path d="M108 680 q-20 -190 60 -236 q88 -36 176 0 q80 46 60 236z" fill="#148371" stroke="{T}" stroke-width="10"/>
<g clip-path="url(#b)">{motif}<path d="M228 430 h56 v260 h-56z" fill="#0f6458"/><path d="M256 440 v240" stroke="#f2c14e" stroke-width="4"/>{''.join(f'<circle cx="256" cy="{y}" r="7" fill="#f7d774" stroke="{T}" stroke-width="3"/>' for y in(480,530,580,630))}</g>
<path d="M206 420 l50 44 l50 -44 l16 26 l-46 46 l-20 -22 l-20 22 l-46 -46z" fill="#fdf6e3" stroke="{T}" stroke-width="7"/>
<circle cx="{tk[0]}" cy="{tk[1]}" r="34" fill="#e8ad78" stroke="{T}" stroke-width="8"/>
{jari if muka=='senyum' else ''}
<path d="M120 500 q-66 50 -6 92" fill="none" stroke="{T}" stroke-width="70"/><path d="M120 500 q-66 50 -6 92" fill="none" stroke="#11695c" stroke-width="54"/>
<g transform="rotate(-10 170 590)"><rect x="126" y="540" width="100" height="118" rx="9" fill="#8a2f2b" stroke="{T}" stroke-width="8"/><rect x="142" y="556" width="68" height="34" rx="4" fill="#fdf6e3"/><path d="M152 568 h48 M152 579 h30" stroke="{T}" stroke-width="4"/></g>
<circle cx="136" cy="602" r="32" fill="#e8ad78" stroke="{T}" stroke-width="8"/>
<ellipse cx="116" cy="272" rx="25" ry="34" fill="#dc9c66" stroke="{T}" stroke-width="8"/><ellipse cx="396" cy="272" rx="25" ry="34" fill="#dc9c66" stroke="{T}" stroke-width="8"/>
<path d="M256 118 q142 0 142 150 q0 164 -142 170 q-142 -6 -142 -170 q0 -150 142 -150z" fill="#e8ad78" stroke="{T}" stroke-width="10"/>
<path d="M119 300 q6 128 137 134 q131 -6 137 -134 q-14 104 -137 106 q-123 -2 -137 -106z" fill="#d99a66"/>
<ellipse cx="160" cy="312" rx="24" ry="15" fill="#ef8f78" opacity=".65"/><ellipse cx="352" cy="312" rx="24" ry="15" fill="#ef8f78" opacity=".65"/>
{mata}
<g fill="none" stroke="#d9a521" stroke-width="8"><circle cx="200" cy="250" r="38"/><circle cx="312" cy="250" r="38"/><path d="M238 246 q18 -12 36 0 M162 246 l-44 -8 M350 246 l44 -8"/></g>
<path d="{alis[0]}" fill="none" stroke="#4a3a33" stroke-width="13"/><path d="{alis[1]}" fill="none" stroke="#4a3a33" stroke-width="13"/>
{mulut}
<path d="M256 262 q-34 26 -26 44 q26 18 52 0 q8 -18 -26 -44z" fill="#dc9c66" stroke="{T}" stroke-width="6"/>
<path d="M256 318 q-28 -14 -50 6 q-20 18 -44 2 q12 34 50 28 q30 -4 44 -20 q14 16 44 20 q38 6 50 -28 q-24 16 -44 -2 q-22 -20 -50 -6z" fill="#4a3a33" stroke="{T}" stroke-width="5"/>
<path d="M122 190 q-6 -146 134 -150 q140 4 134 150 q-134 -48 -268 0z" fill="#fffaf0" stroke="{T}" stroke-width="10"/>
<path d="M122 190 q134 -48 268 0 l0 -30 q-134 -46 -268 0z" fill="#efe3c8" stroke="{T}" stroke-width="7"/>
<path d="M150 158 l16 -13 l16 5 l16 -15 l16 7 l18 -13 l24 8 l24 -8 l18 13 l16 -7 l16 15 l16 -5 l16 13" fill="none" stroke="#d9a521" stroke-width="5"/>
</g></svg>'''
for m in('senyum','kaget','licik','sedih'): simpan('paman_'+m,paman(m),420)

# ikon aplikasi
kepala=paman('senyum').split('>',1)[1].rsplit('</svg>',1)[0]
def ikon(latar): return f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 512 512"><defs><clipPath id="r"><rect width="512" height="512" rx="{110 if latar=='r' else 0}"/></clipPath></defs><g clip-path="url(#r)"><rect width="512" height="512" fill="#d93636"/>{''.join(f'<path d="M256 300 L{256+900*__import__("math").cos(a*.2618):.0f} {300+900*__import__("math").sin(a*.2618):.0f} L{256+900*__import__("math").cos((a+1)*.2618):.0f} {300+900*__import__("math").sin((a+1)*.2618):.0f}z" fill="#f08a24"/>' for a in range(0,24,2))}<g transform="translate(36 56) scale(.86)">{kepala}</g></g></svg>'''
simpan('ikon',ikon('r'),256); simpan('ikon_192',ikon('r'),192)
simpan('ikon_depan',f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 432 432"><g transform="translate(76 92) scale(.545)">{kepala}</g></svg>',432)
simpan('ikon_latar','<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 432 432"><rect width="432" height="432" fill="#e2622b"/><circle cx="216" cy="216" r="150" fill="#f3a02c"/></svg>',432)

# ikon petak & pion, kanvas 128
S=f'stroke="{T}" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"'
I={
'stasiun':f'<path d="M22 114 l14 -18 M106 114 l-14 -18 M30 108 h68" {S} fill="none"/><rect x="26" y="16" width="76" height="80" rx="18" fill="#e4572e" {S}/><rect x="36" y="30" width="56" height="28" rx="6" fill="#bfe8f0" {S}/><path d="M64 30 v28" {S}/><circle cx="44" cy="78" r="7" fill="#fff3b0" {S}/><circle cx="84" cy="78" r="7" fill="#fff3b0" {S}/>',
'listrik':f'<path d="M64 12 q38 2 38 38 q0 18 -16 32 l0 12 h-44 l0 -12 q-16 -14 -16 -32 q0 -36 38 -38z" fill="#ffd84d" {S}/><path d="M46 104 h36 M54 116 h20" {S}/><path d="M68 28 l-18 28 h14 l-6 22 l22 -30 h-14z" fill="#fff" {S}/>',
'air':f'<path d="M14 40 h48 q34 0 34 34 h-24 q0 -10 -10 -10 h-48z" fill="#9db4c0" {S}/><path d="M46 40 v-16 M26 22 h40" {S} stroke-width="9"/><path d="M84 86 q-16 22 0 30 q16 -8 0 -30z" fill="#4fb3e8" {S}/>',
'penjara':f'<rect x="16" y="16" width="96" height="96" rx="10" fill="#f3a34b" {S}/><circle cx="64" cy="66" r="26" fill="#e8ad78" {S}/><circle cx="55" cy="62" r="4" fill="{T}"/><circle cx="73" cy="62" r="4" fill="{T}"/><path d="M54 80 q10 -8 20 0" {S} fill="none" stroke-width="5"/><path d="M34 16 v96 M54 16 v96 M74 16 v96 M94 16 v96" stroke="#5b6770" stroke-width="7"/><rect x="16" y="16" width="96" height="96" rx="10" fill="none" {S}/>',
'masuk':f'<path d="M20 104 v-26 q2 -46 44 -48 q42 2 44 48 v26z" fill="#3c6fb4" {S}/><rect x="12" y="96" width="104" height="20" rx="8" fill="#27384a" {S}/><path d="M44 78 q0 -22 20 -24" {S} stroke="#fff" fill="none"/><path d="M64 18 v-10 M24 30 l-8 -8 M104 30 l8 -8" {S} stroke="#e4572e"/>',
'liburan':f'<circle cx="94" cy="32" r="16" fill="#ffd84d" {S}/><path d="M10 112 q54 -26 108 0z" fill="#f6dc9a" {S}/><path d="M58 104 q-6 -36 6 -62" {S} fill="none" stroke="#8a5a3c" stroke-width="11"/><path d="M64 42 q-32 -22 -46 8 q24 -10 46 -8z M64 42 q-20 -34 -42 -20 q26 0 42 20z M64 42 q34 -14 40 18 q-18 -18 -40 -18z M64 42 q6 -32 30 -22 q-18 4 -30 22z" fill="#3aa655" {S} stroke-width="5"/>',
'start':f'<path d="M12 64 l48 -44 v24 h54 v40 h-54 v24z" fill="#e4572e" {S}/>',
'proyek':f'<path d="M64 14 l50 92 h-100z" fill="#f08a24" {S}/><path d="M50 40 h28 M36 68 h56" stroke="#fff" stroke-width="12"/><path d="M64 14 l50 92 h-100z" fill="none" {S}/><rect x="6" y="100" width="116" height="16" rx="7" fill="#c9602a" {S}/>',
'brankas':f'<path d="M26 108 v10 M102 108 v10" {S} stroke-width="10"/><rect x="12" y="14" width="104" height="94" rx="12" fill="#5f8fa3" {S}/><rect x="26" y="28" width="76" height="66" rx="6" fill="#86b3c4" {S}/><circle cx="64" cy="61" r="19" fill="#f2c14e" {S}/><path d="M64 48 v26 M51 61 h26" {S} stroke-width="5"/>',
'jalanan':f'<path d="M40 12 h48 l32 104 h-112z" fill="#566270" {S}/><path d="M64 18 v18 M64 50 v20 M64 86 v24" stroke="#ffd84d" stroke-width="8"/><ellipse cx="88" cy="88" rx="17" ry="9" fill="#2a3138" {S} stroke-width="4"/>',
'pajak':f'<path d="M24 10 h62 l20 20 v88 h-82z" fill="#fffaf0" {S}/><path d="M86 10 v20 h20" fill="#e7dcc0" {S}/><path d="M38 40 h30 M38 56 h52" {S} stroke-width="5"/><circle cx="46" cy="80" r="8" fill="none" {S} stroke="#d93636"/><circle cx="82" cy="102" r="8" fill="none" {S} stroke="#d93636"/><path d="M86 74 l-44 34" {S} stroke="#d93636"/>',
'berkah':f'<path d="M46 38 q-36 26 -36 54 q0 26 28 26 h52 q28 0 28 -26 q0 -28 -36 -54z" fill="#d98a2b" {S}/><path d="M44 36 q-12 -14 -8 -24 q14 8 28 0 q14 8 28 0 q4 10 -8 24z" fill="#f0a94a" {S}/><path d="M42 38 h44" {S} stroke="#7c2322" stroke-width="9"/><circle cx="64" cy="80" r="23" fill="#f2c14e" {S}/><path d="M56 92 v-24 h9 q9 0 9 8 q0 8 -9 8 h-9 M65 84 l10 9" {S} fill="none" stroke-width="5"/>',
'rumah':f'<path d="M12 62 l52 -46 l52 46 v52 h-104z" fill="#3aa655" {S} stroke-width="9"/><path d="M8 64 l56 -50 l56 50" fill="none" {S} stroke-width="11"/><rect x="50" y="76" width="28" height="38" fill="#fffaf0" {S}/>',
'hotel':f'<rect x="18" y="12" width="92" height="104" rx="8" fill="#d93636" {S} stroke-width="9"/><path d="M38 36 h12 M78 36 h12 M38 60 h12 M78 60 h12" stroke="#fff3b0" stroke-width="13"/><rect x="50" y="84" width="28" height="32" fill="#fffaf0" {S}/>',
'koin':f'<circle cx="64" cy="64" r="50" fill="#f2c14e" {S}/><circle cx="64" cy="64" r="36" fill="none" stroke="#c98f1b" stroke-width="6"/><path d="M50 84 v-40 h14 q14 0 14 12 q0 12 -14 12 h-14 M64 68 l16 16" {S} fill="none" stroke-width="7"/>',
}
for k,v in I.items(): simpan('i_'+k,f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">{v}</svg>',128)
P={ # pion: bajaj, helm ojol, kopi, sandal, gerobak, kucing
0:f'<path d="M14 88 q-2 -58 40 -62 h30 q26 8 30 62z" fill="#2f6fd0" {S}/><path d="M30 58 q4 -22 24 -22 v22z M62 36 h20 q14 6 18 22 h-38z" fill="#dff3ff" {S}/><path d="M14 74 h100" {S} stroke="#f2c14e"/><circle cx="34" cy="96" r="14" fill="#3a3f45" {S}/><circle cx="94" cy="96" r="14" fill="#3a3f45" {S}/>',
1:f'<path d="M16 78 q-4 -62 50 -62 q50 2 46 62 q0 24 -24 24 h-48 q-24 0 -24 -24z" fill="#2fae4a" {S}/><path d="M34 60 q32 -14 78 0 v18 q-38 14 -78 4z" fill="#27384a" {S}/><path d="M48 64 q14 -5 26 -5" stroke="#bfe8f0" stroke-width="6" stroke-linecap="round"/>',
2:f'<path d="M26 44 h72 l-9 70 h-54z" fill="#fffaf0" {S}/><path d="M30 62 h64 l-4 30 h-56z" fill="#8a5a3c" {S}/><rect x="20" y="30" width="84" height="16" rx="7" fill="#d93636" {S}/><path d="M74 30 l10 -22 h14" {S} fill="none" stroke-width="8"/>',
3:f'<path d="M52 12 q30 0 28 40 q-2 14 0 32 q0 32 -24 34 q-24 -2 -22 -34 q2 -18 -4 -32 q-6 -40 22 -40z" fill="#f7a6c4" {S}/><path d="M55 34 q-22 14 -20 38 M55 34 q22 12 22 36" {S} stroke="#c2255c" stroke-width="10" fill="none"/><circle cx="55" cy="34" r="6" fill="{T}"/>',
4:f'<path d="M8 34 q56 -34 112 0z" fill="#f08a24" {S}/><path d="M22 34 v34 M106 34 v34" {S}/><rect x="14" y="64" width="100" height="34" rx="6" fill="#bfe8f0" {S}/><circle cx="50" cy="58" r="10" fill="#b98a63" {S} stroke-width="5"/><circle cx="72" cy="58" r="10" fill="#b98a63" {S} stroke-width="5"/><circle cx="36" cy="106" r="12" fill="#3a3f45" {S}/><circle cx="92" cy="106" r="12" fill="#3a3f45" {S}/>',
5:f'<path d="M20 58 l0 -44 l26 18 h36 l26 -18 v44 q6 50 -44 54 q-50 -4 -44 -54z" fill="#f59a3c" {S}/><path d="M56 32 v14 M72 32 v14" {S} stroke="#b8601a"/><circle cx="46" cy="66" r="7" fill="{T}"/><circle cx="82" cy="66" r="7" fill="{T}"/><path d="M58 80 h12 l-6 7z" fill="#e0716a" {S} stroke-width="4"/><path d="M64 88 q-8 10 -16 3 M64 88 q8 10 16 3 M12 78 h20 M96 78 h20" {S} fill="none" stroke-width="4"/>'}
for k,v in P.items(): simpan(f'pion_{k}',f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">{v}</svg>',128)
