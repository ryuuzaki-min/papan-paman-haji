"""Musik latar dan efek suara asli (sintesis, tanpa sampel pihak lain)."""
import numpy as np, subprocess, os, sys
SR=44100; A=os.path.join(os.path.dirname(__file__),'..','aset','suara'); os.makedirs(A,exist_ok=True)
R=np.random.default_rng(7)
f=lambda m:440*2**((m-69)/12)
def t_(d): return np.arange(int(d*SR))/SR
def petik(m,d,terang=.5):           # senar cak/cuk (Karplus-Strong lewat aditif)
    t=t_(d);o=0
    for k in range(1,9): o=o+np.sin(2*np.pi*f(m)*k*(1+.0004*k*k)*t)*np.exp(-t*(3+k*2.2))*terang**(k-1)*np.sin(np.pi*k*.21)
    return o*np.minimum(1,t/.002)*.9
def saron(m,d):
    t=t_(d);return sum(a*np.sin(2*np.pi*f(m)*r*t)*np.exp(-t*q) for r,a,q in((1,1,3.2),(2.76,.35,6),(5.4,.18,11),(1.004,.5,3)))*np.minimum(1,t/.001)*.5
def suling(m,d):
    t=t_(d);v=1+.006*np.sin(2*np.pi*5.4*t)*np.minimum(1,t/.25)
    ph=2*np.pi*np.cumsum(f(m)*v)/SR
    n=np.convolve(R.normal(size=len(t)),np.ones(9)/9,'same')*.05
    e=np.minimum(1,t/.05)*np.minimum(1,(d-t)/.07).clip(0)
    return (np.sin(ph)+.22*np.sin(2*ph)+.07*np.sin(3*ph)+n)*e*.55
def bas(m,d):
    t=t_(d);return np.tanh(1.5*(np.sin(2*np.pi*f(m)*t)+.35*np.sin(4*np.pi*f(m)*t)*np.exp(-t*7)))*np.minimum(1,t/.006)*np.minimum(1,(d-t)/.03).clip(0)*np.exp(-t*1.6)*.7
def dung(p0=150,p1=72,d=.28):
    t=t_(d);fr=p1+(p0-p1)*np.exp(-t*26);return np.sin(2*np.pi*np.cumsum(fr)/SR)*np.exp(-t*11)
def tak(d=.1):
    t=t_(d);return (R.normal(size=len(t))*.5*np.exp(-t*70)+np.sin(2*np.pi*(430+240*np.exp(-t*60))*t)*np.exp(-t*34)*.8)
def cik(d=.06):
    t=t_(d);n=R.normal(size=len(t));return np.diff(n,prepend=0)*np.exp(-t*75)*.32
def campur(p,bar,bpm):
    L=int(bar*4*60/bpm*SR);b=np.zeros((L,2))
    for tm,s,g,pan in p:
        i=int(tm*60/bpm*SR);k=(np.arange(len(s))+i)%L
        np.add.at(b[:,0],k,s*g*(1-max(0,pan)));np.add.at(b[:,1],k,s*g*(1+min(0,pan)))
    e=b.copy()                       # gema pendek melingkar supaya loop mulus
    for ms,g in((97,.22),(173,.15),(271,.10)): e+=np.roll(b[:,::-1],int(ms*SR/1000),0)*g
    return np.tanh(e/np.abs(e).max()*1.35)*.82
def tulis(nama,x,q='3'):
    x=np.asarray(x); x=x if x.ndim==2 else np.stack([x,x],1)
    ch=2 if nama.startswith('musik') else 1
    subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-ac',str(ch),'-c:a','libvorbis','-q:a',q,f'{A}/{nama}.ogg'],input=x.astype('<f4').tobytes(),check=True)
C={'C':(48,(60,64,67)),'Am':(45,(60,64,69)),'F':(41,(60,65,69)),'G':(43,(59,62,67)),'Dm':(50,(62,65,69)),'Em':(40,(59,64,67))}
def lagu(bpm,akor,melodi,gaya):
    p=[]
    for b,c in enumerate(akor):
        r,tr=C[c];o=b*4
        if gaya=='koplo':
            for x,m in((0,r),(1.5,r+7),(2,r),(3,r+7),(3.5,r+4 if c not in('Am','Dm','Em') else r+3)): p.append((o+x,bas(m-0,.5),.62,0))
            for x in(0,.75,1.5,2,2.75,3.5): p.append((o+x,dung(),.62,.1))
            for x in(.5,1,1.75,2.5,3,3.25,3.75): p.append((o+x,tak(),.30,-.2))
            for x in np.arange(0,4,.5): p.append((o+x,cik(),.5 if x%1 else .25,.35))
            for k,x in enumerate(np.arange(.5,4,1)): 
                for m in tr: p.append((o+x,petik(m+12,.35),.15,-.4))
        else:
            for x,m in((0,r),(2,r+7)): p.append((o+x,bas(m,.95),.55,0))
            for k,x in enumerate(np.arange(0,4,.5)): p.append((o+x,petik(tr[k%3]+12,.6),.30,-.45 if k%2 else .45))
            for x in np.arange(.25,4,.5): p.append((o+x,petik(tr[2]+12,.25),.12,.5))
            for x in(1,3): p.append((o+x,dung(120,80,.2),.32,0))
    for o,ins,seq in melodi:
        x=o
        for m,d in seq:
            if m: 
                s=(suling(m,d*60/bpm*.96) if ins=='s' else saron(m,1.3) if ins=='g' else petik(m,1.0,.7))
                p.append((x,s,{'s':.40,'g':.40,'p':.6}[ins],{'s':.12,'g':-.25,'p':.2}[ins]))
            x+=d
    return campur(p,len(akor),bpm)
_=0
# --- musik permainan, satu per kota (gubahan asli, warna bunyinya saja yang meniru)
def bilah(m,d):                      # gambang: bilah kayu, pendek dan renyah
    t=t_(d);return sum(a*np.sin(2*np.pi*f(m)*r*t)*np.exp(-t*q) for r,a,q in((1,1,9),(3.9,.3,22),(9.2,.08,40)))*np.minimum(1,t/.001)*.7
def pencon(m,d):                     # bonang/kromong: pencon logam
    t=t_(d);return sum(a*np.sin(2*np.pi*f(m)*r*t)*np.exp(-t*q) for r,a,q in((1,1,2.6),(1.5,.25,5),(2.01,.3,4),(3.02,.12,8)))*np.minimum(1,t/.004)*.5
def gesek(m,d):                      # tehyan/biola
    t=t_(d);v=1+.012*np.sin(2*np.pi*6*t)*np.minimum(1,t/.2);ph=2*np.pi*np.cumsum(f(m)*v)/SR
    e=np.minimum(1,t/.08)*np.minimum(1,(d-t)/.09).clip(0)
    return sum(np.sin(k*ph)/k**1.3 for k in range(1,9))*e*.36
def angklung(m,d):                   # tabung bambu digetarkan
    t=t_(d);g=.55+.45*np.abs(np.sin(2*np.pi*7.5*t))**3
    s=np.sin(2*np.pi*f(m)*t)+.5*np.sin(2*np.pi*f(m+12)*t)+.12*np.sin(2*np.pi*f(m)*3.1*t)
    return s*g*np.minimum(1,t/.03)*np.minimum(1,(d-t)/.12).clip(0)*.4
def gong(m,d=3.5):
    t=t_(d);return sum(a*np.sin(2*np.pi*f(m)*r*t)*np.exp(-t*q) for r,a,q in((1,1,.8),(1.008,.8,.8),(2.0,.3,1.6),(2.8,.15,3)))*np.minimum(1,t/.02)*np.minimum(1,(d-t)/.3).clip(0)*.45
ALAT={'bilah':(bilah,.45,-.35),'pencon':(pencon,.40,.3),'gesek':(gesek,.34,.1),'angklung':(angklung,.38,-.2),'suling':(suling,.40,.12),'saron':(saron,.38,-.25),'petik':(lambda m,d:petik(m,max(d,.5),.75),.55,.25),'gong':(gong,.55,0)}
def jalur(p,alat,seq,bpm,mulai=0,oktaf=0,keras=1.0):
    fn,g,pan=ALAT[alat];x=mulai
    for m,d in seq:
        if m: p.append((x,fn(m+oktaf,max(.18,d*60/bpm*(1.0 if alat in('gesek','suling','angklung') else 2.2))),g*keras,pan))
        x+=d
def urai(teks,skala):                # "1 3 5:2 . 6:.5" -> (nada,ketuk)
    o=[]
    for w in teks.split():
        n,_,d=w.partition(':');d=float(d or 1)
        o.append((0 if n=='.' else skala[int(n)],d))
    return o
def kota(nama,bpm,skala,A,B,susun):
    A,B=urai(A,skala),urai(B,skala)
    for x in(A,B): assert abs(sum(d for _,d in x)-32)<1e-6,(nama,sum(d for _,d in x))
    p=[]
    for blok,(lag,mel,iring) in enumerate(susun):
        o=blok*32;seq=A if lag=='A' else B
        for alat,oktaf in mel: jalur(p,alat,seq,bpm,o,oktaf)
        iring(p,o,seq,bpm)
    tulis('musik_'+nama,campur(p,len(susun)*8,bpm),'2')
def nada_pada(seq,k):
    x=0
    for m,d in seq:
        if x<=k<x+d and m: return m
        x+=d
    return 0
# Jakarta: gaya gambang kromong, pentatonik riang, gambang mengisi rapat, kromong di ketukan lemah
def ir_jkt(p,o,seq,bpm):
    S=[60,62,64,67,69,72,74,76]
    for k in range(32):
        m=nada_pada(seq,k) or 72;i=min(range(8),key=lambda j:abs(S[j]-(m-12)))
        jalur(p,'bilah',[(S[i],.5),(S[(i+2)%8],.25),(S[(i+1)%8],.25)],bpm,o+k,0,.55)
        jalur(p,'pencon',[(S[(i+4)%8],1)],bpm,o+k+.5,0,.32)
        p.append((o+k,dung(160,75),.5 if k%2==0 else .3,.1));p.append((o+k+.5,tak(),.24,-.2));
        if k%4==3: p.append((o+k+.75,tak(),.3,-.2))
        p.append((o+k+.5,cik(),.4,.35))
        if k%4==0: p.append((o+k,bas(36 if k%8<4 else 43,.6),.45,0))
    jalur(p,'gong',[(36,8)]*4,bpm,o,0,.8)
kota('jakarta',116,[60,62,64,67,69,72,74,76,79,81,84],
 "5 6 7:.5 6:.5 5 3 5 6:2 8 7:.5 6:.5 5 3 4:.5 5:.5 3 5:2 7 8 9:.5 8:.5 7 6 5 7:2 5:.5 6:.5 7 6:.5 5:.5 3 4 3 5:2",
 "10 9:.5 8:.5 9 7 8 7:.5 6:.5 7:2 9 8:.5 7:.5 8 6 7 6:.5 5:.5 6:2 8 7:.5 6:.5 7 5 6 5:.5 4:.5 5:2 3 4 5 6 7 6 5:2",
 [('A',[('pencon',0)],ir_jkt),('A',[('gesek',0)],ir_jkt),('B',[('gesek',0),('bilah',0)],ir_jkt),('A',[('suling',0),('pencon',0)],ir_jkt)])
# Bandung: angklung dan suling, tangga nada degung (mi na ti la da), santai dan sejuk
def ir_bdg(p,o,seq,bpm):
    pola=[64,71,72,76,72,71,65,71]
    for k in range(32):
        jalur(p,'petik',[(pola[(2*k)%8],.5),(pola[(2*k+1)%8],.5)],bpm,o+k,-12,.45)
        if k%2==0: p.append((o+k,dung(125,80,.22),.35,.05))
        if k%4==3: p.append((o+k+.5,tak(),.2,-.3))
        if k%8==0: jalur(p,'angklung',[(52 if k%16==0 else 53,4)],bpm,o+k,0,.55)
    jalur(p,'gong',[(40,16)]*2,bpm,o,0,.75)
kota('bandung',92,[64,65,69,71,72,76,77,81,83,84,88],
 "5:2 4 3 5:2 3 2 3 4 5 4 3:4 2 3 4 5 6:2 5 4 3:2 2 1 0:4",
 "7 8 9:2 8 7 5:2 6 7 8 6 5:4 7 6 5 4 3 4 5:2 4 3 2 1 0:4",
 [('A',[('angklung',0)],ir_bdg),('A',[('suling',0)],ir_bdg),('B',[('angklung',0)],ir_bdg),('A',[('suling',0),('angklung',-12)],ir_bdg)])
# Banjar Raya: panting (petikan), biola, babun; rentak japin Melayu
def ir_bjr(p,o,seq,bpm):
    akor=[(45,(57,60,64)),(45,(57,60,64)),(50,(57,62,65)),(45,(57,60,64)),(40,(56,59,64)),(45,(57,60,64)),(40,(56,59,64)),(45,(57,60,64))]
    for bar,(r,tr) in enumerate(akor):
        b=o+bar*4
        for x,i in((0,0),(.75,1),(1.5,2),(2,1),(2.5,2),(3,0),(3.5,1)): p.append((b+x,petik(tr[i],.45,.7),.38,-.4))
        for x,m in((0,r),(1.5,r+7),(2,r),(3,r+7)): p.append((b+x,bas(m,.4),.42,0))
        for x in(0,1.5,2): p.append((b+x,dung(170,90),.55,.1))
        for x in(.75,1,2.75,3,3.5): p.append((b+x,tak(),.28,-.2))
    jalur(p,'gong',[(33,8)]*4,bpm,o,0,.7)
kota('banjar',104,[64,68,69,71,72,74,76,77,79,81,83],
 "2:.75 3:.25 4 6 4 3:.5 4:.5 3 2:2 5:.75 6:.25 7 6 5 6:2 4:2 3 4:.5 3:.5 1 3 0:2 4 3:.5 2:.5 1 3 2:6",
 "9 8:.5 7:.5 6 7 6:2 4 6 5 7 9 7 6:4 3:.75 4:.25 5 3 1 4:2 3 2 1 3 4 3 2:4",
 [('A',[('petik',0)],ir_bjr),('A',[('gesek',0),('petik',0)],ir_bjr),('B',[('gesek',0)],ir_bjr),('A',[('suling',0),('petik',0)],ir_bjr)])
# Solo: langgam keroncong orisinal (cak, cuk, bas cello, suling, biola), lincah
_=0
S1=[(79,1.5),(76,.5),(79,.5),(81,.5),(83,1),(84,2),(83,.5),(81,.5),(79,1),(81,1.5),(77,.5),(81,.5),(84,.5),(83,1),(79,3),(_,1),
    (76,.5),(79,.5),(84,1),(86,.5),(84,.5),(83,1),(81,1.5),(79,.5),(77,1),(76,1),(74,.5),(76,.5),(77,.5),(79,.5),(83,1),(81,1),(84,3),(_,1)]
S2=[(81,.5),(84,.5),(88,1.5),(86,.5),(84,1),(83,.5),(84,.5),(86,1),(83,1),(79,1),(81,.5),(83,.5),(84,1),(86,.5),(84,.5),(81,1),(79,3),(_,1),
    (77,.5),(81,.5),(86,1.5),(84,.5),(81,1),(79,.5),(81,.5),(84,1),(79,1),(76,1),(74,.5),(76,.5),(77,1),(79,.5),(83,.5),(86,1),(84,3),(_,1)]
for m in(S1,S2): assert sum(d for n,d in m)==32
R1=['C','C','F','G','C','F','G','C']; R2=['Am','G','F','G','Dm','C','G','C']
tulis('musik_solo',lagu(112,R1+R1+R2+R1,[(0,'s',S1),(8,'g',[(n-12 if n else 0,d) for n,d in S1]),(16,'s',S2),(24,'s',S1),(24,'g',[(n-12 if n else 0,d) for n,d in S1])],'keroncong'),'2')
# Sumatera: japin Melayu orisinal
kota('sumatera',112,[64,68,69,71,72,74,76,77,79,81,83],
 "4 5:.5 4:.5 3 2 3:.5 4:.5 6:2 7 6:.5 5:.5 4 6 5:2 3:.5 4:.5 5 4 3 2:2 1 3 4:.5 3:.5 1 2:2 3 4 5 4:2 2:2",
 "8 9:.5 8:.5 7 6 7:.5 8:.5 6:2 9 8:.5 7:.5 6 7 6:2 5:.5 6:.5 7 6 4 5:2 3 4 6:.5 4:.5 3 2:2 3 4 6 4:2 2:2",
 [('A',[('petik',0)],ir_bjr),('A',[('suling',0),('petik',0)],ir_bjr),('B',[('gesek',0)],ir_bjr),('A',[('gesek',0),('petik',0)],ir_bjr)])
# Mode pulau: semua melodi orisinal, iringan memakai warna alat setempat
def pas(t):                         # nada terakhir mengisi sisa sampai 32 ketuk
    n=[float(x.split(':')[1]) if ':' in x else 1 for x in t.split()];s=32-sum(n[:-1]);assert s>0,s
    a,z=t.rsplit(' ',1);return a+' %s:%g'%(z.split(':')[0],s)
def iring(alat,pola,akar,tabuh,gongan=16,naik=0,keras=.4):
    def g(p,o,seq,bpm):
        for k in range(32):
            for i in range(2): jalur(p,alat,[(pola[(2*k+i)%len(pola)],.5)],bpm,o+k+i*.5,naik,keras)
            if k%2==0: p.append((o+k,bas(akar[(k//4)%len(akar)],.8),.45,0))
        for b in range(8):
            for x in tabuh[0]: p.append((o+b*4+x,dung(165,80),.5,.1))
            for x in tabuh[1]: p.append((o+b*4+x,tak(),.26,-.2))
        for x in range(0,32,gongan): jalur(p,'gong',[(akar[0],4)],bpm,o+x,0,.6)
    return g
def pulau(nama,bpm,skala,A,B,ir,a1,a2,a3): kota(nama,bpm,skala,pas(A),pas(B),[('A',[(a1,0)],ir),('A',[(a2,0),(a1,0)],ir),('B',[(a2,0)],ir),('A',[(a3,0),(a1,0)],ir)])
# Jawa: slendro lincah gaya lancaran
pulau('jawa',116,[62,64.4,66.8,69.2,71.6,74,76.4,78.8,81.2,83.6,86],
 "3 5 3 2 3:.5 5:.5 6 5:2 6 7 6 5 3 2 3:2 5 6 5 3 2 3:.5 2:.5 1:2 2 3 5 3 2 1 0",
 "7 8 7 6 7:.5 6:.5 5 6:2 8 7 6 5 6 7 5:2 6 5 3 5 6:.5 5:.5 3 2:2 3 5 3 2 1 2 0",
 iring('pencon',[62,69.2,74,69.2,64.4,71.6,76.4,71.6],[38,45,38,43],([0,1.5,2],[1,2.5,3,3.5])),'saron','gesek','suling')
# Kalimantan: petikan ala sape, pentatonik mayor
pulau('kalimantan',100,[62,64,66,69,71,74,76,78,81,83,86],
 "5 4:.5 5:.5 7 5 4 3 2:2 3 4:.5 3:.5 5 4 3 2 0:2 2 3 4 5 7 6:.5 5:.5 4:2 5 4 3 2 1 2 0",
 "8 7:.5 8:.5 9 8 7 5 7:2 6 7:.5 6:.5 5 4 5 6 5:2 7 5 4 3 4 5:.5 4:.5 2:2 3 4 5 3 2 1 0",
 iring('petik',[62,69,74,69,66,69,71,69],[38,38,43,45],([0,2],[1.5,3.5])),'petik','suling','gesek')
# Sulawesi: kolintang, riang, diatonis
pulau('sulawesi',120,[60,62,64,65,67,69,71,72,74,76,77,79,81],
 "4:.5 5:.5 7 9 8:.5 7:.5 8 6 4:2 8:.5 9:.5 10 8 6 9:.5 8:.5 7:3 9 9:.5 8:.5 7 5 8 8:.5 7:.5 6 4 7 6 5 8 7",
 "9:.5 10:.5 11 9 7 10:.5 9:.5 8:3 8:.5 9:.5 10 8 6 9:.5 8:.5 7:3 5 7 9 7 6 8 10 8 9 8 6 7",
 iring('bilah',[60,67,72,76,59,67,71,74],[36,36,43,43],([0,1.5,2.5],[1,3])),'bilah','suling','petik')
# Bali-Nusa Tenggara: pelog selisir, imbal cepat
pulau('balinusra',126,[61,62,64,68,69,73,74,76,80,81,85],
 "5:.5 6:.5 5 4 3 5:.5 4:.5 3 2:2 3 4 5 6:.5 5:.5 4 3 5:2 7 6 5 4 5:.5 6:.5 5 3:2 4 3 2 1 2 3 0",
 "8 7:.5 8:.5 9 8 7 6 5:2 6 7 8 7:.5 6:.5 5 4 3:2 5 6 7 5 4 5:.5 4:.5 3:2 2 3 4 2 1 2 0",
 iring('saron',[73,76,73,74,80,76,74,73],[37,37,40,44],([0,.75,2],[1,1.75,3,3.75]),8,0,.3),'saron','petik','suling')
# Maluku-Papua: tifa dan suling, mayor ceria
pulau('malukupapua',112,[60,62,64,65,67,69,71,72,74,76,77,79,81],
 "4 7:.5 7:.5 9 7 8:.5 7:.5 5 4:2 5 7 5 4 2 4 1:2 4 7:.5 7:.5 9 11 10:.5 9:.5 8 5:2 8 7:.5 6:.5 5 6 8 6 7",
 "11 11:.5 9:.5 7 9 10 8 5:2 8 8:.5 9:.5 10 8 9:.5 8:.5 7 9:2 11 9 7 5 10 9 8:2 6 8 6 4 5 6 7",
 iring('petik',[60,64,67,64,65,69,67,62],[36,41,43,36],([0,.5,1.5,2,3],[1,2.5,3.5])),'suling','petik','bilah')
# Nusantara: semua warna alat bergantian, mars santai
pulau('nusantara',114,[60,62,64,65,67,69,71,72,74,76,77,79,81],
 "4:1.5 4:.5 7 9 8:.5 7:.5 5 4:2 5 7 8 10 9:3 7 11 10:.5 9:.5 8 7 5 8 7:2 5 4 6 8 7:4",
 "9:1.5 10:.5 11 9 10:.5 9:.5 8 7:2 8 10 12 10 11:3 9 8 9:.5 8:.5 7 5 4 5 7:2 9 8 6 5 7",
 iring('angklung',[60,64,67,72,67,64,62,67],[36,41,43,36],([0,1.5,2],[1,3,3.5]),16,0,.28),'angklung','suling','bilah')
# --- musik menu
M1=[(76,1.5),(79,.5),(81,1),(79,1),(76,3),(_,1),(74,1.5),(76,.5),(79,1),(76,1),(74,3),(_,1)]
M2=[(76,1.5),(79,.5),(84,1),(81,1),(79,3),(_,1),(77,1),(76,1),(74,1),(71,1),(72,3),(_,1)]
tulis('musik_menu',lagu(88,['C','Am','Dm','G','C','F','G','C']*2,[(0,'s',M1),(16,'s',M2),(32,'p',M1),(32,'g',[(m-12 if m else 0,d) for m,d in M1]),(48,'s',M2)],'keroncong'),'2')
# --- efek
def rangkai(*xs):
    L=max(int(o*SR)+len(s) for o,s,_g in xs);b=np.zeros(L)
    for o,s,g in xs: b[int(o*SR):int(o*SR)+len(s)]+=s*g
    return b/np.abs(b).max()*.8
def kletak(p): 
    t=t_(.07);return (np.sin(2*np.pi*p*t)+.5*R.normal(size=len(t)))*np.exp(-t*70)
tulis('dadu',rangkai(*[(o,kletak(p),g) for o,p,g in((0,900,1),(.07,1200,.7),(.15,800,.9),(.25,1050,.6),(.37,760,.8),(.5,980,.5),(.58,700,.35))]))
tulis('langkah',rangkai((0,petik(79,.12),1)))
tulis('ketuk',rangkai((0,kletak(1500),.6)))
tulis('koin',rangkai((0,saron(88,.5),1),(.08,saron(93,.7),1)))
tulis('bayar',rangkai((0,saron(81,.4),1),(.1,saron(74,.6),1)))
tulis('kartu',rangkai((0,R.normal(size=int(.13*SR))*np.hanning(int(.13*SR)),.5),(.12,petik(84,.3),.8)))
tulis('beli',rangkai((0,saron(72,.5),1),(.1,saron(76,.5),1),(.2,saron(79,.9),1.1),(.2,dung(),.5)))
tulis('bangun',rangkai((0,tak(),1),(.14,tak(),1),(.3,dung(180,90),1)))
tulis('penjara',rangkai((0,saron(50,1.1),1),(.02,kletak(300),1),(.22,saron(49,1.2),1)))
tulis('sial',rangkai((0,suling(67,.22),1),(.2,suling(66,.22),1),(.4,suling(65,.22),1),(.6,suling(64,.7),1)))
tulis('untung',rangkai(*[(i*.085,saron(m,.7),1) for i,m in enumerate((72,76,79,84,88))]))
tulis('putar',rangkai((0,kletak(1900),1)))
tulis('menang',rangkai(*[(o,x(m,d),1) for o,x,m,d in((0,saron,72,.6),(.15,saron,76,.6),(.3,saron,79,.6),(.45,saron,84,1.4),(.45,suling,84,.35),(.8,suling,81,.2),(1,suling,84,.2),(1.2,suling,88,1.1),(1.2,saron,88,1.4),(1.2,saron,72,1.4))],(.45,dung(),1),(1.2,dung(),1)))
tulis('bangkrut',rangkai(*[(i*.2,saron(m,1),1) for i,m in enumerate((67,64,60,55,48))],(.8,dung(100,45,.6),1.2)))
