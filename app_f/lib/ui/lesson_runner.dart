import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/models.dart';
import '../state.dart';
import 'exercise_view.dart';
import 'rich.dart';
import 'pron_sheet.dart';
import 'pron_review.dart';

enum RunKind { lesson, test, exam, placement }

class RunConfig {
  final String id, title, unitId;
  final RunKind kind;
  final List<Exercise> exercises;
  final List<Word> introWords;
  final String html;
  final int passPct;
  final void Function(int correct, int total)? onPlacement;
  const RunConfig(
      {required this.id,
      required this.title,
      required this.kind,
      required this.exercises,
      this.unitId = '',
      this.introWords = const [],
      this.html = '',
      this.passPct = 0,
      this.onPlacement});
}

class LessonRunner extends ConsumerStatefulWidget {
  final RunConfig cfg;
  const LessonRunner(this.cfg, {super.key});
  @override
  ConsumerState<LessonRunner> createState() => _LessonRunnerState();
}

class _LessonRunnerState extends ConsumerState<LessonRunner> {
  late List<Exercise> queue;
  int pos = 0;
  int correct = 0;
  int answered = 0;
  final retried = <Exercise>{}; // originals that were missed once
  final retryItems = <Exercise>{}; // the requeued second attempts
  bool introDone = false;
  bool finished = false;
  List<String> newBadges = [];
  int earnedXp = 0;
  int pct = 0;
  bool passed = true;

  RunConfig get cfg => widget.cfg;

  @override
  void initState() {
    super.initState();
    queue = [...cfg.exercises];
    introDone = cfg.introWords.isEmpty && cfg.html.isEmpty;
    _ensureIntroCards();
  }

  /// Adds the intro words as SRS cards one after another, then refreshes the due badge.
  Future<void> _ensureIntroCards() async {
    if (cfg.introWords.isEmpty) return;
    final db = ref.read(dbProvider);
    final notifier = ref.read(appProvider.notifier);
    for (final w in cfg.introWords) {
      await db.ensureCard(w.id, w.en, w.ar, w.ex, cfg.unitId);
    }
    if (mounted) await notifier.refresh();
  }

  Future<void> _answered(bool ok) async {
    final ex = queue[pos];
    final db = ref.read(dbProvider);
    await db.recordAnswer(ex.topic, ok);
    if (ex.cardId != null && !retryItems.contains(ex)) {
      await db.gradeCard(ex.cardId!, ok ? 4 : 1);
    }
    final isRetry = retryItems.contains(ex);
    final first = !isRetry;
    if (first) {
      answered++;
      if (ok) correct++;
    }
    if (isRetry && ok && ex.cardId != null) {
      await db.gradeCard(ex.cardId!, 3); // learned on the second try
    }
    if (!ok && first && cfg.kind == RunKind.lesson) {
      retried.add(ex);
      final again = ex.alt?.call() ?? ex; // ask it in a different form
      retryItems.add(again);
      queue.add(again);
    }
    if (pos + 1 >= queue.length) {
      await _finish();
    } else {
      setState(() => pos++);
    }
  }

  Future<void> _finish() async {
    pct = answered == 0 ? 0 : correct * 100 ~/ answered;
    if (cfg.kind == RunKind.placement) {
      cfg.onPlacement?.call(correct, answered);
      setState(() => finished = true);
      return;
    }
    final xp = correct * 10 + (cfg.kind == RunKind.lesson ? 5 : 25);
    final minPass = cfg.kind == RunKind.exam ? 75 : (cfg.kind == RunKind.test ? 70 : 0);
    passed = pct >= minPass;
    earnedXp = xp;
    final b = await ref.read(appProvider.notifier).finish(cfg.id, correct, answered,
        passPct: minPass, xp: xp);
    if (!mounted) return;
    setState(() {
      newBadges = b;
      finished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(cfg.title),
        leading: IconButton(
            icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(child: _content(context)),
    );
  }

  Widget _content(BuildContext context) {
    if (finished) return _result(context);
    if (!introDone) return _intro(context);
    if (queue.isEmpty) return const Center(child: Text('لا توجد تمارين'));
    final prog = pos / queue.length;
    return Column(children: [
      LinearProgressIndicator(value: prog, minHeight: 6),
      if (retryItems.contains(queue[pos]))
        Container(
            width: double.infinity,
            color: Colors.amber.withValues(alpha: 0.25),
            padding: const EdgeInsets.all(6),
            child: const Text('🔁 مراجعة سؤال أخطأت فيه قبل قليل',
                textAlign: TextAlign.center)),
      Expanded(child: ExerciseView(queue[pos], _answered, key: ValueKey('step_$pos'))),
    ]);
  }

  int introIdx = 0;

  Widget _intro(BuildContext context) {
    if (cfg.html.isNotEmpty) {
      return Column(children: [
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(18), child: RichBody(cfg.html))),
        Padding(
            padding: const EdgeInsets.all(18),
            child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                    onPressed: () => setState(() => introDone = true),
                    child: const Text('ابدأ التمارين', style: TextStyle(fontSize: 17))))),
      ]);
    }
    if (cfg.introWords.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => introDone = true);
      });
      return const Center(child: CircularProgressIndicator());
    }
    final w = cfg.introWords[introIdx.clamp(0, cfg.introWords.length - 1)];
    final last = introIdx == cfg.introWords.length - 1;
    final sp = ref.read(speechProvider);
    return Column(children: [
      LinearProgressIndicator(value: (introIdx + 1) / cfg.introWords.length, minHeight: 6),
      Expanded(
          child: Center(
              child: Padding(
        padding: const EdgeInsets.all(22),
        child: Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('كلمة جديدة ${introIdx + 1} / ${cfg.introWords.length}',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 18),
              Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(w.en,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800))),
              const SizedBox(height: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton.filled(
                    iconSize: 36,
                    onPressed: () => sp.speak(w.en),
                    icon: const Icon(Icons.volume_up_rounded)),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                    iconSize: 36,
                    tooltip: 'افحص نطقك',
                    onPressed: () => showPronSheet(context, w.en, ar: w.ar),
                    icon: const Icon(Icons.mic_rounded)),
              ]),
              const SizedBox(height: 14),
              Text(w.ar, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              if (w.ex.isNotEmpty) ...[
                const SizedBox(height: 18),
                InkWell(
                  onTap: () => sp.speak(w.ex),
                  child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(w.ex,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 17, fontStyle: FontStyle.italic))),
                ),
                if (w.exAr.isNotEmpty)
                  Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(w.exAr, textAlign: TextAlign.center)),
              ],
            ]),
          ),
        ),
      ))),
      Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            if (introIdx > 0)
              OutlinedButton(
                  onPressed: () {
                    setState(() => introIdx--);
                    sp.speak(cfg.introWords[introIdx].en);
                  },
                  child: const Text('السابق')),
            const Spacer(),
            FilledButton(
                onPressed: () {
                  if (last) {
                    setState(() => introDone = true);
                  } else {
                    setState(() => introIdx++);
                    sp.speak(cfg.introWords[introIdx].en);
                  }
                },
                child: Text(last ? 'ابدأ التمارين' : 'التالي')),
          ])),
    ]);
  }

  List<PronItem> _pronItems() {
    final seen = <String>{};
    final out = <PronItem>[];
    for (final w in cfg.introWords) {
      if (seen.add(w.en.toLowerCase())) out.add(PronItem(w.en, w.ar));
    }
    final letters = RegExp(r'[A-Za-z]');
    var sentences = 0;
    for (final e in cfg.exercises) {
      final t = e.speak;
      if (t == null || !letters.hasMatch(t) || sentences >= 6) continue;
      if (seen.add(t.toLowerCase())) {
        out.add(PronItem(t));
        sentences++;
      }
    }
    return out.length > 16 ? out.sublist(0, 16) : out;
  }

  Widget _result(BuildContext context) {
    final isPlacement = cfg.kind == RunKind.placement;
    final good = isPlacement || passed;
    final stars = pct >= 90 ? 3 : (pct >= 75 ? 2 : 1);
    return Center(
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(good ? '🎉' : '💪', style: const TextStyle(fontSize: 70)),
              const SizedBox(height: 8),
              Text(
                  isPlacement
                      ? 'انتهى اختبار تحديد المستوى'
                      : (good ? 'أحسنت! أنهيت الدرس' : 'لم تنجح هذه المرة'),
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 10),
              Text('الدقة: $pct%  (${correct} من $answered)', style: const TextStyle(fontSize: 18)),
              if (good && !isPlacement)
                Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('⭐' * stars, style: const TextStyle(fontSize: 34))),
              if (!isPlacement && earnedXp > 0)
                Text('+$earnedXp نقطة خبرة', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              if (!good)
                Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                        cfg.kind == RunKind.exam ? 'تحتاج 75% على الأقل. راجع الوحدات وأعد المحاولة.' : 'تحتاج 70% على الأقل لفتح الوحدة التالية. أعد المحاولة.',
                        textAlign: TextAlign.center)),
              for (final b in newBadges)
                Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text('${badgeInfo[b]?[0] ?? '🏅'} وسام جديد: ${badgeInfo[b]?[1] ?? b}',
                        style: const TextStyle(fontSize: 17))),
              if (cfg.kind == RunKind.lesson && _pronItems().isNotEmpty)
                Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: OutlinedButton.icon(
                        icon: const Icon(Icons.mic),
                        label: const Text('تمرين نطق كلمات الدرس'),
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PronReviewScreen(title: cfg.title, items: _pronItems()))))),
              const SizedBox(height: 24),
              FilledButton(
                  onPressed: () => Navigator.pop(context, pct),
                  child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 6),
                      child: Text('متابعة', style: TextStyle(fontSize: 17)))),
            ])));
  }
}
