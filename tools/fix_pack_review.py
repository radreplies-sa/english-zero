# Fixes found in the Gemini review of review_pack_4-6 (each checked against the real row). word -> (gloss, en_example, ar_example); None = unchanged
import json
F={
'rabbi':(None,None,'كان يريد أن يصبح حاخاما.'),
'addict':('مدمن',None,None),
'absorption':(None,None,'هل بإمكانك أن تفسّر لي كيف يجري امتصاص الغذاء في الأمعاء؟'),
'fetch':(None,None,'ارم العصا وشاهد الكلب يجلبها.'),
'comprise':('تضمّن',None,None),
'kurdish':(None,'She is Kurdish.','هي كردية.'),
'endeavor':(None,None,'الثِقة بالنَفس هي العُنْصُر الرَئيسي لِأي مَسعى كبير.'),
'policemen':('شرطي',None,None),
'trustworthy':('جدير بالثقة',None,None),
'cub':(None,None,'لا يزال جروا الدب هذان يرضعان.'),
'kidnap':(None,None,'اُختُطِف زيري.'),
'synagogue':(None,None,'الكنيس بُني في القرن الخامس عشر.'),
'greasy':('دهني',None,None),
'stag':(None,None,'الأيل البربري حيوان مهدد بالزوال بشدة.'),
'rabies':('داء الكلب',None,None),
'eel':(None,None,'حوّامتي مملوءة بالأنقليس.'),
'inseparable':('متلازم',None,'بدأ فاضل يقضي وقتا كثيرا مع ليلى. لقد أصبحا متلازمين.'),
'koala':(None,'There are koalas in Australia.','في أستراليا توجد الكوالا.'),
'sail':(None,None,'ستبحر السفينة إلى هونغ كونغ غدا في الثالثة مساء.'),
'halt':(None,None,'توقفت سيارة سامي بصوت صرير أمام منزل ليلى.'),
'unite':('اتحد','The two countries decided to unite.','قررت الدولتان أن تتحدا.'),
'crow':(None,None,'إنه ليس غرابا ولا غدافا. إنه العقعق.'),
'herd':('قطيع',None,None),
'mold':(None,None,'ظهر العفن في منزل ديفيد.'),
'appoint':(None,None,'عُيّن منّاد مديرا مشاركا.'),
'alphabet':(None,None,'تعلّم الأبجدية الأمازيغية.'),
'awakening':('صحوة',None,'الحياة صحوة واحدة تلو الأخرى.'),
'bankrupt':('أفلس',None,None),
'purple':(None,None,'كان لون السماء بنفسجيا أو برتقاليا.'),
'piano':('بيانو',None,None),
'symbol':(None,None,'تمثال الحرية هو رمز أمريكا.'),
'tiger':(None,'The tiger is a big cat.','النمر قط كبير.'),
'alarm':('منبّه',None,None),
'dependent':('معتمد',None,'أنا وتوم نعتمد على بعضنا.'),
'habit':('عادة',None,None),
'shoe':('حذاء',None,'اخلع حذاءك.'),
'duck':(None,None,'أعرف كيف أميّز البطة من الإوزة.'),
'wrap':('لفّ','She wrapped the gift in paper.','لفّت الهدية بالورق.'),
'beam':('شعاع',None,'لم ير زيري أي شعاع ضوء.'),
'surrender':(None,None,'في الأخير، استسلم برونو.'),
'jeans':(None,None,'ما هذا الجينز؟'),
'elephant':(None,'The elephant is a big animal.','الفيل حيوان كبير.'),
'rebel':(None,None,'في النهاية أُلقي القبض على المتمرد وسُجن.'),
'bucket':(None,'Fill the bucket with water.','املأ الدلو بالماء.'),
'tablet':(None,None,'تناول قرصين من الأسبرين كي يتخلص من زكامه.'),
'bodyguard':('حارس شخصي',None,'كان لدى سامي حراس شخصيون.'),
'satisfy':('أرضى',None,None),'obey':('أطاع',None,None),'furious':('غاضب',None,None),
}
cnt={'gloss':0,'ex':0,'exAr':0,'sent':0}
for lv in ['B2','C1','C2']:
    p=f'app_f/assets/content/{lv}.json'
    d=json.load(open(p,encoding='utf-8'))
    smap={}
    for u in d['units']:
        for l in u['lessons']:
            for w in l.get('w',[]):
                if w['en'] in F:
                    g,e,a=F[w['en']]; old=(w['ex'],w['exAr'])
                    if g and w['ar']!=g: w['ar']=g; cnt['gloss']+=1
                    if e: w['ex']=e; cnt['ex']+=1
                    if a and w['exAr']!=a: w['exAr']=a; cnt['exAr']+=1
                    smap[old[0]]=(w['ex'],w['exAr'])
    for u in d['units']:
        for l in u['lessons']:
            for s in l.get('s',[]):
                if s['en'] in smap and (s['en'],s['ar'])!=smap[s['en']]:
                    s['en'],s['ar']=smap[s['en']]; cnt['sent']+=1
    json.dump(d,open(p,'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
print(cnt)
