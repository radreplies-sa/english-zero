"""Content audit: drops sentences that are sensitive, off-tone, or have obvious Arabic typos. Run: python3 audit_content.py [--apply]"""
import json,re,sys,collections
APPLY='--apply' in sys.argv
BAD_EN=re.compile(r"\b(trump|biden|obama|putin|hitler|netanyahu|clinton|bush|stalin|nazi\w*|democrat\w*|republican\w*|israel\w*|palestin\w*|zionis\w*|isis|terroris\w*|bomb\w*|"
 r"affair|sex\w*|rape\w*|kill\w*|murder\w*|suicide|naked|nude|prostitut\w*|gay|lesbian|porn\w*|drunk|beer|wine|alcohol\w*|vodka|whisk\w*|booze|drug\w*|cocaine|marijuana|weed|"
 r"pork|bacon|pig|pigs|hog|ham|sausage\w*|christmas|church\w*|priest\w*|catholic\w*|jew|jews|jewish|christian\w*|buddh\w*|hindu\w*|pope|"
 r"fat|stupid|idiot\w*|damn\w*|hell|shit\w*|fuck\w*|bitch\w*|ass|asshole|bastard|crap|hate|hated|racis\w*|slave\w*|"
 r"girlfriend|boyfriend|kiss\w*|dating|bikini|lover|mistress|pregnan\w*|abortion|divorc\w*|virgin\w*|breast\w*|underwear|bra|panties|strip\w*|"
 r"die|dies|died|dead|death|dying|corpse|gun|guns|shot|shoot\w*|knife|stabbed|stabbing|stabs|war|wars|army|soldier\w*|weapon\w*|gambl\w*|casino|cigarette\w*|smok\w*|tobacco|"
 r"communis\w*|fascis\w*|dictator\w*|rude|ugly|dumb|crazy|insane|fool\w*|lazy|poor people|rich people|"
 r"chinese|japanese|thai|germans?|french|russians?|americans?|indians?|mexicans?|koreans?|jewish|arabs?)\b",re.I)
# nationality words are only dropped when paired with a judgement; handled below
NAT=re.compile(r"\b(chinese|japanese|thai|germans?|french|russians?|americans?|indians?|mexicans?|koreans?|arabs?)\b",re.I)
JUDGE=re.compile(r"\b(rude|dirty|lazy|stupid|cheap|smell\w*|so\b|all\b|always|never|why are|why do)\b",re.I)
def fix(en,ar):
    a=ar.strip().replace(',','،').replace('?','؟').replace(';','؛')
    a=re.sub(r'\s+([؟،؛.!])',r'\1',a); a=re.sub(r'\s{2,}',' ',a)
    a=re.sub(r'[،,]+$','.',a)
    if en.strip()[-1:] in '.?!' and a[-1:] not in '.؟!"”»))':
        a+= '؟' if en.strip().endswith('?') else ('!' if en.strip().endswith('!') else '.')
    return a
def bad(en,ar):
    m=BAD_EN.search(en)
    if m:
        w=m.group(0).lower()
        if NAT.fullmatch(w):
            if not JUDGE.search(en): m=None
        if m: return 'en:'+w
    if re.search(r'[A-Za-z]',ar) : return 'ar-latin'
    ne,na=len(en.split()),len(ar.split())
    if na>2.2*ne+2 or (ne>5 and na<0.2*ne): return 'ratio'
    if re.search(r'(.)\1{3,}',ar): return 'ar-repeat'
    if ne>16: return 'long'
    return None
def main():
    tot=collections.Counter();drops=collections.defaultdict(list);minl=[]
    for lv in ['A1','A2','B1','B2','C1','C2']:
        p=f'../app_f/assets/content/{lv}.json'; d=json.load(open(p))
        for un in d['units']:
            for l in un['lessons']:
                for key in ('s','w'):
                    if key not in l: continue
                    keep=[]
                    for it in l[key]:
                        if key=='s': r=bad(it['en'],it['ar'])
                        else: r=None
                        if r: tot[r.split(':')[0] if ':' in r else r]+=1; drops[lv].append((key,r,it.get('en'),it.get('ar')))
                        else:
                            if key=='s':
                                n=fix(it['en'],it['ar'])
                                if n!=it['ar']: tot['fixed']+=1; it['ar']=n
                            keep.append(it)
                    if key=='s' and len(keep)<3: minl.append((lv,un['id'],len(l[key]),len(keep)))
                    if APPLY and (key=='w' or len(keep)>=3): l[key]=keep
                    elif APPLY: print('KEEP ALL (too few):',lv,un['id'])
        if APPLY: json.dump(d,open(p,'w'),ensure_ascii=False,indent=None,separators=(',',':'))
    print(tot)
    for lv,v in drops.items(): print(lv,len(v))
    print('lessons that would fall under 4 sentences:',minl[:20],len(minl))
    import random; random.seed(1)
    for lv,v in drops.items():
        for x in random.sample(v,min(5,len(v))): print(lv,x)


if __name__ == '__main__':
    main()
