import json
G=[]
def g(level,n,h,qs):
    G.append({"level":level,"n":n,"h":h,"q":[{"q":a,"o":b,"a":c} for a,b,c in qs]})

g("A1","أقسام الكلام Parts of Speech","""<p>كل كلمة في الإنجليزية تنتمي إلى قسم. معرفة القسم تساعدك على بناء الجملة:</p>
<table class=tb dir=ltr><tr><td>Noun اسم</td><td>book, Ali, Riyadh, happiness</td></tr><tr><td>Verb فعل</td><td>run, eat, is, have</td></tr><tr><td>Adjective صفة</td><td>big, red, interesting</td></tr><tr><td>Adverb ظرف حال</td><td>quickly, always, very</td></tr><tr><td>Pronoun ضمير</td><td>I, you, he, she, it, we, they</td></tr><tr><td>Preposition حرف جر</td><td>in, on, at, with, to</td></tr><tr><td>Conjunction حرف عطف</td><td>and, but, because, or</td></tr></table>
<p><b>ترتيب الجملة الأساسي:</b> الفاعل + الفعل + المفعول: [[Ali eats rice. / She reads a book.]]</p>
<p>الصفة تأتي <b>قبل</b> الاسم في الإنجليزية (عكس العربية): [[a big house / a red car]]</p>""",
[("'quickly' is a/an ___.",["noun","adverb","adjective"],1),("'beautiful' is a/an ___.",["verb","adjective","pronoun"],1),("Choose the correct order.",["a car red","a red car","red a car"],1),("'because' is a ___.",["conjunction","preposition","noun"],0),("In 'She reads a book', 'reads' is a ___.",["noun","verb","adverb"],1),("'in' is a ___.",["preposition","pronoun","adjective"],0)])

g("A1","الضمائر Pronouns","""<p>الضمائر ثلاثة أنواع شائعة:</p>
<table class=tb dir=ltr><tr><td>فاعل Subject</td><td>I, you, he, she, it, we, they</td></tr><tr><td>مفعول Object</td><td>me, you, him, her, it, us, them</td></tr><tr><td>ملكية Possessive</td><td>mine, yours, his, hers, ours, theirs</td></tr><tr><td>انعكاسي Reflexive</td><td>myself, yourself, himself, herself, ourselves, themselves</td></tr></table>
<p>ضمير الفاعل قبل الفعل، وضمير المفعول بعد الفعل أو حرف الجر: [[She helps me. / I like them. / Give it to him.]]</p>
<p>الانعكاسي عندما يفعل الفاعل الشيء بنفسه: [[I cut myself. / He taught himself English.]]</p>
<p>{{It}} للأشياء والحيوانات والطقس والوقت: [[It is cold. / It is five o'clock.]]</p>""",
[("___ is my sister. ___ lives in Jeddah.",["She / She","Her / She","She / Her"],0),("Please help ___. (I)",["I","me","my"],1),("This book is ___. (belongs to me)",["me","my","mine"],2),("They like ___. (we)",["we","us","our"],1),("He hurt ___ yesterday.",["him","himself","his"],1),("___ is raining today.",["He","It","They"],1)])

g("A1","أدوات التعريف a / an / the","""<p>{{the}} نستخدمها عندما يعرف السامع الشيء المقصود: [[Close the door. / The sun is hot. / I saw a man. The man was tall.]]</p>
<p>{{a / an}} عندما نذكر الشيء لأول مرة أو أي واحد من النوع: [[I have a car.]]</p>
<p><b>بدون أداة (zero article)</b> مع الأسماء الجمع وغير المعدودة عند الكلام العام، ومع الأسماء الأعلام والرياضات والوجبات واللغات: [[I like music. / She plays tennis. / We have lunch at one. / He speaks English.]]</p>
<p>مع {{the}}: الأشياء الفريدة (the moon, the sky)، والأنهار والبحار (the Red Sea)، والصفات التفضيلية (the best)، ومع الجمع لدول مثل (the United States).</p>""",
[("I saw ___ dog. ___ dog was big.",["a / The","the / A","an / The"],0),("___ moon is bright tonight.",["A","The","(no article)"],1),("She plays ___ football.",["the","a","(no article)"],2),("He is ___ best player.",["a","the","(no article)"],1),("We had ___ dinner at eight.",["a","the","(no article)"],2),("Is there ___ bank near here?",["a","the","an"],0)])

g("A1","كلمات السؤال وترتيب السؤال","""<table class=tb dir=ltr><tr><td>What</td><td>ماذا / ما</td></tr><tr><td>Where</td><td>أين</td></tr><tr><td>When</td><td>متى</td></tr><tr><td>Who</td><td>من (شخص)</td></tr><tr><td>Why</td><td>لماذا</td></tr><tr><td>How</td><td>كيف</td></tr><tr><td>Which</td><td>أي (من محدد)</td></tr><tr><td>Whose</td><td>لمن</td></tr></table>
<p>الترتيب: كلمة السؤال + فعل مساعد + فاعل + فعل رئيسي: [[Where do you live? / What does he want? / Why is she late? / How did you come?]]</p>
<p>مع الفعل to be لا نحتاج do/does: [[Where is the bank? / Who are they?]]</p>
<p>مع Who إذا كان الفاعل نفسه المسؤول عنه لا نحتاج مساعداً: [[Who lives here? / What happened?]]</p>""",
[("___ do you work?",["Where","Who","Whose"],0),("Where ___ he live?",["do","does","is"],1),("Why ___ you late?",["do","are","does"],1),("___ book is this? It is Ali's.",["Who","Whose","Which"],1),("What ___ yesterday?",["happen","happened","did happened"],1),("How ___ you go to school?",["do","are","does"],0)])

g("A2","ظروف التكرار Adverbs of Frequency","""<table class=tb dir=ltr><tr><td>always</td><td>100% دائماً</td></tr><tr><td>usually</td><td>غالباً</td></tr><tr><td>often</td><td>كثيراً</td></tr><tr><td>sometimes</td><td>أحياناً</td></tr><tr><td>rarely / seldom</td><td>نادراً</td></tr><tr><td>never</td><td>0% أبداً</td></tr></table>
<p>تأتي <b>قبل</b> الفعل الرئيسي و<b>بعد</b> to be: [[I always drink tea. / She is never late. / They usually walk to school.]]</p>
<p>{{sometimes}} يمكن أن تأتي في أول الجملة أو آخرها: [[Sometimes we eat out. / We eat out sometimes.]]</p>
<p>مع never لا نستخدم نفياً آخر: [[I never eat fish.]] (وليس I don't never)</p>
<p>للسؤال عن التكرار: {{How often do you...?}} [[How often do you go to the gym? - Twice a week.]]</p>""",
[("She ___ late. (never)",["is never","never is","never be"],0),("I ___ coffee in the morning. (always)",["always drink","drink always","am always drink"],0),("How ___ do you travel?",["many","often","long"],1),("He ___ eats meat. (rarely)",["is rarely","rarely","rarely is"],1),("They ___ at home on Fridays. (usually)",["usually are","are usually","usually"],1),("I don't ___ eat fish.",["never","ever","always"],1)])

g("A2","some / any / no ومركباتها","""<p>{{some}} في الجمل المثبتة وفي العروض والطلبات: [[I have some friends. / Would you like some tea?]]</p>
<p>{{any}} في النفي والأسئلة: [[I don't have any money. / Do you have any questions?]]</p>
<p>{{no}} = not any: [[I have no time. = I don't have any time.]]</p>
<p>المركبات: <b>some / any / no / every</b> + <b>one / body / thing / where</b></p>
<table class=tb dir=ltr><tr><td>someone, somebody</td><td>شخص ما</td></tr><tr><td>anything</td><td>أي شيء</td></tr><tr><td>nothing</td><td>لا شيء</td></tr><tr><td>everywhere</td><td>في كل مكان</td></tr></table>
<p>[[Someone is at the door. / I didn't see anything. / Nobody knows. / She looked everywhere.]]</p>""",
[("I don't have ___ sugar.",["some","any","no"],1),("Would you like ___ coffee?",["some","any","none"],0),("There is ___ in the box. It is empty.",["something","nothing","anything"],1),("Is there ___ here who speaks English?",["someone","anyone","everyone"],1),("___ knows the answer. We all do.",["Nobody","Everybody","Somebody"],1),("I looked ___ but I could not find my keys.",["somewhere","everywhere","nowhere"],1)])

g("A2","الأفعال الشاذة Irregular Verbs (1)","""<p>الأفعال الشاذة لا تأخذ ed في الماضي. احفظها على ثلاثة أشكال: المصدر - الماضي - التصريف الثالث:</p>
<table class=tb dir=ltr><tr><td>be</td><td>was/were</td><td>been</td></tr><tr><td>go</td><td>went</td><td>gone</td></tr><tr><td>have</td><td>had</td><td>had</td></tr><tr><td>do</td><td>did</td><td>done</td></tr><tr><td>say</td><td>said</td><td>said</td></tr><tr><td>make</td><td>made</td><td>made</td></tr><tr><td>take</td><td>took</td><td>taken</td></tr><tr><td>see</td><td>saw</td><td>seen</td></tr><tr><td>come</td><td>came</td><td>come</td></tr><tr><td>get</td><td>got</td><td>got</td></tr><tr><td>give</td><td>gave</td><td>given</td></tr><tr><td>know</td><td>knew</td><td>known</td></tr><tr><td>think</td><td>thought</td><td>thought</td></tr><tr><td>buy</td><td>bought</td><td>bought</td></tr><tr><td>eat</td><td>ate</td><td>eaten</td></tr><tr><td>write</td><td>wrote</td><td>written</td></tr><tr><td>drive</td><td>drove</td><td>driven</td></tr><tr><td>speak</td><td>spoke</td><td>spoken</td></tr><tr><td>find</td><td>found</td><td>found</td></tr><tr><td>leave</td><td>left</td><td>left</td></tr></table>
<p>[[Yesterday I went to the market and bought some fruit. / I have already eaten. / She has written three emails.]]</p>""",
[("Yesterday he ___ to school.",["goed","went","gone"],1),("I have ___ my homework. (do)",["did","done","doed"],1),("She ___ a letter last week. (write)",["wrote","written","writed"],0),("They have ___ the film. (see)",["saw","seen","seed"],1),("We ___ lunch at one. (eat)",["ate","eaten","eated"],0),("He has ___ his keys. (find)",["finded","found","find"],1)])

g("A2","الأفعال الشاذة Irregular Verbs (2)","""<table class=tb dir=ltr><tr><td>begin</td><td>began</td><td>begun</td></tr><tr><td>break</td><td>broke</td><td>broken</td></tr><tr><td>bring</td><td>brought</td><td>brought</td></tr><tr><td>build</td><td>built</td><td>built</td></tr><tr><td>choose</td><td>chose</td><td>chosen</td></tr><tr><td>drink</td><td>drank</td><td>drunk</td></tr><tr><td>fall</td><td>fell</td><td>fallen</td></tr><tr><td>feel</td><td>felt</td><td>felt</td></tr><tr><td>forget</td><td>forgot</td><td>forgotten</td></tr><tr><td>hear</td><td>heard</td><td>heard</td></tr><tr><td>keep</td><td>kept</td><td>kept</td></tr><tr><td>lose</td><td>lost</td><td>lost</td></tr><tr><td>meet</td><td>met</td><td>met</td></tr><tr><td>pay</td><td>paid</td><td>paid</td></tr><tr><td>read</td><td>read /red/</td><td>read /red/</td></tr><tr><td>run</td><td>ran</td><td>run</td></tr><tr><td>sell</td><td>sold</td><td>sold</td></tr><tr><td>send</td><td>sent</td><td>sent</td></tr><tr><td>sit</td><td>sat</td><td>sat</td></tr><tr><td>sleep</td><td>slept</td><td>slept</td></tr><tr><td>swim</td><td>swam</td><td>swum</td></tr><tr><td>tell</td><td>told</td><td>told</td></tr><tr><td>understand</td><td>understood</td><td>understood</td></tr><tr><td>wear</td><td>wore</td><td>worn</td></tr><tr><td>win</td><td>won</td><td>won</td></tr></table>
<p>[[She has lost her phone. / We met at the airport. / I slept for eight hours.]]</p>""",
[("He has ___ the window.",["broke","broken","breaked"],1),("I ___ my keys yesterday. (lose)",["lost","losed","loosed"],0),("They have ___ a new house. (build)",["builded","built","build"],1),("She ___ water. (past of drink)",["drank","drunk","drinked"],0),("We have ___ him before. (meet)",["meeted","met","meet"],1),("He ___ me an email. (past of send)",["sended","sent","send"],1)])

g("A2","قواعد الإملاء: s / es / ing / ed","""<p><b>إضافة s/es</b> للجمع وللفعل مع he/she/it:</p>
<table class=tb dir=ltr><tr><td>أغلب الكلمات</td><td>+s: work → works</td></tr><tr><td>s, x, z, ch, sh, o</td><td>+es: watch → watches, go → goes</td></tr><tr><td>حرف ساكن + y</td><td>y → ies: study → studies</td></tr></table>
<p><b>إضافة ing:</b> [[make → making (نحذف e) / run → running (نضاعف الحرف) / play → playing / lie → lying]]</p>
<p><b>إضافة ed للماضي:</b> [[work → worked / love → loved / study → studied / stop → stopped / play → played]]</p>
<p>القاعدة: إذا كانت الكلمة مقطعاً واحداً وتنتهي بحرف ساكن + حرف علة + حرف ساكن، نضاعف الحرف الأخير: {{stop → stopped, run → running}}</p>""",
[("She ___ English every day. (study)",["studys","studies","studyes"],1),("He is ___ now. (run)",["runing","running","runninging"],1),("We ___ football yesterday. (play)",["played","plaied","playd"],0),("He ___ the bus yesterday. (stop)",["stoped","stopped","stoppd"],1),("It is ___ . (make)",["makeing","making","makking"],1),("My friend ___ to work by car. (go)",["gos","goes","goies"],1)])

g("B1","المضارع التام أم الماضي البسيط؟","""<p><b>Past Simple:</b> حدث انتهى في وقت محدد من الماضي (ذكرنا الوقت أو هو معروف): [[I visited Dubai in 2019. / She called me yesterday.]]</p>
<p><b>Present Perfect:</b> له صلة بالحاضر: خبرة، نتيجة حالية، أو لم ينتهِ بعد: [[I have visited Dubai three times. / I have lost my keys. (لا أجدها الآن) / We have lived here for ten years.]]</p>
<table class=tb dir=ltr><tr><td>Past Simple</td><td>yesterday, last week, in 2019, ago, when</td></tr><tr><td>Present Perfect</td><td>ever, never, already, yet, just, since, for, so far, recently</td></tr></table>
<p>{{for}} + مدة (for two years) / {{since}} + نقطة بداية (since 2020).</p>
<p>لا نستخدم present perfect مع وقت منتهي: [[I saw him yesterday.]] (وليس I have seen him yesterday)</p>""",
[("I ___ to London last year.",["have been","went","have gone"],1),("She has lived here ___ 2015.",["for","since","ago"],1),("Have you ___ eaten sushi?",["ever","yesterday","last"],0),("They ___ the film two days ago.",["have seen","saw","have saw"],1),("He has worked here ___ five years.",["since","for","from"],1),("I have ___ finished my homework.",["already","yesterday","ago"],0)])

g("B1","علامات الترقيم والحروف الكبيرة","""<p><b>الحرف الكبير (Capital letter)</b> في: أول الجملة، الضمير I، الأسماء الأعلام والمدن والدول واللغات والجنسيات، أيام الأسبوع والأشهر، والعناوين: [[I live in Riyadh. / We speak Arabic. / See you on Monday in March.]]</p>
<table class=tb dir=ltr><tr><td>. full stop</td><td>نهاية جملة خبرية</td></tr><tr><td>, comma</td><td>فصل بين عناصر قائمة، وبعد However / If-clause في بداية الجملة</td></tr><tr><td>? question mark</td><td>نهاية السؤال</td></tr><tr><td>' apostrophe</td><td>الاختصار (don't) والملكية (Ali's book)</td></tr><tr><td>"..." quotation</td><td>الكلام المنقول حرفياً</td></tr></table>
<p>[[Although it was raining, we went out. / However, the price is high. / It's Sara's phone.]]</p>
<p>تنبيه: its (ملكية) ≠ it's (it is): [[The cat licked its paw. / It's late.]]</p>""",
[("Choose the correct sentence.",["i live in jeddah.","I live in Jeddah.","I live in jeddah."],1),("The book belongs to Ali. It is ___ book.",["Alis","Ali's","Alis'"],1),("The dog wagged ___ tail.",["its","it's","its'"],0),("___ late. Let us go.",["Its","It's","Its'"],1),("Choose the correct punctuation.",["However we agreed.","However, we agreed.","However; we agreed."],1),("Which word needs a capital letter?",["tuesday","apple","house"],0)])

g("B2","أفعال الاستنتاج Modals of Deduction","""<p>نستخدمها عندما نخمّن شيئاً بناءً على دليل:</p>
<table class=tb dir=ltr><tr><td>must be</td><td>متأكد تقريباً أنه كذلك</td></tr><tr><td>might / may / could be</td><td>ممكن</td></tr><tr><td>can't be</td><td>مستحيل تقريباً</td></tr></table>
<p>[[He has been working all day. He must be tired. / She might be at home. / That can't be Ali, he is in Dubai.]]</p>
<p>للماضي: modal + have + التصريف الثالث: [[He must have forgotten. / They might have left. / She can't have seen us.]]</p>""",
[("The lights are on. He ___ at home.",["must be","can't be","might been"],0),("She ___ the bus. She is always late.",["must have missed","can't have missed","mustn't miss"],0),("I don't know where he is. He ___ at work.",["might be","must have","can't be"],0),("That ___ be true! It is impossible.",["must","can't","might"],1),("They ___ left early. Their car is gone.",["must have","must","can't"],0),("It ___ rain later, so take an umbrella.",["might","must","can't"],0)])

g("B2","الأسئلة والأوامر المنقولة","""<p><b>أسئلة نعم/لا</b> تصبح if / whether، ويصبح ترتيبها كالجملة الخبرية (فاعل + فعل):</p>
<p>[["Do you like tea?" → He asked me if I liked tea.]]</p>
<p><b>أسئلة بكلمة استفهام</b>: نحتفظ بالكلمة ونرتب كجملة خبرية: [[“Where do you live?” → She asked where I lived.]]</p>
<p><b>الأوامر</b>: asked/told + مفعول + to + مصدر: [[“Close the door.” → He told me to close the door. / “Don't be late.” → She told us not to be late.]]</p>
<p>تتراجع الأزمنة خطوة: present → past، will → would، can → could.</p>""",
[("“Are you hungry?” → He asked me ___ hungry.",["if I was","am I","that I am"],0),("“Where is the bank?” → She asked ___.",["where was the bank","where the bank was","where is the bank"],1),("“Open the window.” → He told me ___ the window.",["open","to open","opening"],1),("“Don't touch it.” → She told him ___ it.",["not to touch","to not touch it not","don't touch"],0),("“Will you come?” → He asked if I ___ come.",["will","would","can"],1),("“What do you want?” → She asked me what I ___.",["want","wanted","wants"],1)])

g("B2","أدوات الربط although / despite / however","""<p><b>Although / Even though</b> + جملة كاملة: [[Although it was cold, we went out.]]</p>
<p><b>Despite / In spite of</b> + اسم أو ing: [[Despite the cold, we went out. / Despite being tired, he studied.]]</p>
<p><b>However / Nevertheless</b> في بداية جملة جديدة، يليها فاصلة: [[It was cold. However, we went out.]]</p>
<p><b>But</b> في وسط الجملة، <b>while / whereas</b> للمقارنة: [[He is rich, but unhappy. / Some like tea, whereas others prefer coffee.]]</p>
<p><b>Because / since</b> + جملة، <b>because of</b> + اسم: [[We stayed home because it rained. / We stayed home because of the rain.]]</p>""",
[("___ it was raining, we played outside.",["Despite","Although","Because of"],1),("___ the rain, we played outside.",["Although","Despite","Even though"],1),("He is rich. ___, he is not happy.",["However","Although","Despite"],0),("We stayed at home ___ the storm.",["because","because of","although"],1),("She passed ___ she did not study much.",["despite","even though","because of"],1),("Despite ___ tired, he finished the work.",["be","being","is"],1)])

g("B2","حروف الجر التابعة Dependent Prepositions","""<p>بعض الصفات والأفعال والأسماء تأتي دائماً مع حرف جر معين. احفظها ككتلة:</p>
<table class=tb dir=ltr><tr><td>good at / bad at</td><td>ماهر في</td></tr><tr><td>interested in</td><td>مهتم بـ</td></tr><tr><td>afraid of / proud of</td><td>خائف من / فخور بـ</td></tr><tr><td>depend on</td><td>يعتمد على</td></tr><tr><td>listen to</td><td>يستمع إلى</td></tr><tr><td>wait for</td><td>ينتظر</td></tr><tr><td>look for</td><td>يبحث عن</td></tr><tr><td>belong to</td><td>ينتمي إلى</td></tr><tr><td>think about / of</td><td>يفكر في</td></tr><tr><td>worried about</td><td>قلق بشأن</td></tr><tr><td>different from</td><td>مختلف عن</td></tr><tr><td>responsible for</td><td>مسؤول عن</td></tr></table>
<p>[[I am interested in history. / She is good at maths. / It depends on the weather.]]</p>
<p>بعد حرف الجر نستخدم اسماً أو ing: [[I am good at cooking.]]</p>""",
[("She is good ___ drawing.",["in","at","on"],1),("It depends ___ the weather.",["of","on","at"],1),("I am waiting ___ the bus.",["for","to","at"],0),("He is afraid ___ dogs.",["from","of","to"],1),("This book belongs ___ me.",["to","for","at"],0),("She is responsible ___ the project.",["of","for","to"],1)])

json.dump(G,open('../app_f/assets/grammar_extra.json','w'),ensure_ascii=False,separators=(',',':'))
print(len(G))
