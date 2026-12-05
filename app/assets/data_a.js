window.UNITS=window.UNITS||[];
UNITS.push(
{l:'A1',i:'👋',t:'التحيات والتعارف',
v:`hello|مرحباً|Hello, Sam!
goodbye|إلى اللقاء|Goodbye, see you tomorrow.
good morning|صباح الخير|Good morning, teacher.
good evening|مساء الخير|Good evening, everyone.
good night|تصبح على خير|Good night, sleep well.
please|من فضلك|Please sit down.
thank you|شكراً لك|Thank you very much.
sorry|آسف|I am sorry I am late.
yes|نعم|Yes, I am.
no|لا|No, thank you.
name|اسم|My name is Omar.
friend|صديق|He is my friend.
welcome|أهلاً بك|Welcome to our home.
excuse me|عذراً / لو سمحت|Excuse me, where is the bank?
How are you?|كيف حالك؟|How are you today?
I am fine|أنا بخير|I am fine, thanks.
Nice to meet you|تشرفنا|Nice to meet you, Ali.
Where are you from?|من أين أنت؟|Where are you from?`,
g:{t:'الفعل to be (am / is / are)',h:`<p>في الإنجليزية لا يمكن أن تكون الجملة بدون فعل. للتعبير عن «أنا / هو / نحن...» نستخدم الفعل {{to be}} ويتغير حسب الضمير:</p>
<table class=tb dir=ltr><tr><td>I</td><td>am</td><td>I am a student.</td></tr><tr><td>you</td><td>are</td><td>You are my friend.</td></tr><tr><td>he / she / it</td><td>is</td><td>She is a doctor.</td></tr><tr><td>we / you / they</td><td>are</td><td>They are at home.</td></tr></table>
<p><b>النفي:</b> نضيف {{not}} بعد الفعل: [[I am not tired. / He is not here. (isn't) / We are not late. (aren't)]]</p>
<p><b>السؤال:</b> نقدّم الفعل على الضمير: [[Are you ready? / Is she a teacher? / Where is the bus?]]</p>
<p><b>الاختصارات:</b> {{I'm}} = I am ، {{you're}} = you are ، {{he's}} = he is ، {{they're}} = they are. تُستخدم كثيراً في الكلام.</p>
<p>⚠ لا نقول {{I from Sudan}} بل {{I am from Sudan}}. الفعل لا يُحذف أبداً.</p>`,
q:[`She ___ a teacher.|am|is|are|1`,`We ___ friends.|is|am|are|2`,`I ___ from Sudan.|am|are|is|0`,`___ you ready?|Is|Am|Are|2`,`He ___ not at home.|are|is|am|1`]}},

{l:'A1',i:'🔢',t:'الأرقام والأيام',
v:`one|واحد|I have one brother.
two|اثنان|Two cups of tea, please.
three|ثلاثة|There are three books.
four|أربعة|I wake up at four.
five|خمسة|Five minutes, please.
six|ستة|She is six years old.
seven|سبعة|A week has seven days.
eight|ثمانية|School starts at eight.
nine|تسعة|Nine students are absent.
ten|عشرة|Count to ten.
twenty|عشرون|I am twenty years old.
fifty|خمسون|It costs fifty riyals.
hundred|مئة|One hundred people came.
thousand|ألف|A thousand thanks!
today|اليوم|Today is Friday.
tomorrow|غداً|See you tomorrow.
yesterday|أمس|I was busy yesterday.
Monday|الاثنين|I work on Monday.
Friday|الجمعة|Friday is a holiday.
week|أسبوع|I study every week.
month|شهر|There are twelve months.
year|سنة|This year is great.`,
g:{t:'الوقت وحروف الجر at / on / in',h:`<p><b>كيف نسأل عن الوقت؟</b> [[What time is it? / It is three o'clock. / It is half past four. (4:30) / It is a quarter to six. (5:45)]]</p>
<p><b>حروف الجر مع الوقت:</b></p>
<table class=tb dir=ltr><tr><td>at</td><td>ساعة محددة</td><td>at 5 o'clock, at night</td></tr><tr><td>on</td><td>الأيام والتواريخ</td><td>on Monday, on 5 May</td></tr><tr><td>in</td><td>الشهور والسنوات والفصول</td><td>in July, in 2026, in winter</td></tr></table>
<p>الأعداد الكبيرة: {{thirteen}} 13 ، {{thirty}} 30 ، {{fourteen}} 14 ، {{forty}} 40. انتبه للنطق: thirTEEN (النبر في النهاية) و THIRty (النبر في البداية).</p>`,
q:[`I get up ___ six o'clock.|on|at|in|1`,`The shop is closed ___ Friday.|on|at|in|0`,`My birthday is ___ March.|on|at|in|2`,`What ___ is it?|hour|clock|time|2`]}},

{l:'A1',i:'👨‍👩‍👧',t:'العائلة والناس',
v:`mother|أم|My mother cooks well.
father|أب|My father works hard.
brother|أخ|I have a big brother.
sister|أخت|Her sister is a nurse.
son|ابن|He has one son.
daughter|ابنة|Their daughter is shy.
husband|زوج|Her husband is kind.
wife|زوجة|His wife is a teacher.
grandfather|جد|My grandfather tells stories.
grandmother|جدة|My grandmother lives with us.
uncle|عم / خال|My uncle has a farm.
aunt|عمة / خالة|My aunt visits on Fridays.
cousin|ابن العم / الخال|My cousin lives in Riyadh.
baby|طفل رضيع|The baby is sleeping.
boy|ولد|The boy is playing.
girl|بنت|The girl is reading.
man|رجل|That man is tall.
woman|امرأة|The woman is smiling.
family|عائلة|I love my family.
neighbor|جار|Our neighbor is friendly.`,
g:{t:'صفات الملكية (my, your, his...)',h:`<p>نستخدمها لنقول «لي، لك، له...» وتأتي قبل الاسم مباشرة:</p>
<table class=tb dir=ltr><tr><td>I → my</td><td>my book</td></tr><tr><td>you → your</td><td>your house</td></tr><tr><td>he → his</td><td>his father</td></tr><tr><td>she → her</td><td>her mother</td></tr><tr><td>it → its</td><td>its name</td></tr><tr><td>we → our</td><td>our family</td></tr><tr><td>they → their</td><td>their car</td></tr></table>
<p><b>الملكية بالـ 's:</b> [[This is Ahmed's book. / My sister's name is Huda.]]</p>
<p>⚠ {{his}} للمذكر و{{her}} للمؤنث بحسب <b>المالك</b> لا بحسب الشيء المملوك. [[Fatima loves her brother.]]</p>
<p>الأسئلة: {{Who is he?}} من هو؟ ، {{How old is she?}} كم عمرها؟ ، {{Do you have a sister?}} هل عندك أخت؟</p>`,
q:[`This is Sara. ___ brother is Omar.|His|Her|Their|1`,`We love ___ grandmother.|my|our|their|1`,`That is ___ car. (it belongs to Ali)|her|his|your|1`,`This is my ___ house. (my sister's)|sister's|sisters|sister|0`]}},

{l:'A1',i:'🍎',t:'الطعام والشراب',
v:`water|ماء|I drink water every day.
tea|شاي|Tea with milk, please.
coffee|قهوة|Arabic coffee is strong.
milk|حليب|The baby drinks milk.
bread|خبز|Fresh bread smells good.
rice|أرز|We eat rice for lunch.
meat|لحم|I do not eat meat.
chicken|دجاج|Grilled chicken is tasty.
fish|سمك|Fish is healthy.
egg|بيضة|I eat an egg for breakfast.
apple|تفاحة|An apple a day is good.
banana|موز|A banana is yellow.
orange|برتقال|I want an orange juice.
dates|تمر|We eat dates in Ramadan.
vegetables|خضروات|Eat more vegetables.
salt|ملح|Add some salt.
sugar|سكر|No sugar, please.
breakfast|فطور|Breakfast is at seven.
lunch|غداء|Lunch is ready.
dinner|عشاء|We have dinner at nine.
hungry|جائع|I am very hungry.
thirsty|عطشان|Are you thirsty?`,
g:{t:'a / an وجمع الأسماء',h:`<p>نستخدم {{a}} أو {{an}} قبل الاسم <b>المفرد المعدود</b> فقط (بمعنى «واحد»):</p>
<p>{{a}} قبل الصوت الساكن: [[a book, a cup, a house]]</p>
<p>{{an}} قبل أصوات العلة (a, e, i, o, u): [[an apple, an egg, an orange, an hour]]</p>
<p>(الاعتبار بالصوت لا بالحرف: an hour لأن h لا تُنطق، a university لأن البداية تُنطق «يو».)</p>
<p><b>الجمع:</b></p>
<table class=tb dir=ltr><tr><td>غالباً + s</td><td>book → books</td></tr><tr><td>s, x, ch, sh + es</td><td>box → boxes, watch → watches</td></tr><tr><td>حرف ساكن + y → ies</td><td>baby → babies</td></tr><tr><td>شاذ</td><td>man → men, child → children, foot → feet, tooth → teeth, person → people</td></tr></table>
<p><b>غير المعدود</b> (لا نضع a ولا نجمعه): {{water, rice, milk, sugar, bread}}. نستخدم معه {{some}}: [[I want some water. / Do you have any sugar?]]</p>`,
q:[`I eat ___ apple every day.|a|an|some|1`,`She has two ___.|babys|babies|babyes|1`,`I would like ___ rice, please.|a|an|some|2`,`There are three ___ on the table.|box|boxes|boxs|1`,`He is ___ honest man.|a|an|the|1`]}},

{l:'A1',i:'🎨',t:'الألوان والأشياء',
v:`red|أحمر|A red car.
blue|أزرق|The sky is blue.
green|أخضر|Green trees.
yellow|أصفر|A yellow flower.
black|أسود|My phone is black.
white|أبيض|White clothes.
big|كبير|A big house.
small|صغير|A small bag.
new|جديد|I have a new phone.
old|قديم|This is an old book.
hot|ساخن|The tea is hot.
cold|بارد|The water is cold.
good|جيد|This is a good idea.
bad|سيئ|The weather is bad.
book|كتاب|Open your book.
pen|قلم|I need a pen.
bag|حقيبة|My bag is heavy.
phone|هاتف|Where is my phone?
table|طاولة|The table is brown.
chair|كرسي|Sit on the chair.
door|باب|Close the door.
car|سيارة|His car is fast.`,
g:{t:'this / that / these / those والصفات',h:`<table class=tb dir=ltr><tr><td></td><td>قريب</td><td>بعيد</td></tr><tr><td>مفرد</td><td>this</td><td>that</td></tr><tr><td>جمع</td><td>these</td><td>those</td></tr></table>
[[This is my phone. / That is your car. / These are my books. / Those are big trees.]]
<p><b>الصفة</b> تأتي قبل الاسم ولا تتغير مع الجمع ولا المؤنث:</p>
[[a red car → two red cars / a small house → small houses]]
<p>أو بعد الفعل to be: [[The car is red. / The houses are small.]]</p>
<p>⚠ في العربية الصفة بعد الاسم (سيارة حمراء)، وفي الإنجليزية قبله: {{red car}}.</p>`,
q:[`___ are my shoes. (near me, plural)|This|These|Those|1`,`___ is a big mountain. (far)|That|These|This|0`,`She has a ___ bag.|bag blue|blue bag|blues bag|1`,`___ book here is new.|These|This|Those|1`]}},

{l:'A1',i:'🏠',t:'البيت والأماكن',
v:`house|منزل|We live in a small house.
room|غرفة|My room is clean.
kitchen|مطبخ|Mom is in the kitchen.
bedroom|غرفة نوم|The bedroom has a window.
bathroom|حمام|Where is the bathroom?
window|نافذة|Open the window.
garden|حديقة|The garden is green.
street|شارع|The street is busy.
school|مدرسة|The school is near.
mosque|مسجد|The mosque is on the corner.
hospital|مستشفى|The hospital is open.
shop|متجر|The shop opens at nine.
market|سوق|We go to the market.
bank|بنك|The bank is closed.
city|مدينة|Riyadh is a big city.
village|قرية|My grandfather lives in a village.
bed|سرير|The bed is comfortable.
sofa|أريكة|The cat is on the sofa.
near|قريب من|The park is near my house.
far|بعيد|The airport is far.
next to|بجانب|The bank is next to the shop.
between|بين|The shop is between the bank and the school.`,
g:{t:'There is / There are وحروف المكان',h:`<p>لنقول «يوجد»:</p>
<p>{{There is}} + مفرد / غير معدود: [[There is a mosque near here. / There is some milk in the fridge.]]</p>
<p>{{There are}} + جمع: [[There are three rooms. / There are many shops.]]</p>
<p>النفي: {{There isn't}} / {{There aren't}} ، والسؤال: {{Is there...?}} {{Are there...?}} [[Is there a bank near here? — Yes, there is. / Are there any students? — No, there aren't.]]</p>
<p><b>حروف المكان:</b></p>
<table class=tb dir=ltr><tr><td>in</td><td>في (داخل)</td><td>in the room</td></tr><tr><td>on</td><td>على</td><td>on the table</td></tr><tr><td>under</td><td>تحت</td><td>under the bed</td></tr><tr><td>next to</td><td>بجانب</td><td>next to the door</td></tr><tr><td>behind</td><td>خلف</td><td>behind the house</td></tr><tr><td>in front of</td><td>أمام</td><td>in front of the school</td></tr><tr><td>between</td><td>بين</td><td>between two houses</td></tr></table>`,
q:[`___ a school in my village.|There are|There is|It are|1`,`___ two windows in the room.|There is|There are|Are there|1`,`The cat is ___ the table. (below it)|on|under|at|1`,`___ a hospital near here?|Are there|Is there|There is|1`]}},

{l:'A1',i:'⏰',t:'الروتين اليومي',
v:`wake up|يستيقظ|I wake up at six.
get up|ينهض من السرير|He gets up early.
wash|يغسل|I wash my face.
eat|يأكل|We eat together.
drink|يشرب|She drinks tea.
go|يذهب|I go to work by bus.
come|يأتي|Come here, please.
work|يعمل|He works in a bank.
study|يدرس|I study English at night.
read|يقرأ|I read a book every day.
write|يكتب|She writes a letter.
watch|يشاهد|We watch TV in the evening.
listen|يستمع|Listen to the teacher.
speak|يتحدث|Do you speak English?
cook|يطبخ|My mother cooks lunch.
sleep|ينام|The baby sleeps a lot.
pray|يصلي|I pray five times a day.
walk|يمشي|I walk to school.
play|يلعب|The kids play football.
always|دائماً|I always drink water.
usually|عادةً|I usually wake up early.
never|أبداً|He never eats late.`,
g:{t:'المضارع البسيط Present Simple',h:`<p>نستخدمه للعادات والحقائق: [[I wake up at six. / The sun rises in the east.]]</p>
<p><b>القاعدة:</b> الفعل كما هو، لكن مع he / she / it نضيف {{s}} أو {{es}}:</p>
<table class=tb dir=ltr><tr><td>I work</td><td>he works</td></tr><tr><td>you go</td><td>she goes</td></tr><tr><td>we study</td><td>it studies (y → ies)</td></tr><tr><td>they watch</td><td>he watches</td></tr></table>
<p><b>النفي:</b> {{do not (don't)}} / {{does not (doesn't)}} + الفعل بدون s: [[I don't drink coffee. / She doesn't work here.]]</p>
<p><b>السؤال:</b> {{Do}} / {{Does}} + الفاعل + الفعل: [[Do you speak English? / Does he live here? / What time does the shop open?]]</p>
<p>⚠ بعد does لا نضيف s للفعل: {{Does she work?}} وليس Does she works.</p>
<p><b>ظروف التكرار</b> (تأتي قبل الفعل الأساسي وبعد to be): {{always, usually, often, sometimes, never}}. [[She always smiles. / He is never late.]]</p>`,
q:[`She ___ to school by bus.|go|goes|going|1`,`They ___ coffee in the morning.|doesn't drink|don't drink|doesn't drinks|1`,`___ he play football?|Do|Does|Is|1`,`My father ___ in a bank.|work|works|working|1`,`I ___ late. (0%)|always am|never am|am never|2`]}}
);

UNITS.push(
{l:'A2',i:'🛒',t:'التسوق والمال',
v:`buy|يشتري|I want to buy a shirt.
sell|يبيع|They sell fresh fruit.
price|سعر|What is the price?
cheap|رخيص|This bag is cheap.
expensive|غالٍ|That watch is expensive.
money|مال|I have no money.
cash|نقد|Do you pay by cash or card?
card|بطاقة|Can I pay by card?
change|الباقي / غيّر|Keep the change.
discount|خصم|There is a 20% discount.
size|مقاس|What size are you?
try on|يجرّب (ملابس)|Can I try on this jacket?
receipt|إيصال|Keep your receipt.
customer|زبون|The customer is waiting.
shopping|تسوق|I go shopping on Thursday.
pay|يدفع|I pay at the cashier.
cost|يكلّف|How much does it cost?
bill|فاتورة|Can I have the bill, please?
supermarket|سوبرماركت|The supermarket is open late.
bargain|صفقة رابحة / يساوم|This is a real bargain!`,
g:{t:'How much / How many و can / can\'t',h:`<p>{{How much}} لغير المعدود والسعر، {{How many}} للمعدود: [[How much is this shirt? / How much water do you drink? / How many apples do you want?]]</p>
<p>{{some}} في الإثبات و{{any}} في النفي والسؤال: [[I have some money. / I don't have any money. / Do you have any bread?]]</p>
<p><b>can</b> للقدرة والإذن والطلب. الفعل بعده دائماً بدون to وبدون s: [[I can swim. / She can't drive. / Can I try this on? / Can you help me?]]</p>
<p>طلب مهذب: {{Could I have the bill, please?}} ، {{I'd like a kilo of rice.}} (I'd like = I would like).</p>`,
q:[`___ money do you have?|How many|How much|How long|1`,`I don't have ___ cash.|some|any|a|1`,`She ___ speak three languages.|cans|can|can to|1`,`___ I pay by card?|Can|Do|Am|0`,`How ___ eggs do we need?|much|many|more|1`]}},

{l:'A2',i:'🩺',t:'الصحة والجسم',
v:`head|رأس|My head hurts.
eye|عين|She has brown eyes.
ear|أذن|He has a pain in his ear.
nose|أنف|My nose is blocked.
mouth|فم|Open your mouth.
tooth|سن|I have a toothache.
hand|يد|Wash your hands.
leg|ساق|My leg is broken.
stomach|معدة|I have a stomachache.
back|ظهر|My back hurts.
doctor|طبيب|I need to see a doctor.
medicine|دواء|Take this medicine twice a day.
pharmacy|صيدلية|The pharmacy is open 24 hours.
fever|حمى|He has a high fever.
cough|سعال|I have a bad cough.
headache|صداع|I have a headache.
sick|مريض|She is sick today.
healthy|صحي|Fruit is healthy.
rest|راحة / يرتاح|You need to rest.
appointment|موعد|I have a doctor's appointment.
hurt|يؤلم|My foot hurts.
feel|يشعر|I feel better now.`,
g:{t:'الأمر والنصيحة (should / imperatives)',h:`<p><b>الأمر:</b> نستخدم الفعل وحده، وللنهي {{Don't}} + فعل: [[Take this medicine. / Drink more water. / Don't eat too much sugar.]]</p>
<p><b>النصيحة بـ should:</b> {{should}} + فعل بدون to: [[You should see a doctor. / You shouldn't stay up late. / Should I take a rest?]]</p>
<p><b>أسئلة الصحة:</b> {{What's the matter?}} ما الأمر؟ ، {{What's wrong?}} ، {{How do you feel?}} ، وللإجابة: {{I have a headache.}} / {{My back hurts.}} / {{I feel dizzy.}}</p>
<p>عبارات مفيدة عند الطبيب: [[I've had a fever since yesterday. / Is it serious? / How often should I take it?]]</p>`,
q:[`You ___ drink more water.|should|should to|shoulds|0`,`___ eat too much sugar!|Not|Don't|No|1`,`I have a ___. (pain in the head)|headache|headhurt|headpain|0`,`You ___ stay up late. (advice against)|should|shouldn't|don't should|1`]}},

{l:'A2',i:'☀️',t:'الطقس والفصول',
v:`weather|طقس|The weather is nice today.
sunny|مشمس|It is sunny and hot.
cloudy|غائم|It is cloudy this morning.
rain|مطر|We need rain.
windy|عاصف / رياح|It is very windy.
snow|ثلج|It snows in the mountains.
storm|عاصفة|A storm is coming.
hot|حار|It is hot in summer.
cold|بارد|Winter is cold.
warm|دافئ|It's warm in spring.
cool|معتدل البرودة|The evening is cool.
temperature|درجة الحرارة|The temperature is 40 degrees.
season|فصل|Which season do you like?
summer|الصيف|Summer is very hot here.
winter|الشتاء|I love winter.
spring|الربيع|Flowers grow in spring.
autumn|الخريف|Leaves fall in autumn.
forecast|توقعات الطقس|What's the forecast for tomorrow?
umbrella|مظلة|Take an umbrella.
dust|غبار|There is a lot of dust today.`,
g:{t:'المضارع المستمر Present Continuous',h:`<p>نستخدمه لما يحدث <b>الآن</b> أو في هذه الفترة: [[It is raining now. / I am studying English these days.]]</p>
<p><b>الصيغة:</b> {{am / is / are}} + الفعل + {{ing}}</p>
<table class=tb dir=ltr><tr><td>play → playing</td><td>عادي</td></tr><tr><td>make → making</td><td>نحذف e</td></tr><tr><td>run → running</td><td>نضاعف الحرف الأخير</td></tr><tr><td>lie → lying</td><td>ie → y</td></tr></table>
<p>النفي والسؤال: [[She isn't sleeping. / Are they working? / What are you doing?]]</p>
<p>⚠ أفعال الحالة لا تأتي عادةً بصيغة ing: {{know, like, love, want, need, understand}}. نقول {{I know the answer}} وليس I am knowing.</p>
<p><b>الفرق:</b> {{I drink tea every day}} (عادة) ≠ {{I am drinking tea now}} (الآن).</p>`,
q:[`Look! It ___.|rain|rains|is raining|2`,`They ___ football now.|are playing|play|plays|0`,`I ___ the answer.|am knowing|know|knowing|1`,`She ___ tea every morning.|drinks|is drinking|drinking|0`,`What ___ you doing?|is|are|do|1`]}},

{l:'A2',i:'✈️',t:'السفر والمواصلات',
v:`travel|يسافر|I love to travel.
trip|رحلة|It was a great trip.
ticket|تذكرة|I bought a ticket.
passport|جواز سفر|Show your passport.
airport|مطار|The airport is busy.
flight|رحلة جوية|Our flight leaves at ten.
train|قطار|The train is late.
bus|حافلة|I take the bus to work.
taxi|سيارة أجرة|Let's take a taxi.
station|محطة|Where is the train station?
luggage|أمتعة|My luggage is heavy.
hotel|فندق|We stayed in a nice hotel.
reservation|حجز|I have a reservation.
map|خريطة|Look at the map.
left|يسار|Turn left.
right|يمين|Turn right.
straight|مباشرة|Go straight ahead.
arrive|يصل|We arrive at noon.
leave|يغادر|The bus leaves at eight.
miss|يفوّت|I missed the train.
delay|تأخير|There is a delay.
visa|تأشيرة|Do I need a visa?`,
g:{t:'الماضي البسيط Past Simple',h:`<p>للأحداث التي انتهت في الماضي: [[I visited Jeddah last year. / We arrived yesterday.]]</p>
<p><b>الأفعال المنتظمة:</b> نضيف {{ed}}: work → worked ، live → lived ، study → studied ، stop → stopped</p>
<p><b>الأفعال الشاذة</b> (يجب حفظها): go → {{went}} ، see → {{saw}} ، buy → {{bought}} ، eat → {{ate}} ، have → {{had}} ، take → {{took}} ، come → {{came}} (انظر قائمة الأفعال الشاذة في تبويب «أدوات»).</p>
<p><b>النفي والسؤال</b> بـ {{did}} والفعل يرجع للأصل: [[I didn't go to school. / Did you see him? / Where did they stay?]]</p>
<p>⚠ نقول {{Did you go?}} وليس Did you went. الماضي يظهر مرة واحدة فقط في الجملة.</p>
<p>مع to be: {{was}} (I, he, she, it) و{{were}} (you, we, they). [[I was tired. / They were late.]]</p>
<p>كلمات الماضي: {{yesterday, last week, two days ago, in 2020}}</p>`,
q:[`I ___ to Makkah last year.|go|went|goed|1`,`___ you see the match yesterday?|Did|Do|Were|0`,`She didn't ___ the bus.|miss|missed|misses|0`,`We ___ at the hotel two hours ago.|arrive|arrived|arrives|1`,`They ___ very tired.|was|were|are|1`]}},

{l:'A2',i:'💼',t:'العمل والمهن',
v:`job|وظيفة|I have a new job.
work|عمل|I start work at eight.
office|مكتب|She works in an office.
manager|مدير|The manager is in a meeting.
employee|موظف|Every employee gets a bonus.
engineer|مهندس|My brother is an engineer.
teacher|معلم|The teacher is kind.
nurse|ممرض|The nurse helps patients.
driver|سائق|He is a taxi driver.
farmer|مزارع|The farmer grows dates.
lawyer|محامٍ|The lawyer is very smart.
salary|راتب|The salary is good.
meeting|اجتماع|We have a meeting at ten.
boss|رئيس العمل|My boss is fair.
colleague|زميل عمل|My colleague helps me.
interview|مقابلة عمل|I have an interview tomorrow.
skill|مهارة|Communication is an important skill.
experience|خبرة|She has five years of experience.
apply|يتقدم للوظيفة|I want to apply for this job.
retire|يتقاعد|He will retire next year.`,
g:{t:'الصفات الأقوى والتعبير عن المهنة',h:`<p>للسؤال عن المهنة: [[What do you do? — I'm an engineer. / What does she do? — She's a nurse.]]</p>
<p>قبل المهنة نضع {{a / an}}: [[He is a doctor. / She is an engineer.]]</p>
<p><b>الحروف:</b> {{work for}} a company ، {{work as}} a driver ، {{work in}} a bank/hospital ، {{good at}} math ، {{interested in}} science.</p>
<p><b>التعبير عن الخبرة:</b> [[I have been a teacher for 5 years. (B1) / I worked in a shop last summer.]]</p>
<p><b>في المقابلة:</b> [[Tell me about yourself. / I'm good at working in a team. / I'm looking for a job in marketing.]]</p>`,
q:[`She works ___ a nurse.|for|as|at|1`,`He is good ___ math.|in|at|on|1`,`I work ___ a big company.|for|as|about|0`,`My father is ___ engineer.|a|an|the|1`]}},

{l:'A2',i:'⚽',t:'الهوايات ووقت الفراغ',
v:`hobby|هواية|My hobby is drawing.
football|كرة قدم|He plays football every Friday.
swim|يسبح|I swim in summer.
draw|يرسم|She likes to draw.
music|موسيقى|I listen to music on the bus.
photo|صورة|Take a photo of us.
game|لعبة|We play video games.
travel|يسافر|They love to travel.
cook|يطبخ|I love to cook.
garden|يزرع حديقة|He gardens on weekends.
fishing|صيد السمك|We go fishing at the sea.
camping|تخييم|Camping in the desert is fun.
reading|قراءة|Reading is my favorite.
cinema|سينما|Let's go to the cinema.
free time|وقت الفراغ|What do you do in your free time?
weekend|عطلة نهاية الأسبوع|Have a nice weekend!
enjoy|يستمتع|I enjoy walking.
prefer|يفضّل|I prefer tea to coffee.
boring|ممل|The film was boring.
exciting|مثير|The match was exciting.`,
g:{t:'like / love / hate + ing وتعبيرات التفضيل',h:`<p>بعد أفعال الحب والكره نستخدم الفعل + {{ing}} (أو to + فعل أحياناً): [[I like swimming. / She loves cooking. / He hates waiting.]]</p>
<p>{{enjoy}} و{{don't mind}} و{{finish}} دائماً + ing: [[I enjoy reading. / I don't mind waiting.]]</p>
<p>التفضيل: [[I prefer tea to coffee. / I'd rather stay home. / What kind of music do you like?]]</p>
<p>الصفات التي تنتهي بـ {{ing}} تصف الشيء (boring film)، وبـ {{ed}} تصف شعورك (I am bored). [[The game is exciting. I am excited.]]</p>
<p>الدعوة: [[Do you want to come? / Would you like to join us? / Let's go to the park!]]</p>`,
q:[`I enjoy ___ football.|play|playing|to play|1`,`She is ___ in art.|interesting|interested|interest|1`,`The film was ___.|bored|boring|bore|1`,`I ___ tea to coffee.|prefer|like more|rather|0`]}},

{l:'A2',i:'🗓️',t:'الخطط والمستقبل',
v:`plan|خطة|What is your plan?
future|مستقبل|I think about the future.
tomorrow|غداً|I'll call you tomorrow.
next week|الأسبوع القادم|I'm traveling next week.
next year|السنة القادمة|We will move next year.
soon|قريباً|See you soon!
later|لاحقاً|Call me later.
dream|حلم|My dream is to be a doctor.
goal|هدف|My goal is to learn English.
decide|يقرر|I decided to study abroad.
hope|يأمل|I hope you pass.
expect|يتوقع|I expect good results.
promise|يعد / وعد|I promise to help you.
prepare|يستعد|I'm preparing for the exam.
invite|يدعو|I'd like to invite you.
wedding|حفل زفاف|The wedding is next month.
holiday|إجازة|The holiday starts Thursday.
university|جامعة|She'll go to university.
graduate|يتخرج|He'll graduate in June.
maybe|ربما|Maybe it will rain.`,
g:{t:'المستقبل: will / going to / present continuous',h:`<p><b>will</b> + فعل: قرار لحظي، وعد، توقع: [[I'll help you. / I will call you tomorrow. / It will rain tonight.]]</p>
<p><b>be going to</b> + فعل: خطة مسبقة أو شيء واضح أنه سيحدث: [[I'm going to study medicine. / Look at those clouds! It's going to rain.]]</p>
<p><b>Present continuous</b> لموعد مرتب: [[I'm meeting Ali at 5. / We're flying to Dubai on Sunday.]]</p>
<p>النفي: {{won't}} = will not ، {{I'm not going to}}.</p>
<p>⚠ بعد will لا نضع to: {{I will go}} وليس I will to go.</p>
<p>كلمات: {{tomorrow, next week, soon, tonight, in two days}}.</p>`,
q:[`The phone is ringing. I ___ answer it.|will|am going|do|0`,`I ___ visit my uncle this weekend. (planned)|will|am going to|going|1`,`Look at the sky! It ___ rain.|will|is going to|goes|1`,`I ___ to go.|will|will to|am will|0`]}},

{l:'A2',i:'⚖️',t:'المقارنة',
v:`tall|طويل|He is tall.
short|قصير|The line is short.
fast|سريع|A fast car.
slow|بطيء|A slow bus.
heavy|ثقيل|This box is heavy.
light|خفيف|My bag is light.
easy|سهل|English is easy.
difficult|صعب|The exam is difficult.
cheap|رخيص|Cheap and good.
expensive|غالٍ|It is too expensive.
beautiful|جميل|A beautiful city.
interesting|مثير للاهتمام|An interesting story.
important|مهم|Health is important.
famous|مشهور|He is a famous player.
safe|آمن|This area is safe.
dangerous|خطير|The road is dangerous.
busy|مشغول / مزدحم|I'm busy today.
quiet|هادئ|The village is quiet.
young|شاب|He is young.
old|عجوز / قديم|My grandfather is old.`,
g:{t:'المقارنة والتفضيل',h:`<p><b>الصفة القصيرة</b> (مقطع واحد): {{er}} للمقارنة و{{the ...est}} للأعلى: [[tall → taller → the tallest / fast → faster → the fastest]]</p>
<p>المقارنة بـ {{than}}: [[Ali is taller than Omar. / This car is faster than that one.]]</p>
<p><b>الصفة الطويلة</b> (مقطعان فأكثر): {{more}} / {{the most}}: [[beautiful → more beautiful → the most beautiful / expensive → more expensive]]</p>
<p>صفات شاذة: [[good → better → the best / bad → worse → the worst / far → farther → the farthest]]</p>
<p>الحرف الأخير y يصبح ier: {{easy → easier → the easiest}} ، وتضاعف الحرف: {{big → bigger → the biggest}}.</p>
<p><b>المساواة:</b> {{as ... as}}: [[He is as tall as his father. / It's not as cold as yesterday.]]</p>`,
q:[`This book is ___ than that one.|interesting|more interesting|most interesting|1`,`Mount Everest is ___ mountain in the world.|the higher|the highest|highest|1`,`Today is ___ than yesterday. (good)|gooder|better|best|1`,`He is as ___ as his brother.|tall|taller|tallest|0`,`Khartoum is ___ than my village. (big)|bigger|more big|biggest|0`]}}
);
