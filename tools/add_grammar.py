# Adds 5 grammar lessons (with per-question explanations) to grammar_extra.json. Idempotent by lesson name.
import json
P='app_f/assets/grammar_extra.json'
L=[]
def Q(q,o,a,w): return {"q":q,"o":o,"a":a,"why":w}
L.append({"level":"A1","n":"have got / has got","h":"<p><b>have got / has got</b> تعني «يملك» وتُستعمل كثيراً في الحديث اليومي. نستعمل <b>have got</b> مع I / you / we / they، و<b>has got</b> مع he / she / it: [[I have got a car. / She has got two brothers. / It has got a small window.]]</p>\n<table class=tb dir=ltr><tr><td>النفي</td><td>haven't got / hasn't got</td></tr><tr><td>السؤال</td><td>Have you got...? / Has she got...?</td></tr><tr><td>الاختصار</td><td>I've got / She's got</td></tr></table>\n<p>[[I haven't got a pen. / Has he got a phone? / Yes, he has. / No, he hasn't.]]</p>",
"q":[
Q("She ___ a new phone.",["have got","has got","is got"],1,"فاعل المفرد she يأخذ has got."),
Q("They ___ two children.",["have got","has got","having got"],0,"الفاعل they يأخذ have got."),
Q("I ___ a pen. Can I borrow yours?",["hasn't got","haven't got","don't got"],1,"مع I نستعمل haven't got في النفي، ولا نقول don't got."),
Q("___ you got a brother?",["Has","Have","Do"],1,"السؤال مع you يبدأ بـ Have: Have you got...?"),
Q("Choose the correct short answer: Has he got a car?",["Yes, he has.","Yes, he have.","Yes, he is."],0,"الجواب القصير يكرر has: Yes, he has."),
Q("Choose the correct sentence.",["He's got a big house.","He's get a big house.","He have got a big house."],0,"He's got هي اختصار he has got."),
]})
L.append({"level":"A2","n":"few / a few / little / a little / enough","h":"<p><b>a few</b> و<b>few</b> مع الأسماء المعدودة (books, friends): <b>a few</b> = بضعة (كافٍ)، و<b>few</b> = قليل جداً (غير كافٍ): [[I have a few friends here. / Few people came to the party.]]</p>\n<p><b>a little</b> و<b>little</b> مع غير المعدود (water, time, money): [[We have a little time. / There is little water left.]]</p>\n<p><b>enough</b> = كافٍ، وتأتي قبل الاسم وبعد الصفة: [[We have enough chairs. / The room is big enough.]] أما <b>too</b> فتعني «أكثر من اللازم»: [[It is too hot.]]</p>",
"q":[
Q("I have ___ friends in this city. I'm happy here.",["a few","a little","much"],0,"friends اسم معدود، و a few تعني بضعة وهو معنى إيجابي."),
Q("There is ___ milk in the fridge. We need to buy some.",["few","little","many"],1,"milk غير معدود، و little تعني قليلاً جداً."),
Q("Can I have ___ sugar in my tea, please?",["a little","a few","too"],0,"sugar غير معدود، لذلك a little."),
Q("We don't have ___ chairs for everyone.",["enough","too","little"],0,"enough تأتي قبل الاسم: enough chairs."),
Q("This bag is not big ___ for my books.",["enough","too","many"],0,"enough تأتي بعد الصفة: big enough."),
Q("It is ___ cold to swim today.",["enough","too","a little of"],1,"too تعني أكثر من اللازم، وهنا البرد شديد فلا نستطيع السباحة."),
]})
L.append({"level":"B1","n":"أفعال مركبة شائعة Common Phrasal Verbs","h":"<p><b>الفعل المركب (phrasal verb)</b> = فعل + حرف، ويتغير المعنى عن الفعل وحده. احفظها كوحدة واحدة: [[give up = يستسلم أو يتوقف / look for = يبحث عن / find out = يكتشف / turn on = يشغّل / turn off = يطفئ / put on = يرتدي / take off = يخلع أو تقلع الطائرة / get up = ينهض / pick up = يلتقط أو يستقبل / look after = يعتني بـ / run out of = ينفد من]]</p>\n<p>مع بعضها يمكن وضع الضمير في الوسط: [[Turn it off. / Put them on.]] ولا نقول turn off it.</p>",
"q":[
Q("I can't find my keys. I am ___ them.",["looking for","looking after","looking up"],0,"look for تعني يبحث عن."),
Q("Please ___ the light. It is dark.",["turn on","turn off","give up"],0,"turn on تعني يشغّل، وهنا نحتاج الضوء لأن المكان مظلم."),
Q("It is cold outside. ___ your jacket.",["Put on","Take off","Get up"],0,"put on تعني يرتدي."),
Q("She ___ her little brother while her mother is at work.",["looks after","looks for","runs out of"],0,"look after تعني يعتني بـ."),
Q("We have ___ milk. We must buy some.",["run out of","found out","picked up"],0,"run out of تعني ينفد من."),
Q("The TV is too loud. Please turn ___ off.",["it","off it","it on"],0,"مع turn off يوضع الضمير في الوسط: turn it off."),
]})
L.append({"level":"B2","n":"المبني للمجهول مع أفعال القول Reporting Passive","h":"<p>نستعمل هذا الأسلوب لنقل ما يقوله الناس بصيغة عامة (say, believe, think, know, report, expect). له شكلان:</p>\n<table class=tb dir=ltr><tr><td>It + is said + that + جملة</td><td>It is said that he is rich.</td></tr><tr><td>الفاعل + is said + to + فعل</td><td>He is said to be rich.</td></tr></table>\n<p>للحدث الذي سبق وقت الكلام نستعمل <b>to have + V3</b>: [[He is said to have left the country. / The company is believed to have lost money.]]</p>\n<p>[[It is believed that the bridge is unsafe. / The bridge is believed to be unsafe.]]</p>",
"q":[
Q("It ___ that the museum is very old.",["is said","says","is saying"],0,"الشكل المبني للمجهول: It is said that..."),
Q("The man is believed ___ in London.",["to live","living","live"],0,"بعد is believed نستعمل to + فعل: to live."),
Q("The thief is thought ___ the building an hour ago.",["to leave","to have left","leaving"],1,"الحدث وقع قبل وقت الكلام، فنستعمل to have + V3: to have left."),
Q("Choose the correct sentence.",["He is known to be a good doctor.","He is known being a good doctor.","He knows to be a good doctor."],0,"is known to be هو التركيب الصحيح."),
Q("They say that prices will rise. = Prices ___ to rise.",["are said","say","are saying"],0,"الجملة المبنية للمجهول: Prices are said to rise."),
Q("It ___ that the company lost a lot of money last year.",["is reported","reports","are reported"],0,"الفاعل it مفرد، فنستعمل is reported."),
]})
L.append({"level":"C1","n":"الجمل الموصولة المختصرة Reduced Relative Clauses","h":"<p>يمكن اختصار الجملة الموصولة بحذف who / which / that مع فعل to be، إذا كان الموصول هو فاعل الجملة الموصولة:</p>\n<table class=tb dir=ltr><tr><td>اسم الفاعل (-ing)</td><td>The man <b>who is standing</b> there = The man <b>standing</b> there.</td></tr><tr><td>اسم المفعول (V3)</td><td>The book <b>that was written</b> by Tom = The book <b>written</b> by Tom.</td></tr></table>\n<p>[[The girl talking to Ali is my sister. / Students who live far away = Students living far away. / The car parked outside is mine.]]</p>",
"q":[
Q("The woman ___ next to me is a doctor.",["sitting","sat","is sitting"],0,"الحالة نشطة وجارية، فنستعمل -ing بدل who is sitting."),
Q("The letter ___ yesterday has not arrived.",["sent","sending","sends"],0,"الرسالة تُرسَل (مبني للمجهول)، فنستعمل V3: sent."),
Q("Reduce: The students who are waiting outside are tired.",["The students waiting outside are tired.","The students waited outside are tired.","The students to wait outside are tired."],0,"نحذف who are ونبقي waiting."),
Q("Reduce: The cake that was made by my mother was delicious.",["The cake making by my mother was delicious.","The cake made by my mother was delicious.","The cake made my mother was delicious."],1,"نحذف that was ونبقي made by my mother."),
Q("The people ___ in the village are friendly.",["living","lived","lives"],0,"who live تختصر إلى living."),
Q("Which sentence is a correct reduced relative clause?",["The houses built in 1990 are old.","The houses building in 1990 are old.","The houses to build in 1990 are old."],0,"البيوت تُبنى (مبني للمجهول)، فنستعمل built."),
]})
g=json.load(open(P,encoding='utf-8'))
have={x['n'] for x in g}
for l in L:
    for q in l['q']:
        assert 0<=q['a']<len(q['o']) and len(set(q['o']))==len(q['o']) and q['why']
    assert len(l['q'])==6
    if l['n'] not in have: g.append(l)
json.dump(g,open(P,'w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
print(len(g),'lessons',sum(len(x['q']) for x in g),'questions')
