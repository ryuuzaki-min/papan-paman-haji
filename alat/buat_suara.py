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
# --- musik permainan
A1=[(79,.5),(81,.5),(84,1),(81,.5),(79,.5),(76,1),(74,.5),(76,.5),(79,1),(76,2),(72,.5),(74,.5),(76,1),(79,.5),(81,.5),(79,1),(76,.5),(74,.5),(72,1),(74,2)]
A2=[(79,.5),(81,.5),(84,1),(86,.5),(84,.5),(81,1),(79,.5),(81,.5),(84,1),(79,2),(76,.5),(79,.5),(81,1),(79,.5),(76,.5),(74,1),(72,1),(74,.5),(76,.5),(72,2)]
B1=[(69,.5),(72,.5),(76,.5),(72,.5),(69,1),(_,1),(67,.5),(71,.5),(74,.5),(71,.5),(67,1),(_,1),(65,.5),(69,.5),(72,.5),(69,.5),(77,.5),(76,.5),(72,1),(74,.5),(71,.5),(67,.5),(71,.5),(74,1),(_,1)]
gm=['C','Am','F','G','C','Am','G','C']
tulis('musik_main',lagu(112,gm+gm+['Am','Em','F','G']*2+gm,[(0,'g',A1),(16,'g',A2),(32,'s',[(m-0 if m else 0,d) for m,d in A1]),(48,'s',A2),(64,'g',[(m+12 if m else 0,d) for m,d in B1]),(80,'s',[(m+12 if m else 0,d) for m,d in B1]),(96,'s',A1),(96,'g',A1),(112,'s',A2),(112,'g',A2)],'koplo'),'2')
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
