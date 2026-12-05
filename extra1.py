X=[]
def U(l,i,t,v,gt,gh,q): X.append({'l':l,'i':i,'t':t,'v':v.strip(),'g':{'t':gt,'h':gh.strip(),'q':[x for x in q.strip().split('\n')]}})

U('A2','✈️','في المطار','''passport|جواز سفر|Please show your passport.
ticket|تذكرة|I bought a ticket online.
boarding pass|بطاقة صعود الطائرة|Here is my boarding pass.
luggage|أمتعة|My luggage is heavy.
suitcase|حقيبة سفر|She packed a small suitcase.
flight|رحلة جوية|The flight is at six.
gate|بوابة|Go to gate twelve.
departure|مغادرة|Departures are on the first floor.
arrival|وصول|The arrival time is ten o'clock.
delay|تأخير|There is a delay of one hour.
customs|الجمارك|We waited at customs.
security check|تفتيش أمني|The security check is slow.
window seat|مقعد بجانب النافذة|I want a window seat.
check in|يسجّل الوصول|You can check in online.
take off|تقلع الطائرة|The plane takes off at noon.
land|تهبط|We land in Dubai at five.''','الماضي المستمر Past Continuous','''<p>نستخدمه لحدث كان <b>مستمراً</b> في لحظة معينة في الماضي.</p>
<p><b>الصيغة:</b> {{was / were}} + الفعل + ing: [[I was waiting at the gate. / They were sleeping on the plane.]]</p>
<p>نستخدمه مع الماضي البسيط: الحدث الطويل مستمر والقصير يقاطعه: {{I was reading when the phone rang.}}</p>
<table class=tb dir=ltr><tr><td>I / he / she / it</td><td>was</td><td>was walking</td></tr><tr><td>you / we / they</td><td>were</td><td>were walking</td></tr></table>''',
'''At 8 o'clock I ___ at the airport.|was waiting|waited|am waiting|0
They ___ when the announcement started.|was talking|were talking|talk|1
She was sleeping ___ the plane landed.|when|because|so|0
What ___ you doing at noon?|was|were|did|1
He ___ a book when I saw him.|was reading|were reading|reads|0
We ___ for the bus, so we missed the flight.|was waiting|were waiting|waited|1''')

U('A2','🏨','في الفندق','''reservation|حجز|I have a reservation.
single room|غرفة فردية|A single room, please.
double room|غرفة مزدوجة|We need a double room.
reception|الاستقبال|Ask at reception.
key card|بطاقة المفتاح|I lost my key card.
check out|يغادر الفندق|We check out at noon.
breakfast|فطور|Is breakfast included?
elevator|مصعد|The elevator is on the left.
floor|طابق|My room is on the third floor.
towel|منشفة|Can I have another towel?
air conditioning|تكييف|The air conditioning is not working.
Wi-Fi|إنترنت لاسلكي|What is the Wi-Fi password?
night|ليلة|We stay for three nights.
bill|الفاتورة|Can I have the bill, please?
quiet|هادئ|I want a quiet room.
view|إطلالة|The room has a sea view.''','أسئلة مهذبة Could / Would / May I','''<p>للطلب بأدب نستخدم {{Could I...? / Can I...? / May I...?}} وللعرض {{Would you like...?}}</p>
<p>[[Could I have a room with a view? / Would you like some tea? / May I see your passport?]]</p>
<p>الجواب المهذب: {{Of course. / Certainly. / Sorry, I can't.}}</p>
<p>⚠ لا نقول <i>Give me a key</i> للغرباء، نقول {{Could I have the key, please?}}</p>''',
'''___ I have a towel, please?|Could|Do|Am|0
___ you like some coffee?|Could|Would|Are|1
___ I see your passport?|May|Must|Will|0
Which one is more polite?|Give me water.|Could I have some water?|Water now.|1
Would you like ___ breakfast?|to|some|have|1
Answer: "Can I check in now?" - "___"|Of course.|I am fine.|At noon.|0''')

U('A2','🧭','السؤال عن الاتجاهات','''turn left|انعطف يساراً|Turn left at the corner.
turn right|انعطف يميناً|Turn right after the bank.
straight ahead|مباشرة إلى الأمام|Go straight ahead.
corner|زاوية|The shop is on the corner.
traffic light|إشارة المرور|Stop at the traffic light.
crossroads|تقاطع|Turn left at the crossroads.
bridge|جسر|Cross the bridge.
next to|بجانب|The bank is next to the hotel.
opposite|مقابل|The school is opposite the park.
between|بين|It is between the café and the shop.
near|قريب من|Is there a pharmacy near here?
far|بعيد|Is it far from here?
map|خريطة|Can you show me on the map?
lost|تائه|Excuse me, I am lost.
block|مبنى سكني / مجمع|Walk two blocks.
distance|مسافة|What is the distance to the station?''','حروف المكان والاتجاه','''<p><b>حروف المكان:</b> {{next to, opposite, between, behind, in front of, near}}</p>
<p><b>الاتجاه:</b> {{go straight, turn left, turn right, cross, take the second street}}</p>
<p>[[Excuse me, how can I get to the station? / Go straight and turn left. / It's opposite the bank.]]</p>
<p>الأمر بدون فاعل: {{Turn left.}} وليس You turn left (في الاتجاهات).</p>''',
'''Excuse me, how can I ___ to the station?|go|get|take|1
The bank is ___ the hotel. They are side by side.|next to|between|across|0
___ straight and turn left.|Going|Go|Goes|1
The café is ___ the bank and the shop.|between|next|opposite to|0
Is it ___ from here? - No, five minutes.|far|long|much|0
The school is ___ the park, on the other side of the road.|opposite|beside|behind|0''')
