import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/extra.dart';
import '../core/models.dart';
import '../services/speech.dart';
import '../state.dart';
import 'lesson_runner.dart';
import 'practice.dart';
import 'quiz_block.dart';

List<Q> _qs(List l) => [for (final q in l) Q.fromJson(q as Map)];

class ExamPrepTab extends ConsumerWidget {
  const ExamPrepTab({super.key});

  Widget _card(BuildContext c, String icon, String title, String sub, VoidCallback onTap) => Card(
        elevation: 0,
        color: Theme.of(c).colorScheme.surfaceContainerHighest,
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: Text(icon, style: const TextStyle(fontSize: 30)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_left),
          onTap: onTap,
        ),
      );

  void _go(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prep = ref.watch(prepProvider);
    return prep.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => const Center(child: Text('تعذر تحميل المحتوى')),
      data: (p) => ListView(padding: const EdgeInsets.all(14), children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
              'تحضير IELTS و TOEFL: محتوى تدريبي أصلي مجاني. لا يمثل أسئلة الاختبار الرسمية، فاستعمل معه المواد الرسمية المجانية.',
              style: TextStyle(fontSize: 14)),
        ),
        _card(context, '🧭', 'الاستراتيجيات وخطة 8 أسابيع', 'شكل الاختبارين وأفضل أساليب الحل',
            () => _go(context, StrategyPage(p['strategy'] as List))),
        _card(context, '🎓', 'مفردات أكاديمية (${(p['vocab'] as List).length})',
            'كلمات تتكرر في القراءة والكتابة', () {
          final words = [for (final w in p['vocab'] as List) Word.fromJson(w as Map)];
          final f = ExerciseFactory(words, const []);
          final ex = <Exercise>[
            for (final w in words.take(12)) f.mcqEnAr(w, ''),
            for (final w in words.take(6)) f.mcqArEn(w, ''),
          ];
          _go(
              context,
              _VocabPicker(words, (list) {
                final ff = ExerciseFactory(words, const []);
                final e = <Exercise>[
                  for (final w in list) ff.mcqEnAr(w, ''),
                  for (final w in list.take(6)) ff.mcqArEn(w, ''),
                ];
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => LessonRunner(RunConfig(
                            id: 'ielts-vocab-${list.first.en}:test',
                            title: 'مفردات أكاديمية',
                            kind: RunKind.lesson,
                            exercises: e,
                            unitId: 'ielts',
                            introWords: list))));
              }, ex.length));
        }),
        _card(context, '📖', 'القراءة (${(p['reading'] as List).length} نصوص)',
            'نصوص أكاديمية مع True/False/Not Given وأسئلة اختيار',
            () => _go(context, ReadingListPage(p['reading'] as List))),
        _card(context, '🎧', 'الاستماع (${(p['listening'] as List).length})',
            'استمع بصوت بطيء ثم أجب عن الأسئلة',
            () => _go(context, ListeningListPage(p['listening'] as List))),
        _card(context, '✍️', 'الكتابة', 'مواضيع Task 1 و Task 2 ومؤقت وقائمة تقييم ذاتي',
            () => _go(context, WritingListPage(p['writing'] as List, p['phrases'] as List))),
        _card(context, '🗣️', 'المحادثة', 'أسئلة Part 1 و 2 و 3 مع مؤقت التحضير والكلام',
            () => _go(context, SpeakingListPage(p['speaking'] as List))),
        _card(context, '🔗', 'عبارات الربط والكتابة', 'قوائم عبارات جاهزة للمقال والمحادثة',
            () => _go(context, PhraseBankPage(p['phrases'] as List))),
      ]),
    );
  }
}

class _VocabPicker extends StatelessWidget {
  final List<Word> words;
  final void Function(List<Word>) onPick;
  final int n;
  const _VocabPicker(this.words, this.onPick, this.n);
  @override
  Widget build(BuildContext context) {
    const size = 15;
    final groups = <List<Word>>[
      for (var i = 0; i < words.length; i += size)
        words.sublist(i, i + size > words.length ? words.length : i + size)
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('مفردات أكاديمية')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        for (var i = 0; i < groups.length; i++)
          ListTile(
            title: Text('المجموعة ${i + 1}'),
            subtitle: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(groups[i].take(5).map((w) => w.en).join(', ') + ' ...')),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => onPick(groups[i]),
          ),
      ]),
    );
  }
}

class StrategyPage extends StatelessWidget {
  final List items;
  const StrategyPage(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الاستراتيجيات')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (final m in items) ...[
            Text(m['t'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(m['b'], style: const TextStyle(fontSize: 16, height: 1.6)),
            const SizedBox(height: 20),
          ]
        ]),
      );
}

class ReadingListPage extends StatelessWidget {
  final List items;
  const ReadingListPage(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('القراءة')),
        body: ListView(padding: const EdgeInsets.all(14), children: [
          for (final m in items)
            ListTile(
              title: Directionality(textDirection: TextDirection.ltr, child: Text(m['title'])),
              subtitle: Text('${(m['qs'] as List).length} أسئلة'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ReadingPage(m as Map))),
            ),
        ]),
      );
}

class ReadingPage extends ConsumerWidget {
  final Map m;
  const ReadingPage(this.m, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text('قراءة')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Directionality(
              textDirection: TextDirection.ltr,
              child: Text(m['title'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
          const SizedBox(height: 10),
          Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(m['text'], style: const TextStyle(fontSize: 17, height: 1.6))),
          const Divider(height: 30),
          QuizBlock(_qs(m['qs'] as List), (c, t) async {
            await ref.read(dbProvider).addXp(c * 10);
            await ref.read(appProvider.notifier).refresh();
          }),
        ]),
      );
}

class ListeningListPage extends StatelessWidget {
  final List items;
  const ListeningListPage(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الاستماع')),
        body: ListView(padding: const EdgeInsets.all(14), children: [
          for (final m in items)
            ListTile(
              title: Directionality(textDirection: TextDirection.ltr, child: Text(m['title'])),
              subtitle: Text('${(m['qs'] as List).length} أسئلة'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ListeningPage(m as Map))),
            ),
        ]),
      );
}

class ListeningPage extends ConsumerStatefulWidget {
  final Map m;
  const ListeningPage(this.m, {super.key});
  @override
  ConsumerState<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends ConsumerState<ListeningPage> {
  bool show = false;
  late final SpeechService _sp;

  @override
  void initState() {
    super.initState();
    _sp = ref.read(speechProvider);
  }

  @override
  void dispose() {
    _sp.stopSpeak();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sp = ref.read(speechProvider);
    final text = widget.m['text'] as String;
    return Scaffold(
      appBar: AppBar(title: const Text('استماع')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Directionality(
            textDirection: TextDirection.ltr,
            child: Text(widget.m['title'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton.icon(
              onPressed: () => sp.speak(text, rate: 0.34),
              icon: const Icon(Icons.play_arrow),
              label: const Text('تشغيل')),
          FilledButton.tonalIcon(
              onPressed: () => sp.speak(text, rate: 0.24),
              icon: const Icon(Icons.slow_motion_video),
              label: const Text('أبطأ')),
          OutlinedButton.icon(
              onPressed: sp.stopSpeak, icon: const Icon(Icons.stop), label: const Text('إيقاف')),
        ]),
        const SizedBox(height: 6),
        const Text('استمع أكثر من مرة قبل إظهار النص.'),
        SwitchListTile(
            title: const Text('إظهار النص بعد الاستماع'),
            value: show,
            onChanged: (v) => setState(() => show = v)),
        if (show)
          Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(text, style: const TextStyle(fontSize: 16, height: 1.6))),
        const Divider(height: 30),
        QuizBlock(_qs(widget.m['qs'] as List), (c, t) async {
          await ref.read(dbProvider).addXp(c * 10);
          await ref.read(appProvider.notifier).refresh();
        }),
      ]),
    );
  }
}

class PhraseBankPage extends ConsumerWidget {
  final List items;
  const PhraseBankPage(this.items, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sp = ref.read(speechProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('عبارات الربط والكتابة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final g in items) ...[
          Text(g['t'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          for (final s in g['items'] as List)
            ListTile(
              dense: true,
              title: Directionality(textDirection: TextDirection.ltr, child: Text(s as String)),
              trailing: const Icon(Icons.volume_up_rounded, size: 20),
              onTap: () => sp.speak(s.replaceAll('...', '')),
            ),
          const SizedBox(height: 10),
        ]
      ]),
    );
  }
}

class WritingListPage extends StatelessWidget {
  final List items, phrases;
  const WritingListPage(this.items, this.phrases, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الكتابة')),
        body: ListView(padding: const EdgeInsets.all(14), children: [
          for (final m in items)
            ListTile(
              leading: Text(m['type'], style: const TextStyle(fontWeight: FontWeight.w800)),
              title: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(m['q'], maxLines: 2, overflow: TextOverflow.ellipsis)),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => WritingPage(m as Map, phrases))),
            ),
        ]),
      );
}

class WritingPage extends ConsumerStatefulWidget {
  final Map m;
  final List phrases;
  const WritingPage(this.m, this.phrases, {super.key});
  @override
  ConsumerState<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends ConsumerState<WritingPage> {
  final ctrl = TextEditingController();
  Timer? timer;
  int secs = 0;
  final checks = List<bool>.filled(7, false);
  static const checklist = [
    'أجبت عن السؤال المطلوب بالضبط',
    'عندي مقدمة وفقرات وخاتمة واضحة',
    'كل فقرة فيها فكرة رئيسية ودليل أو مثال',
    'استخدمت أدوات ربط متنوعة (However, Moreover...)',
    'راجعت الأزمنة والإملاء وأدوات التعريف',
    'عدد الكلمات مناسب (150 للمهمة 1، 250 للمهمة 2)',
    'جمل متنوعة الطول ومفردات غير مكررة',
  ];

  int get words => ctrl.text.trim().isEmpty ? 0 : ctrl.text.trim().split(RegExp(r'\s+')).length;
  int get target => (widget.m['type'] as String).contains('Task 1') ? 150 : 250;

  @override
  void dispose() {
    timer?.cancel();
    ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    if (timer != null) {
      timer!.cancel();
      timer = null;
    } else {
      timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => secs++));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(title: Text(widget.m['type'])),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Directionality(
            textDirection: TextDirection.ltr,
            child: Text(widget.m['q'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        const SizedBox(height: 12),
        Row(children: [
          Text('⏱ $mm:$ss', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(width: 12),
          OutlinedButton(onPressed: _toggle, child: Text(timer == null ? 'ابدأ المؤقت' : 'إيقاف')),
          const Spacer(),
          Text('$words / $target كلمة'),
        ]),
        const SizedBox(height: 10),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: ctrl,
            minLines: 10,
            maxLines: 22,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
                border: OutlineInputBorder(), hintText: 'Write your answer here...'),
          ),
        ),
        const SizedBox(height: 6),
        const Text('كتابتك تبقى على جهازك ولا تُحفظ ولا تُرسل.', style: TextStyle(fontSize: 12)),
        const SizedBox(height: 14),
        const Text('قيّم نفسك:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        for (var i = 0; i < checklist.length; i++)
          CheckboxListTile(
              dense: true,
              title: Text(checklist[i]),
              value: checks[i],
              onChanged: (v) => setState(() => checks[i] = v ?? false)),
        Text('${checks.where((e) => e).length} من ${checklist.length}',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (widget.m['model'] is String && (widget.m['model'] as String).isNotEmpty)
          ExpansionTile(
            title: const Text('نموذج إجابة وتحليله', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('اكتب إجابتك أولاً ثم قارن'),
            children: [
              Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(widget.m['model'] as String, style: const TextStyle(fontSize: 16, height: 1.6))),
              const SizedBox(height: 10),
              const Text(
                  'لماذا هذا النموذج جيد (حسب معايير IELTS):\n'
                  '• الإجابة عن السؤال: يوضح الرأي من المقدمة ويبقى عليه حتى النهاية.\n'
                  '• الترابط: فقرة لكل فكرة، وعبارات ربط مثل However و In addition و In conclusion.\n'
                  '• المفردات: كلمات متنوعة بدون تكرار ممل، مع أمثلة محددة.\n'
                  '• القواعد: جمل بسيطة ومركبة بلا أخطاء، وأزمنة صحيحة.\n'
                  'قارن: هل عندك رأي واضح؟ هل لكل فقرة مثال؟ هل راجعت الأخطاء؟',
                  style: TextStyle(height: 1.6)),
              const SizedBox(height: 10),
            ],
          ),
        OutlinedButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => PhraseBankPage(widget.phrases))),
            child: const Text('افتح عبارات الربط')),
      ]),
    );
  }
}

class SpeakingListPage extends StatelessWidget {
  final List items;
  const SpeakingListPage(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المحادثة')),
        body: ListView(padding: const EdgeInsets.all(14), children: [
          for (final m in items)
            ListTile(
              leading: Text(m['part'], style: const TextStyle(fontWeight: FontWeight.w800)),
              title: Text(m['topic']),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => SpeakingPage(m as Map))),
            ),
        ]),
      );
}

class SpeakingPage extends ConsumerStatefulWidget {
  final Map m;
  const SpeakingPage(this.m, {super.key});
  @override
  ConsumerState<SpeakingPage> createState() => _SpeakingPageState();
}

class _SpeakingPageState extends ConsumerState<SpeakingPage> {
  Timer? timer;
  int left = 0;
  String phase = 'idle';
  final checks = List<bool>.filled(5, false);
  static const checklist = [
    'تكلمت بدون توقف طويل',
    'أعطيت أسباباً وأمثلة',
    'استخدمت أزمنة متنوعة',
    'نطقت الكلمات بوضوح',
    'غطيت كل نقاط البطاقة',
  ];

  bool get isPart2 => widget.m['part'] == 'Part 2';

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _run(String ph, int secs, VoidCallback after) {
    timer?.cancel();
    setState(() {
      phase = ph;
      left = secs;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => left--);
      if (left <= 0) {
        t.cancel();
        after();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sp = ref.read(speechProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.m['part']}: ${widget.m['topic']}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Directionality(
            textDirection: TextDirection.ltr,
            child: Text(widget.m['q'], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.5))),
        const SizedBox(height: 10),
        OutlinedButton.icon(
            onPressed: () => sp.speak(widget.m['q']),
            icon: const Icon(Icons.volume_up),
            label: const Text('اسمع السؤال')),
        const SizedBox(height: 16),
        if (isPart2) ...[
          if (phase == 'idle')
            FilledButton(
                onPressed: () => _run('prep', 60, () => _run('talk', 120, () => setState(() => phase = 'done'))),
                child: const Padding(padding: EdgeInsets.all(10), child: Text('ابدأ: دقيقة تحضير ثم دقيقتان كلام')))
          else if (phase == 'prep')
            Center(child: Text('تحضير: $left ث', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)))
          else if (phase == 'talk')
            Center(child: Text('تحدث الآن: $left ث', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.red.shade700)))
          else
            const Center(child: Text('انتهى الوقت', style: TextStyle(fontSize: 22))),
        ] else ...[
          if (phase == 'idle')
            FilledButton(
                onPressed: () => _run('talk', 40, () => setState(() => phase = 'done')),
                child: const Padding(padding: EdgeInsets.all(10), child: Text('ابدأ الإجابة (40 ثانية)')))
          else if (phase == 'talk')
            Center(child: Text('تحدث الآن: $left ث', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.red.shade700)))
          else
            const Center(child: Text('انتهى الوقت', style: TextStyle(fontSize: 22))),
        ],
        const SizedBox(height: 12),
        if (phase != 'idle')
          TextButton(onPressed: () { timer?.cancel(); setState(() => phase = 'idle'); }, child: const Text('إعادة')),
        const Divider(height: 28),
        const Text('قيّم نفسك:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        for (var i = 0; i < checklist.length; i++)
          CheckboxListTile(
              dense: true,
              title: Text(checklist[i]),
              value: checks[i],
              onChanged: (v) => setState(() => checks[i] = v ?? false)),
        const Text('نصيحة: سجّل صوتك بتطبيق التسجيل في هاتفك واستمع لنفسك.', style: TextStyle(fontSize: 13)),
      ]),
    );
  }
}
