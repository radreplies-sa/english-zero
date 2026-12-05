import json,re,random,collections
from wordfreq import zipf_frequency
random.seed(7)
D='/home/sandbox/eng/data/'
units=json.load(open(D+'units_raw.json'))
val=json.load(open(D+'vocab_validated.json'))
pairs=json.load(open(D+'pairs.json'))
import sys; sys.path.insert(0,'/home/sandbox/eng')
from extra3 import X as EXTRA
seenw=set()
for u in units:
    for l in u['v'].split('\n'): seenw.add(l.split('|')[0].lower())
for u in EXTRA:
    keep=[]
    for l in u['v'].split('\n'):
        w=l.split('|')[0].lower()
        if w in seenw: continue
        seenw.add(w); keep.append(l)
    u['v']='\n'.join(keep); units.append(u)
hand=set()
for u in units:
    for l in u['v'].split('\n'):
        hand.add(l.split('|')[0].lower())
# clean validated list
vs={v['en'] for v in val}
clean=[]
for v in val:
    w=v['en']
    if w in hand: continue
    if w.endswith('s') and w[:-1] in vs: continue
    if w.endswith('ing') and (w[:-3] in vs or w[:-3]+'e' in vs): continue
    if w.endswith('ed') and (w[:-2] in vs or w[:-1] in vs): continue
    if w.endswith('ly') and w[:-2] in vs: continue
    clean.append(v)
clean.sort(key=lambda x:-x['f'])
print('validated clean',len(clean))
# sentence pool
def tok(s): return re.findall(r"[a-z']+",s.lower())
seen=set();pool=[]
for e,a,_,_ in pairs:
    if e in seen: continue
    t=tok(e)
    if not(3<=len(t)<=14) or re.search(r'[A-Za-z0-9]',a) or len(a)>140: continue
    if any(x in e.lower() for x in ('tom ','mary','sami','ziri','layla','fadil')): pass
    seen.add(e)
    rare=min(zipf_frequency(w,'en') for w in t)
    pool.append((e,a,rare,len(t)))
LV=['A1','A2','B1','B2','C1','C2']
sentcrit={'A1':(5.0,3,7),'A2':(4.5,4,9),'B1':(4.0,5,11),'B2':(3.5,6,13),'C1':(3.0,6,14),'C2':(2.0,7,14)}
spool={}
for lv in LV:
    r,a,b=sentcrit[lv]
    spool[lv]=[(e,x) for e,x,rr,n in pool if rr>=r and a<=n<=b]
    random.shuffle(spool[lv])
    print(lv,'sentence pool',len(spool[lv]))
alloc={'A1':200,'A2':350,'B1':480,'B2':520,'C1':450,'C2':10**6}
byl={};pos=0
for lv in LV:
    byl[lv]=clean[pos:pos+alloc[lv]];pos+=alloc[lv]
tcount=0
def mkq(stem,opts,a): return {'q':stem,'o':opts,'a':a}
def parse_q(s):
    p=s.split('|'); return {'q':p[0],'o':p[1:-1],'a':int(p[-1])}
out={}
sid=[0]
def sentences(lv,n,kw=None):
    res=[]
    if kw:
        pl=spool[lv]
        for e,a in pl:
            tl=set(tok(e))
            if tl & kw: res.append({'en':e,'ar':a})
            if len(res)>=n: break
    k=0
    while len(res)<n:
        e,a=spool[lv][(sid[0])%len(spool[lv])]; sid[0]+=7
        res.append({'en':e,'ar':a})
    return res[:n]
for lv in LV:
    L=[]
    n=0
    for u in [x for x in units if x['l']==lv]:
        n+=1
        words=[]
        for l in u['v'].split('\n'):
            p=l.split('|')
            if len(p)>=3: words.append({'en':p[0],'ar':p[1],'ex':p[2]})
        half=(len(words)+1)//2
        kw={w['en'].lower() for w in words if ' ' not in w['en']}
        les=[
         {'t':'vocab','n':'الكلمات (١)','w':words[:half]},
         {'t':'vocab','n':'الكلمات (٢)','w':words[half:]},
         {'t':'grammar','n':u['g']['t'],'h':u['g']['h'],'q':[parse_q(q) for q in u['g']['q']]},
         {'t':'sentences','n':'ترجمة وبناء الجمل','s':sentences(lv,8,kw)},
         {'t':'listen','n':'استماع وكتابة','s':sentences(lv,6)},
         {'t':'speak','n':'نطق وتحدث','s':sentences(lv,5)},
        ]
        L.append({'id':f'{lv}-{n:02d}','title':u['t'],'icon':u['i'],'kind':'topic','lessons':les})
    words=byl[lv]
    packs=[words[i:i+24] for i in range(0,len(words),24)]
    for pi,pk in enumerate(packs):
        if len(pk)<12: 
            if L and len(pk)>0 and L[-1]['kind']=='pack':
                L[-1]['lessons'][2]['w']+=[{'en':v['en'],'ar':v['ar'],'ex':v['ex'],'exAr':v['exAr']} for v in pk]
            continue
        n+=1
        ws=[{'en':v['en'],'ar':v['ar'],'ex':v['ex'],'exAr':v['exAr']} for v in pk]
        sents=[{'en':w['ex'],'ar':w['exAr']} for w in ws]
        les=[
         {'t':'vocab','n':'الكلمات (١)','w':ws[:8]},
         {'t':'vocab','n':'الكلمات (٢)','w':ws[8:16]},
         {'t':'vocab','n':'الكلمات (٣)','w':ws[16:]},
         {'t':'sentences','n':'ترجمة وبناء الجمل','s':sents[:8]},
         {'t':'listen','n':'استماع وكتابة','s':sents[8:14]},
         {'t':'speak','n':'نطق وتحدث','s':sents[14:19]},
        ]
        L.append({'id':f'{lv}-{n:02d}','title':f'مفردات شائعة {pi+1}','icon':'🔤','kind':'pack','lessons':les})
    # level exam pool: grammar questions of the level + words
    out[lv]={'level':lv,'units':L}
    nl=sum(len(u['lessons']) for u in L); nw=sum(len(l.get('w',[])) for u in L for l in u['lessons'])
    print(lv,'units',len(L),'lessons',nl,'+tests',len(L),'words',nw)
    json.dump(out[lv],open(f'/home/sandbox/eng/app_f/assets/content/{lv}.json','w'),ensure_ascii=False,separators=(',',':'))
