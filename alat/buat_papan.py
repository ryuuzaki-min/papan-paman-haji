#!/usr/bin/env python3
"""Gambar pilihan papan: siluet pulau (Natural Earth, domain publik, lewat paket npm world-atlas) dan lambang kota.
python3 alat/buat_papan.py <countries-10m.json>"""
import json, sys, os, cairosvg
A = os.path.join(os.path.dirname(__file__), '..', 'aset', 'gambar')
T, K, E, KG = '#2a1a12', '#fdf3dc', '#f2b632', '#e9d3a0'
d = json.load(open(sys.argv[1])); sx, sy = d['transform']['scale']; tx, ty = d['transform']['translate']
arcs = []
for a in d['arcs']:
    x = y = 0; o = []
    for p in a: x += p[0]; y += p[1]; o.append((x * sx + tx, y * sy + ty))
    arcs.append(o)
def cincin(r):
    o = []
    for i in r:
        a = arcs[i] if i >= 0 else arcs[~i][::-1]; o += a[1:] if o else a
    return o
g = [x for x in d['objects']['countries']['geometries'] if x.get('id') == '360'][0]
poli = [cincin(p[0]) for p in g['arcs']]
def luas(r): return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(r, r[1:] + r[:1]))) / 2
def pusat(r): return sum(p[0] for p in r) / len(r), sum(p[1] for p in r) / len(r)
def pulau(r):
    x, y = pusat(r)
    if y < -5.6 and 105 < x < 114.6: return 'jawa'
    if y < -7.9 and 114.6 <= x < 125.2: return 'balinusra'
    if x < 108.6: return 'sumatera'
    if x < 118.7 and y > -4.7: return 'kalimantan'
    if x < 125.8 and y > -7.5 and not (x > 124.3 and -2.7 < y < -1.4): return 'sulawesi'
    return 'malukupapua'
kel = {}
for r in poli: kel.setdefault(pulau(r), []).append(r)
def jalur(rs, W, H, t, kecil):
    xs = [p[0] for r in rs for p in r]; ys = [p[1] for r in rs for p in r]
    s = min((W - 2 * t) / (max(xs) - min(xs)), (H - 2 * t) / (max(ys) - min(ys)))
    ox = (W - s * (max(xs) - min(xs))) / 2 - s * min(xs); oy = (H - s * (max(ys) - min(ys))) / 2 + s * max(ys)
    o = {}
    for n, r in enumerate(rs):
        if luas(r) * s * s < kecil: continue
        q = []
        for p in r:
            z = (p[0] * s + ox, oy - p[1] * s)
            if not q or abs(z[0] - q[-1][0]) + abs(z[1] - q[-1][1]) > 4: q.append(z)
        if len(q) > 2: o[n] = 'M' + 'L'.join('%.1f %.1f' % z for z in q) + 'Z'
    return o
def tulis(n, W, H, isi):
    cairosvg.svg2png(bytestring=('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">%s</svg>' % (W, H, W, H, isi)).encode(), write_to=A + '/papan_%s.png' % n)
def lapis(p, w, warna, turun=9):  # garis di belakang isi, supaya pulau kecil tetap terlihat
    g = '<path d="%s" transform="translate(0 %d)" fill="%s" stroke="%s" stroke-width="%d" stroke-linejoin="round"/>'
    return g % (p, turun, T, T, w * 2) + g % (p, 0, T, T, w * 2) + '<path d="%s" fill="%s" stroke="%s" stroke-width="2" stroke-linejoin="round"/>' % (p, warna, warna)
for n, rs in kel.items():
    big = max(luas(r) for r in rs)
    rs = [r for r in rs if luas(r) > big * (.006 if n in ('sumatera', 'sulawesi', 'jawa') else .0012)]
    p = ''.join(jalur(rs, 600, 420, 26, 10).values()); tulis(n, 600, 420, lapis(p, 7, K))
W = {'sumatera': '#f08a24', 'jawa': '#e0453a', 'kalimantan': '#5fc27e', 'sulawesi': '#c084e8', 'balinusra': '#f2b632', 'malukupapua': '#5bb8ee'}
semua = [r for r in poli if luas(r) > .02]; j = jalur(semua, 1000, 420, 24, 10)
bay = ''.join(j.values())
tulis('nusantara', 1000, 420, lapis(bay, 5, K, 7) + ''.join('<path d="%s" fill="%s"/>' % (q, W[pulau(semua[n])]) for n, q in j.items()))
def kota(n, isi): tulis(n, 420, 420, '<g stroke="%s" stroke-width="9" stroke-linejoin="round" stroke-linecap="round" fill="%s">%s</g>' % (T, K, isi))
kota('jakarta', '''<path d="M40 392h340v-20H40z" fill="#5fc27e"/><path d="M150 372h120v-34H150z" fill="%s"/>
<path d="M92 268h236l-34 44c-12 16-26 26-44 26h-80c-18 0-32-10-44-26z"/><path d="M92 268h236v-18H92z" fill="%s"/>
<path d="M186 250 200 92h20l14 158z"/><path d="M210 92v158" stroke-width="5"/><path d="M178 92h64v-16h-64z" fill="%s"/>
<path d="M210 18c26 22 30 40 18 58h-36c-12-18-4-28 4-34 4 6 8 6 14-24z" fill="%s"/>''' % (KG, KG, KG, E))
kota('bandung', '''<path d="M30 392h360v-20H30z" fill="#5fc27e"/><path d="M52 372h316V270H52z"/><path d="M36 270h348l-34-44H70z" fill="#c4683f"/>
<path d="M150 372h120V196H150z"/><path d="M132 196h156l-26-36H158z" fill="#c4683f"/><path d="M172 160h76v-28h-76z"/><path d="M156 132h108l-26-30h-56z" fill="#c4683f"/>
<path d="M210 102V18" stroke-width="9"/><g fill="%s" stroke-width="6"><circle cx="210" cy="88" r="9"/><circle cx="210" cy="68" r="9"/><circle cx="210" cy="48" r="9"/></g>
<path d="M186 372v-62a24 24 0 0 1 48 0v62z" fill="#8a4b1f"/><g fill="#8fd0ea" stroke-width="6"><path d="M80 344v-40h22v40zM116 344v-40h22v40zM282 344v-40h22v40zM318 344v-40h22v40zM176 240v-26h18v26zM226 240v-26h18v26z"/></g>''' % E)
kota('banjar', '''<path d="M20 330c30-22 60-22 95 0s65 22 95 0 65-22 95 0 65 22 95 0v66H20z" fill="#5bb8ee"/>
<path d="M210 60c70 0 118 34 126 74H84c8-40 56-74 126-74z" fill="%s"/><path d="M210 60c-20 20-34 46-36 74M210 60c20 20 34 46 36 74" fill="none" stroke-width="6"/>
<path d="M210 134v120" stroke-width="12"/><g stroke-width="7"><circle cx="120" cy="244" r="24" fill="#f08a24"/><circle cx="166" cy="240" r="24" fill="#5fc27e"/><circle cx="256" cy="240" r="24" fill="%s"/><circle cx="302" cy="244" r="24" fill="#e0453a"/></g>
<path d="M22 238c36 22 72 28 188 28s152-6 188-28c-14 62-60 88-110 88H132c-50 0-96-26-110-88z" fill="#8a4b1f"/><path d="M70 286c40 10 90 12 140 12s100-2 140-12" fill="none" stroke-width="6"/>''' % (E, E))
kota('solo', '''<path d="M210 16c20 60 128 120 128 232 0 60-30 96-68 116H150c-38-20-68-56-68-116C82 136 190 76 210 16z" fill="%s"/>
<path d="M210 74c14 44 88 92 88 172 0 42-18 68-42 82h-92c-24-14-42-40-42-82 0-80 74-128 88-172z" fill="#c4683f" stroke-width="6"/>
<path d="M210 270V120M210 160l-34 26M210 160l34 26M210 204l-50 34M210 204l50 34" fill="none" stroke="%s" stroke-width="9"/>
<path d="M160 328v-40h100v40z" stroke-width="7"/><path d="M146 288h128l-28-30h-72z" fill="%s" stroke-width="7"/><path d="M196 328v-24h28v24z" fill="#8a4b1f" stroke-width="6"/>
<path d="M126 364h168v18H126z" fill="#8a4b1f"/><path d="M210 382v24" stroke-width="12"/>''' % (E, K, E))
