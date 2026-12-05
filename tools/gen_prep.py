import json
TF=["True","False","Not Given"]
vocab="""analyse|يحلل|Scientists analyse the data carefully.
approach|منهج، أسلوب|A new approach to teaching has started.
assess|يقيّم|Teachers assess students every month.
assume|يفترض|Do not assume the answer is correct.
benefit|فائدة|Exercise has many health benefits.
concept|مفهوم|The concept is easy to understand.
consequence|نتيجة، عاقبة|Pollution has serious consequences.
contrast|تباين|There is a clear contrast between the two cities.
contribute|يساهم|Many factors contribute to stress.
creative|مبدع|She has a creative mind.
data|بيانات|The data shows a rise in prices.
define|يعرّف|Please define this term.
demonstrate|يُظهر، يبرهن|The study demonstrates a clear link.
derive|يستمد|The word derives from Latin.
distribute|يوزع|Food was distributed to families.
economy|اقتصاد|The economy grew last year.
environment|بيئة|We must protect the environment.
establish|يؤسس|The school was established in 1950.
estimate|تقدير، يقدّر|The estimate is about two million.
evidence|دليل|There is no evidence for this claim.
factor|عامل|Cost is an important factor.
feature|ميزة|The phone has many features.
final|نهائي|This is the final result.
function|وظيفة|What is the function of this tool?
identify|يحدد، يتعرف على|Researchers identify the main causes.
impact|تأثير|Technology has a big impact on society.
indicate|يشير|The graph indicates a steady rise.
individual|فرد|Each individual learns differently.
interpret|يفسر|How do you interpret these figures?
involve|يتضمن|The job involves travel.
issue|قضية، مسألة|Housing is a major issue.
labour|عمل، عمالة|Labour costs are rising.
legal|قانوني|It is a legal requirement.
maintain|يحافظ على|Maintain a healthy diet.
method|طريقة|This method saves time.
occur|يحدث|Accidents occur every day.
percent|بالمئة|Ten percent of people agreed.
period|فترة|Over a long period of time.
policy|سياسة|The government changed its policy.
principle|مبدأ|It is a basic principle of science.
process|عملية|Learning is a slow process.
require|يتطلب|This course requires hard work.
research|بحث|Research shows that sleep matters.
resource|مورد|Water is a precious resource.
respond|يستجيب|How did people respond to the news?
role|دور|Parents play an important role.
section|قسم|Read the first section.
sector|قطاع|The private sector is growing.
significant|مهم، ملحوظ|There was a significant increase.
similar|مشابه|The two designs are similar.
source|مصدر|What is your source of information?
structure|هيكل، بنية|The structure of the essay is clear.
theory|نظرية|This theory is widely accepted.
trend|اتجاه، توجه|There is a trend towards online shopping.
vary|يختلف، يتنوع|Prices vary from shop to shop.
widespread|منتشر على نطاق واسع|Concern is widespread.
abandon|يتخلى عن|They abandoned the project.
accommodate|يستوعب، يوفر مكاناً|The hall can accommodate 500 people.
accurate|دقيق|The report is accurate.
achieve|يحقق|She achieved her goal.
acquire|يكتسب|Children acquire language quickly.
adapt|يتكيف|Animals adapt to their habitat.
adequate|كافٍ|The food was adequate for everyone.
advocate|يدعو إلى، يؤيد|He advocates free education.
allocate|يخصص|The city allocated money for parks.
alternative|بديل|We need an alternative plan.
ambiguous|غامض|The question is ambiguous.
anticipate|يتوقع|We anticipate a busy week.
apparent|واضح، ظاهر|It was apparent that he was tired.
attitude|موقف، اتجاه|A positive attitude helps.
bias|تحيّز|The article shows bias.
capacity|سعة، قدرة|The stadium has a capacity of 50,000.
challenge|تحدٍّ|Learning a language is a challenge.
circumstance|ظرف|Under these circumstances we agree.
clarify|يوضح|Can you clarify your point?
commit|يلتزم|He is committed to his work.
compensate|يعوّض|The company compensated the customers.
complex|معقد|The system is very complex.
comprehensive|شامل|A comprehensive study.
conclude|يستنتج|We can conclude that it works.
consistent|متسق، ثابت|Be consistent in your studies.
constant|مستمر، ثابت|Noise is a constant problem.
constraint|قيد|Time is a major constraint.
convince|يقنع|He convinced me to join.
crucial|حاسم|Sleep is crucial for health.
decline|يتراجع، انخفاض|Sales declined last year.
dominant|مهيمن|English is a dominant language.
dramatic|كبير، مثير|A dramatic rise in prices.
efficient|فعّال، كفء|Solar panels are efficient.
eliminate|يزيل|Eliminate unnecessary costs.
emerge|يظهر، ينشأ|New problems emerged.
enhance|يعزز، يحسّن|Reading enhances vocabulary.
ensure|يضمن|Ensure the door is locked.
fluctuate|يتذبذب|Prices fluctuate during the year.
guarantee|يضمن|We guarantee good quality.
hypothesis|فرضية|The hypothesis was tested.
implement|ينفذ|The plan was implemented in May.
imply|يعني ضمناً|His silence implies agreement.
inevitable|حتمي|Change is inevitable.
initiative|مبادرة|A new government initiative.
integrate|يدمج|Immigrants integrate into society.
justify|يبرر|Can you justify your decision?
mutual|متبادل|They share a mutual respect.
neglect|يهمل|Do not neglect your health.
obtain|يحصل على|Obtain a visa before travel.
obvious|واضح|The answer is obvious.
perspective|منظور|From my perspective it is fair.
phenomenon|ظاهرة|A strange natural phenomenon.
potential|إمكانات، محتمل|The idea has great potential.
predict|يتنبأ|It is hard to predict the weather.
priority|أولوية|Safety is our top priority.
reluctant|متردد|He was reluctant to speak.
reinforce|يعزز، يقوي|The results reinforce the theory.
restrict|يقيّد|Rules restrict the use of cars.
shift|تحول، يتحول|A shift in public opinion.
sufficient|كافٍ|We have sufficient time.
sustain|يدعم، يديم|Water sustains life.
tendency|ميل|A tendency to be late.
undergo|يخضع لـ، يمر بـ|He will undergo surgery.
valid|صحيح، سارٍ|Your ticket is valid for a year.
widespread|منتشر|Widespread poverty.""".split("\n")
V=[]; seen=set()
for l in vocab:
    a,b,c=l.split("|")
    if a in seen: continue
    seen.add(a); V.append({"en":a,"ar":b,"ex":c})

R=[
{"id":"r1","level":"IELTS/TOEFL","title":"The Rise of Remote Work","text":"""Over the past decade, remote work has changed from a rare privilege into a normal way of working for millions of people. Before 2020, only about five percent of employees in many countries worked from home most days. When offices closed during the pandemic, companies discovered that many tasks could be done just as well from a kitchen table as from a desk.

Supporters of remote work point to several benefits. Employees save the time and money they once spent on commuting, and many report better balance between work and family life. Companies can also hire talented people from any city, and some have reduced their costs by renting smaller offices.

However, remote work has drawbacks. Some workers feel lonely and find it hard to separate work from rest. New employees often learn more slowly because they cannot watch their colleagues at work. Managers also say that teamwork and creative discussion are harder to organise on a screen.

Today, many firms use a hybrid model in which staff work from home for part of the week and come to the office on the other days. Early studies suggest that this model keeps most of the benefits while reducing the problems, although long-term results are not yet clear.""",
 "qs":[
 {"q":"Before 2020, most employees in many countries worked from home most days.","o":TF,"a":1},
 {"q":"Remote workers save money on travel to work.","o":TF,"a":0},
 {"q":"All companies have closed their offices permanently.","o":TF,"a":1},
 {"q":"Remote work always makes new employees learn faster.","o":TF,"a":1},
 {"q":"What does the writer say about the hybrid model?","o":["It has been proved perfect","Early studies are positive but long-term results are unclear","It is more expensive than offices","It is used only in small firms"],"a":1},
 {"q":"The word 'drawbacks' in paragraph 3 is closest in meaning to:","o":["advantages","disadvantages","rules","salaries"],"a":1}]},
{"id":"r2","level":"IELTS/TOEFL","title":"Why Do We Sleep?","text":"""Scientists have studied sleep for more than a century, yet they still debate exactly why humans need it. One well-known idea is that sleep allows the body to repair itself. During deep sleep, the body releases hormones that help muscles and tissues recover.

A second idea concerns the brain. While we sleep, the brain organises the information it received during the day and moves important memories into long-term storage. Experiments show that students who sleep after studying remember more than students who stay awake all night.

Lack of sleep has clear effects. After a single night of poor sleep, people find it harder to concentrate and are more likely to make mistakes. Over many years, chronic sleep loss is linked to heart disease and weight gain. Most adults need between seven and nine hours of sleep, but teenagers need slightly more.

Experts suggest simple habits to improve sleep: going to bed at the same time every night, avoiding screens before bed, and keeping the bedroom dark and cool. Caffeine late in the day should also be avoided.""",
 "qs":[
 {"q":"Scientists fully agree on why humans need sleep.","o":TF,"a":1},
 {"q":"Students who sleep after studying remember more.","o":TF,"a":0},
 {"q":"Adults need exactly eight hours of sleep.","o":TF,"a":1},
 {"q":"Drinking coffee at night improves sleep quality.","o":TF,"a":1},
 {"q":"According to the text, deep sleep helps the body by:","o":["making muscles larger overnight","releasing hormones that aid recovery","reducing the need for food","stopping the brain completely"],"a":1},
 {"q":"Which habit is NOT recommended?","o":["Same bedtime every night","Using screens before bed","A dark bedroom","A cool bedroom"],"a":1}]},
{"id":"r3","level":"IELTS/TOEFL","title":"The Problem of Plastic","text":"""Plastic is cheap, light and strong, which is why it is found in everything from bottles to car parts. The world produces more than 350 million tonnes of plastic every year, and a large share of it is used only once before being thrown away.

The main problem is that plastic does not disappear. A plastic bottle can remain in the environment for hundreds of years, slowly breaking into very small pieces called microplastics. These pieces have been found in oceans, rivers, soil and even in drinking water. Marine animals often mistake plastic for food, which can harm or kill them.

Governments and companies are trying different solutions. Several countries have banned plastic bags or charge customers a small fee for them. Some companies now use recycled material in their packaging. Scientists are also developing plastics made from plants that break down more quickly.

Experts agree, however, that the most effective step is to use less plastic in the first place. Choosing reusable bottles and bags, and refusing unnecessary packaging, can make a real difference if many people do it together.""",
 "qs":[
 {"q":"Plastic is popular because it is cheap, light and strong.","o":TF,"a":0},
 {"q":"A plastic bottle disappears within a few years.","o":TF,"a":1},
 {"q":"Microplastics have been found in drinking water.","o":TF,"a":0},
 {"q":"All countries have banned plastic bags.","o":TF,"a":1},
 {"q":"What do experts say is the most effective step?","o":["Burning plastic","Using less plastic","Making stronger plastic","Hiding plastic waste"],"a":1},
 {"q":"Why are marine animals in danger?","o":["They like warm water","They mistake plastic for food","Plastic is heavy","Plastic is too hot"],"a":1}]},
{"id":"r4","level":"IELTS/TOEFL","title":"Learning a Language as an Adult","text":"""Many people believe that only children can learn a new language well. In fact, research shows that adults have some important advantages. Adults understand grammar rules more easily, can use study strategies, and often have stronger motivation because they need the language for work or travel.

Children, on the other hand, usually reach better pronunciation if they begin early, because their brains are more flexible with sounds. But this advantage appears mainly when they live in an environment where the language is spoken every day.

Studies of adult learners show that regular short practice is more effective than long, rare sessions. Studying for twenty minutes every day usually produces better results than studying for three hours once a week. Listening to real speech, speaking with others and reviewing words at increasing intervals are also very helpful.

The most common reason adults give up is fear of making mistakes. Teachers advise learners to accept that errors are a natural and necessary part of learning, and to focus on communication rather than perfection.""",
 "qs":[
 {"q":"Adults can never learn a language well.","o":TF,"a":1},
 {"q":"Children always have better pronunciation than adults.","o":TF,"a":1},
 {"q":"Twenty minutes every day is usually better than three hours once a week.","o":TF,"a":0},
 {"q":"Most adult learners prefer online lessons.","o":TF,"a":2},
 {"q":"What is the most common reason adults stop learning?","o":["Lack of time","Fear of mistakes","High cost","Poor books"],"a":1},
 {"q":"Which is an advantage of adult learners?","o":["Flexible brains","Understanding grammar rules","Better memory for sounds","More free time"],"a":1}]},
]
L=[
{"id":"l1","title":"University Orientation Talk","text":"""Welcome to the university, everyone. My name is Dr Hassan and I am the head of student services. First, a few important dates. Registration closes on the fifteenth of September, so please complete it online before then. Classes begin on the twenty-second of September. The library is open from eight in the morning until ten at night on weekdays, and until six on weekends. You will need your student card to enter. If you have any problem with your courses, visit the advice office on the second floor of the main building. It is open every day except Friday. Finally, there is a free tour of the campus tomorrow at ten o'clock. Meet at the main gate.""",
 "qs":[{"q":"When does registration close?","o":["15 September","22 September","10 September"],"a":0},
 {"q":"What time does the library close on weekdays?","o":["6 p.m.","8 p.m.","10 p.m."],"a":2},
 {"q":"Where is the advice office?","o":["First floor","Second floor","Third floor"],"a":1},
 {"q":"Where do students meet for the tour?","o":["The library","The main gate","The advice office"],"a":1}]},
{"id":"l2","title":"A Phone Call to a Hotel","text":"""Good evening, Grand View Hotel, how can I help you? Hello, I would like to book a room for next weekend. Certainly. For how many people? Two adults, and we would like to arrive on Friday the third and leave on Sunday the fifth. Let me check. We have a double room with a sea view at one hundred and eighty riyals per night, or a standard double room at one hundred and forty. Is breakfast included? Yes, breakfast is included in both prices, and parking is free. I will take the standard room, please. May I have your name and phone number? It is Nadia Salem, and my number is zero five five, two three four, seven eight nine zero.""",
 "qs":[{"q":"How many nights will they stay?","o":["One","Two","Three"],"a":1},
 {"q":"How much is the standard double room per night?","o":["140 riyals","180 riyals","150 riyals"],"a":0},
 {"q":"What is included in the price?","o":["Dinner","Breakfast","Airport taxi"],"a":1},
 {"q":"Which room does the caller choose?","o":["Sea view room","Standard room","Family room"],"a":1}]},
{"id":"l3","title":"A Short Lecture on Climate","text":"""Today I want to talk about why the climate is changing. The Earth is surrounded by gases that keep some of the sun's heat near the surface. This is natural, and without it our planet would be too cold for life. However, when we burn oil, coal and gas, we add more carbon dioxide to the air, and the Earth becomes warmer. Over the last century the average temperature has risen by about one degree. This may sound small, but it is enough to melt ice and raise the level of the sea. To slow the change, we can use more solar and wind energy, travel by public transport and waste less food.""",
 "qs":[{"q":"What do burning oil, coal and gas add to the air?","o":["Oxygen","Carbon dioxide","Water"],"a":1},
 {"q":"How much has the average temperature risen in the last century?","o":["About one degree","About ten degrees","Not at all"],"a":0},
 {"q":"Which is NOT mentioned as a solution?","o":["Solar energy","Public transport","Planting palm trees"],"a":2},
 {"q":"Without natural gases around the Earth, the planet would be:","o":["Too hot","Too cold","The same"],"a":1}]},
{"id":"l4","title":"Two Students Plan a Project","text":"""So, have you decided on a topic for our presentation? I think we should choose renewable energy. Good idea, but it is a very big topic. Maybe we can focus on solar power in our country. Yes, that is better. I can look for statistics on how many homes use solar panels. And I will find some pictures and write the introduction. When is the deadline? We have to present on the twelfth of November, which gives us about three weeks. Then let us meet again next Tuesday to check our progress. Perfect, see you in the library at four.""",
 "qs":[{"q":"What topic do they choose?","o":["Solar power in their country","Wind energy abroad","Water pollution"],"a":0},
 {"q":"Who will look for statistics?","o":["The man","The woman","Both"],"a":0},
 {"q":"When is the presentation?","o":["12 November","12 December","2 November"],"a":0},
 {"q":"When will they meet next?","o":["Monday","Tuesday","Friday"],"a":1}]},
]
W_PROMPTS=[
("Task 2","Some people think that children should start learning a foreign language at primary school. Others believe it is better to wait until secondary school. Discuss both views and give your opinion."),
("Task 2","Many people say that technology makes our lives easier. To what extent do you agree or disagree?"),
("Task 2","Some people prefer to work for a large company, while others prefer a small one. Which do you prefer and why?"),
("Task 2","Public transport should be free for everyone. Do you agree or disagree?"),
("Task 2","Governments should spend more money on protecting the environment than on space exploration. Discuss."),
("Task 2","Online learning is replacing traditional classrooms. Is this a positive or negative development?"),
("Task 2","What are the causes of obesity in young people and what can be done to solve the problem?"),
("Task 2","Some people believe university education should be free. Others think students should pay. Discuss both views."),
("Task 1","The table shows the number of visitors to a museum in 2010, 2015 and 2020. Summarise the information by selecting and reporting the main features."),
("Task 1","The line graph shows electricity use in a city over 12 months. Describe the main trends."),
("Task 1","The bar chart compares the percentage of people who use social media in five countries. Describe it."),
("Task 1","The diagram shows how water is cleaned before it reaches our homes. Describe the process."),
("Informal letter","Write a letter to a friend who is visiting your city. Tell him where to stay, what to see and what to eat."),
("Formal letter","Write a letter to a hotel manager complaining about a problem during your stay and asking for a solution."),
]
S_PROMPTS=[
("Part 1","Introduction","Can you tell me your full name? Where are you from? Do you work or study?"),
("Part 1","Home","Do you live in a house or an apartment? What is your favourite room? Would you like to move one day?"),
("Part 1","Food","What food do you like to eat? Do you cook? Is food in your country healthy?"),
("Part 1","Free time","What do you do in your free time? Do you prefer to be alone or with friends?"),
("Part 1","Weather","What is the weather like in your city? Which season do you like most?"),
("Part 1","Technology","How often do you use your phone? What apps do you use most?"),
("Part 2","Describe a person","Describe a person who helped you. You should say: who the person is, how you know them, what they did, and explain why it was important to you."),
("Part 2","Describe a place","Describe a place you would like to visit. You should say: where it is, how you would travel there, what you would do, and explain why you want to go."),
("Part 2","Describe an object","Describe something you own that is important to you. You should say: what it is, where you got it, how you use it, and explain why it matters."),
("Part 2","Describe an event","Describe a happy event in your life. You should say: what it was, when it happened, who was there, and explain why you remember it."),
("Part 2","Describe a skill","Describe a skill you would like to learn. You should say: what it is, why you want to learn it, how you will learn it, and explain how it could help you."),
("Part 3","Education","How has education changed in the last twenty years? Do you think students learn better with technology?"),
("Part 3","Travel","Why do people like to travel abroad? What are the disadvantages of mass tourism?"),
("Part 3","Work","What makes a job satisfying? Will robots take many jobs in the future?"),
("Part 3","Environment","What can individuals do to protect the environment? Should governments do more?"),
("Part 3","Society","How do people's lives differ between cities and villages? What are the advantages of each?"),
]
PHRASES=[
("بداية المقال","In recent years, ... has become a controversial topic.|It is often argued that ...|Nowadays, more and more people ...|This essay will discuss both views and give my opinion."),
("إضافة فكرة","Moreover, ...|In addition, ...|Furthermore, ...|Another important point is that ..."),
("التناقض","However, ...|On the other hand, ...|Nevertheless, ...|While some people believe ..., others argue that ..."),
("السبب والنتيجة","As a result, ...|Therefore, ...|Consequently, ...|This is mainly because ...|This leads to ..."),
("إعطاء أمثلة","For example, ...|For instance, ...|Such as ...|A good example of this is ..."),
("الرأي الشخصي","In my opinion, ...|I strongly believe that ...|From my point of view, ...|I agree to some extent because ..."),
("الخاتمة","In conclusion, ...|To sum up, ...|All things considered, ...|Overall, I believe that ..."),
("وصف الرسوم البيانية","The graph shows ...|There was a sharp rise in ...|It fell slightly from ... to ...|The figure remained stable at ...|Overall, the most noticeable trend is ..."),
("التحدث: كسب وقت","That is an interesting question.|Let me think for a moment.|Well, to be honest, ...|What I mean is ..."),
]
STRAT=[
{"t":"IELTS: نظرة عامة","b":"اختبار IELTS Academic/General يتكون من أربع مهارات: الاستماع (30 دقيقة، 40 سؤالاً)، القراءة (60 دقيقة، 40 سؤالاً)، الكتابة (60 دقيقة: مهمتان)، المحادثة (11 إلى 14 دقيقة مع ممتحن). الدرجة من 0 إلى 9 لكل مهارة، والدرجة الكلية هي المعدل. غالباً تطلب الجامعات 6.0 إلى 7.0. تحقق دائماً من المتطلبات الرسمية الحالية لدى الجهة التي ستقدّم لها."},
{"t":"TOEFL iBT: نظرة عامة","b":"اختبار TOEFL iBT يتم على الحاسوب ويقيس القراءة والاستماع والمحادثة والكتابة. في النسخة الحالية تُحسب الدرجة من 120 (30 لكل مهارة) وتتغير تفاصيل الأقسام وتوقيتها من وقت لآخر، فراجع الموقع الرسمي (ets.org) قبل الحجز. التركيز على اللغة الأكاديمية في الجامعات."},
{"t":"استراتيجية القراءة","b":"1) اقرأ الأسئلة أولاً ثم النص. 2) ابحث عن الكلمات المفتاحية وليس عن كل كلمة. 3) في True/False/Not Given: False إذا خالف النص، Not Given إذا لم يُذكر. 4) لا تقض أكثر من 20 دقيقة على نص واحد. 5) خمّن الإجابة ولا تترك سؤالاً فارغاً."},
{"t":"استراتيجية الاستماع","b":"1) استغل الوقت قبل التسجيل لقراءة الأسئلة. 2) توقع نوع الإجابة (رقم، اسم، تاريخ). 3) انتبه للتصحيحات: المتحدث قد يغيّر الإجابة (مثل: it is Monday, no sorry, Tuesday). 4) انتبه للإملاء والأرقام. 5) تدرّب على لهجات مختلفة."},
{"t":"استراتيجية الكتابة","b":"Task 2: مقدمة (جملتان) + فقرتان رئيسيتان + خاتمة، حوالي 250 كلمة وأنت تعطيها 40 دقيقة. خطط لمدة 5 دقائق قبل الكتابة. أجب عن السؤال بالضبط، واذكر رأيك بوضوح، وأعطِ أمثلة. Task 1: صف الأرقام الرئيسية والاتجاه العام ولا تعطِ رأياً شخصياً، حوالي 150 كلمة في 20 دقيقة. راجع الإملاء والزمن في آخر دقيقتين."},
{"t":"استراتيجية المحادثة","b":"Part 1: أجوبة قصيرة لكن موسعة (جملتان إلى ثلاث). Part 2: دقيقة تحضير ثم دقيقتان كلام متواصل، استخدم نقاط البطاقة كهيكل. Part 3: ناقش أفكاراً أعمق مع أسباب وأمثلة. لا تحفظ إجابات جاهزة. إذا لم تفهم، اطلب من الممتحن أن يعيد السؤال."},
{"t":"خطة 8 أسابيع","b":"الأسبوع 1-2: أكمل مستوى A2 و B1 من التطبيق وراجع الكلمات يومياً. الأسبوع 3-4: B2 مع قراءة نص أكاديمي يومياً. الأسبوع 5-6: تدرب على قراءات واستماع هذا القسم ومفردات الأكاديمية. الأسبوع 7: اكتب مقالين أسبوعياً وصحح بقائمة التحقق. الأسبوع 8: اختبار تجريبي كامل بالوقت الحقيقي وراجع الأخطاء."},
{"t":"نصائح يوم الاختبار","b":"احضر هويتك الأصلية، نم جيداً، لا تغيّر أسلوبك في الكتابة ذلك اليوم، راقب الوقت، ولا تتوقف عند سؤال صعب: انتقل وعد إليه لاحقاً. هذا القسم تدريبي ولا يمثّل أسئلة الاختبار الرسمية، فاستخدم أيضاً المواد الرسمية المجانية من British Council وETS."},
]
out={"vocab":V,"reading":R,"listening":L,"writing":[{"type":a,"q":b} for a,b in W_PROMPTS],"speaking":[{"part":a,"topic":b,"q":c} for a,b,c in S_PROMPTS],"phrases":[{"t":a,"items":b.split("|")} for a,b in PHRASES],"strategy":STRAT}
MODELS={
0:("""Opinions differ on the best age to start a foreign language. Some people believe that primary school is ideal, while others prefer to wait until secondary school. In my opinion, an early start is better.

Supporters of waiting argue that young children should first master their own language and that the school day is already full. There is some truth in this, since a weak foundation in the mother tongue can make learning another language harder.

However, I believe the advantages of starting early are greater. Young children copy sounds easily, so their pronunciation is usually better, and they are less afraid of making mistakes. For example, children who start English at six often speak with more confidence at twelve than students who begin later. Short, playful lessons also do not need much time in the timetable.

In conclusion, although waiting has some logic, I think primary school is the best time to begin, provided that lessons are enjoyable and do not replace core subjects."""),
1:("""Technology has changed daily life, and many people say it makes things easier. I agree to a large extent, but not completely.

On the positive side, technology saves time and effort. Online banking, maps and messaging apps let us do in minutes what once took hours. It also gives people access to education and information wherever they live. For instance, a student in a small village can now follow a university lecture online.

On the other hand, technology brings new difficulties. Many people spend too long on their phones, which can harm sleep and relationships, and jobs that machines can do are disappearing. Moreover, we depend on devices so much that a simple failure can stop our work.

In conclusion, technology makes life easier in most ways, but we must use it wisely so that it serves us and does not control us."""),
3:("""Some people argue that public transport should be free. I partly agree, because free transport would help the environment and poorer families, but it would also create financial problems.

The main benefit is that more people would leave their cars at home. This would reduce traffic and pollution in crowded cities. In addition, families with low incomes would save money and find it easier to reach work and school.

However, public transport is expensive to run, and the money must come from somewhere. Without ticket income, governments would need to raise taxes or reduce other services. Free buses might also become overcrowded, which would make the service worse for everyone.

To sum up, I believe transport should be free for children, students and the elderly, while other passengers pay a small fee. This keeps the main benefits and keeps the system affordable."""),
5:("""Online learning has grown quickly, and some people think it will replace traditional classrooms. In my view this is mostly a positive development, but classrooms will remain important.

The biggest advantage of online study is flexibility. Students can learn at any time and repeat lessons as often as they need. It is also cheaper, and it lets people in remote areas study with good teachers. For example, many adults complete professional courses in the evening after work.

Nevertheless, there are disadvantages. Some students lose motivation without a teacher and classmates, and younger children need guidance and social contact. Practical subjects such as science labs are also difficult to teach on a screen.

In conclusion, online learning is a valuable addition to education, but the best results come from combining it with face-to-face teaching."""),
}
for i,t in MODELS.items(): out['writing'][i]['model']=t
json.dump(out,open('../app_f/assets/prep.json','w'),ensure_ascii=False,separators=(',',':'))
print(len(V),len(R),len(L))
