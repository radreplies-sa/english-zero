"""Second pass: replace unsuitable word example sentences with clean ones containing the same word (or blank them)."""
import json,re,sys
src=open('audit_content.py').read()
exec("import re\n"+src.split("APPLY=")[0].split("import json,re,sys,collections")[-1])
exec("BAD_EN=re.compile("+src.split("BAD_EN=re.compile(")[1].split("# nationality")[0].split("\nNAT")[0]+"\nNAT"+src.split("\nNAT")[1].split("def fix")[0]+"\ndef bad"+src.split("def bad")[1].split("tot=collections")[0])
L=['A1','A2','B1','B2','C1','C2']
D={lv:json.load(open(f'../app_f/assets/content/{lv}.json')) for lv in L}
clean=[]
for lv in L:
    for un in D[lv]['units']:
        for l in un['lessons']:
            for s in l.get('s',[]):
                if not bad(s['en'],s['ar']) and len(s['en'].split())<=10: clean.append(s)
rep=blank=0
for lv in L:
    for un in D[lv]['units']:
        for l in un['lessons']:
            for w in l.get('w',[]):
                ex=w.get('ex','')
                if ex and BAD_EN.search(ex) and not (NAT.fullmatch(BAD_EN.search(ex).group(0).lower()) and not JUDGE.search(ex)):
                    pat=re.compile(r'\b'+re.escape(w['en'].lower())+r'\b')
                    c=[s for s in clean if pat.search(s['en'].lower())]
                    if c: w['ex']=c[0]['en']; rep+=1
                    else: w['ex']=''; blank+=1
for lv in L: json.dump(D[lv],open(f'../app_f/assets/content/{lv}.json','w'),ensure_ascii=False,separators=(',',':'))
print('replaced',rep,'blanked',blank)
