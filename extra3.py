from extra2 import U,X

U('A2','🥤','some / any و much / many','''some|بعض|I have some water.
any|أي|Do you have any milk?
much|كثير (غير معدود)|We don't have much time.
many|كثير (معدود)|There are many shops.
a lot of|الكثير من|She has a lot of friends.
a few|قليل (معدود)|I know a few words.
a little|قليل (غير معدود)|I need a little sugar.
enough|كافٍ|I have enough money.
too much|أكثر من اللازم|Too much salt is bad.
too many|عدد كبير جداً|Too many cars.
bottle|زجاجة|A bottle of water.
bag|كيس|A bag of rice.
slice|شريحة|A slice of bread.
piece|قطعة|A piece of cake.
cup|فنجان|A cup of tea.
empty|فارغ|The fridge is empty.''','المعدود وغير المعدود','''<p><b>معدود:</b> {{a book, two books}} ← {{many, a few, How many?}}</p>
<p><b>غير معدود:</b> {{water, rice, money, time, advice}} ← {{much, a little, How much?}}</p>
<p>{{some}} في الإثبات، {{any}} في النفي والسؤال: [[I have some rice. / I don't have any rice. / Do you have any rice?]]</p>
<p>⚠ {{information, advice, news, furniture}} غير معدودة: {{some advice}} وليس an advice.</p>''',
'''How ___ water do you drink?|many|much|few|1
There aren't ___ chairs.|some|any|much|1
I need ___ sugar in my tea.|a little|a few|many|0
She has ___ friends in Riyadh.|a few|a little|much|0
Can I have ___ advice?|an|some|many|1
How ___ students are in your class?|much|many|little|1''')

U('B1','❓','الأسئلة وذيل السؤال','''agree|يوافق|I agree with you.
disagree|يخالف|I disagree with him.
opinion|رأي|What's your opinion?
true|صحيح|Is that true?
sure|متأكد|Are you sure?
exactly|بالضبط|Exactly!
probably|على الأرجح|It will probably rain.
maybe|ربما|Maybe tomorrow.
actually|في الحقيقة|Actually, I like it.
really|حقاً|Really? I didn't know.
anyway|على أي حال|Anyway, let's start.
besides|إضافة إلى ذلك|Besides, it's cheap.
unfortunately|للأسف|Unfortunately, we are late.
obviously|بوضوح|Obviously, he is tired.
suppose|أظن|I suppose you're right.
whatever|أياً كان|Whatever you want.''','أسئلة الذيل Question Tags','''<p>نضيف سؤالاً قصيراً في النهاية للتأكيد أو طلب الموافقة.</p>
<p><b>القاعدة:</b> جملة مثبتة ← ذيل منفي، وجملة منفية ← ذيل مثبت: [[You are a teacher, aren't you? / She doesn't like tea, does she? / They can swim, can't they?]]</p>
<p>الفعل المساعد نفسه في الذيل: {{is → isn't, do → don't, will → won't, can → can't}}. استثناء: {{I am late, aren't I?}}</p>''',
'''It's cold today, ___?|isn't it|is it|doesn't it|0
She doesn't speak French, ___?|doesn't she|does she|is she|1
They can swim, ___?|can they|can't they|don't they|1
You like coffee, ___?|don't you|do you|aren't you|0
He will come, ___?|will he|won't he|isn't he|1
Let's go, ___?|shall we|will we|don't we|0''')

U('B2','🔬','العلوم والتقنية المتقدمة','''research|يبحث / بحث|Researchers study climate.
experiment|تجربة|The experiment failed.
hypothesis|فرضية|Test the hypothesis.
theory|نظرية|It is only a theory.
discovery|اكتشاف|A major discovery.
innovation|ابتكار|Innovation drives growth.
artificial intelligence|ذكاء اصطناعي|AI is changing jobs.
algorithm|خوارزمية|The algorithm sorts the data.
data|بيانات|Collect the data.
laboratory|مختبر|She works in a laboratory.
breakthrough|اختراق علمي|A medical breakthrough.
renewable|متجدد|Renewable energy is growing.
sustainable|مستدام|Sustainable farming.
prototype|نموذج أولي|They built a prototype.
cybersecurity|الأمن السيبراني|Cybersecurity matters.
device|جهاز|A new device.''','الجمل الموصولة المتقدمة','''<p>جمل موصولة <b>غير محددة</b> (بين فواصل): معلومة إضافية: {{My brother, who lives in Jeddah, is a doctor.}}</p>
<p>لا نستخدم {{that}} فيها، ولا نحذف الضمير.</p>
<p>مع حروف الجر: {{the man to whom I spoke}} (رسمي) = {{the man (who) I spoke to}} (عادي).</p>
<p>{{whose}} للملكية: {{the woman whose car was stolen}}. و{{where / when}} للمكان والزمن.</p>''',
'''My uncle, ___ lives in Jeddah, is a pilot.|that|who|which|1
The woman ___ car was stolen called the police.|who|whose|which|1
This is the city ___ I was born.|where|who|whose|0
The book, ___ was expensive, was great.|that|which|who|1
The person to ___ I spoke was helpful.|whom|who|which|0
Choose the correct one: "The lab, ___ is new, is big."|that|which|whose|1''')

U('C1','🎯','IELTS/TOEFL: مفردات أكاديمية 2','''adequate|كافٍ|The funding is adequate.
advocate|يدافع عن|They advocate reform.
ambiguous|غامض|The text is ambiguous.
coherent|متماسك|A coherent argument.
comprehensive|شامل|A comprehensive study.
contradict|يناقض|The facts contradict his story.
criterion|معيار|One criterion is cost.
crucial|حاسم|It is a crucial step.
demonstrate|يبرهن|Results demonstrate a link.
diminish|يتضاءل|Interest has diminished.
enhance|يعزز|Technology enhances learning.
implication|دلالة / أثر|The implications are serious.
inevitable|حتمي|Change is inevitable.
mitigate|يخفف|Mitigate the risks.
phenomenon|ظاهرة|A global phenomenon.
substantial|كبير|A substantial increase.''','Participle Clauses','''<p>نختصر الجملة بصيغة {{ing}} (معنى مبني للمعلوم) أو {{V3}} (مجهول):</p>
<p>[[Walking down the street, I saw an old friend. (= While I was walking...) / Built in 1990, the bridge is old. (= Which was built...) / Having finished the work, she left.]]</p>
<p>الفاعل في الجملتين يجب أن يكون نفسه: ⚠ خطأ: {{Walking down the street, the rain started.}}</p>''',
'''___ down the street, I met an old friend.|Walk|Walking|Walked|1
___ in 1950, the building is very old.|Built|Building|Having built|0
___ the report, she went home.|Finishing|Having finished|Finished|1
The man ___ next to me is my uncle.|sitting|sat|sits|0
Which sentence is correct?|Reading the book, the phone rang.|Reading the book, I fell asleep.|Read the book, I fell asleep.|1
The letter ___ yesterday has not arrived.|sending|sent|sends|1''')

U('C1','📣','أسلوب IELTS Writing Task 2','''argue|يجادل|Some argue that it is harmful.
claim|يزعم|Critics claim that it is costly.
therefore|لذلك|Therefore, we need action.
moreover|علاوة على ذلك|Moreover, it saves time.
nevertheless|ومع ذلك|Nevertheless, the plan failed.
consequently|وبالتالي|Consequently, prices rose.
in conclusion|في الختام|In conclusion, I agree.
to what extent|إلى أي مدى|To what extent do you agree?
outweigh|يفوق|Benefits outweigh drawbacks.
drawback|عيب|One drawback is cost.
advantage|ميزة|A major advantage is speed.
controversial|مثير للجدل|A controversial topic.
address|يعالج (مشكلة)|Governments must address the issue.
perspective|منظور|From my perspective...
undoubtedly|بلا شك|Undoubtedly, it helps.
widespread|منتشر|Widespread use of phones.''','بناء مقال الرأي','''<p><b>الهيكل (4 فقرات):</b> 1) مقدمة + رأيك ← 2) سبب أول بمثال ← 3) سبب ثانٍ أو الرأي المخالف ← 4) خاتمة.</p>
<p><b>جملة الرأي:</b> {{In my opinion, ... / I strongly believe that... / This essay will argue that...}}</p>
<p><b>الربط:</b> {{Firstly, / Moreover, / However, / Therefore, / In conclusion,}}</p>
<p>⚠ لا تستخدم الاختصارات (don't) ولا لغة المحادثة. 250 كلمة على الأقل ومدتها 40 دقيقة.</p>''',
'''A conclusion starts with:|In conclusion,|By the way,|Anyway,|0
"However" shows:|addition|contrast|result|1
Which is suitable for formal writing?|Kids can't do it.|Children cannot do it.|Kids don't do it.|1
___, prices rose. (result)|Consequently|Nevertheless|For example|0
"To what extent do you agree?" asks for your ___.|opinion|name|address|0
Task 2 needs at least ___ words.|150|250|400|1''')

U('C2','🏛️','الصياغة الراقية والتأكيد','''eloquent|بليغ|An eloquent speech.
meticulous|دقيق جداً|He is meticulous.
ubiquitous|موجود في كل مكان|Phones are ubiquitous.
ephemeral|زائل|Fame is ephemeral.
pragmatic|عملي|A pragmatic solution.
resilient|مرن / صامد|A resilient economy.
scrutinize|يدقق|They scrutinize every detail.
tenacious|عنيد / مثابر|A tenacious worker.
ambivalent|متردد المشاعر|She felt ambivalent.
candid|صريح|A candid answer.
inherent|متأصل|Risk is inherent in business.
juxtapose|يضع جنباً إلى جنب|The film juxtaposes two worlds.
nuance|فرق دقيق|Notice the nuance.
paradox|مفارقة|It is a paradox.
reconcile|يوفّق بين|Reconcile two ideas.
subtle|خفي / رقيق|A subtle difference.''','Cleft Sentences والتأكيد','''<p>نؤكد جزءاً من الجملة بتقسيمها:</p>
<p>{{It was + الجزء المؤكَّد + that...}}: [[It was Sara who called me. / It was in Riyadh that we met.]]</p>
<p>{{What + فاعل + فعل + is...}}: [[What I need is a long holiday. / What surprised me was his honesty.]]</p>
<p>{{All I want is...}} و {{The reason why... is that...}} تُستخدم كثيراً في الخطاب الأكاديمي والرسمي.</p>''',
'''It ___ Sara who called me.|is|was|were|1
___ I need is a holiday.|What|That|Which|0
It was in Riyadh ___ we met.|what|that|who|1
All I want ___ peace.|is|are|does|0
What surprised me ___ his honesty.|were|was|is|1
Which sentence emphasizes the place?|I met him in Riyadh.|It was in Riyadh that I met him.|In Riyadh I met.|1''')
