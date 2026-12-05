import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/extra.dart';
import '../core/models.dart';
import '../state.dart';

class MemoryGamePage extends ConsumerStatefulWidget {
  const MemoryGamePage({super.key});
  @override
  ConsumerState<MemoryGamePage> createState() => _MemoryGameState();
}

class _MemCard {
  final String key, label;
  final bool pic;
  _MemCard(this.key, this.label, this.pic);
}

class _MemoryGameState extends ConsumerState<MemoryGamePage> {
  late List<_MemCard> cards;
  final shown = <int>{};
  final matched = <int>{};
  int? first;
  bool lock = false;
  int moves = 0;
  bool rewarded = false;

  @override
  void initState() {
    super.initState();
    _deal();
  }

  void _deal() {
    final items = Pics.map.entries.toList()..shuffle();
    final seen = <String>{};
    final pick = <MapEntry<String, String>>[];
    for (final e in items) {
      if (seen.add(e.value)) pick.add(e);
      if (pick.length == 6) break;
    }
    cards = [
      for (final e in pick) ...[_MemCard(e.key, e.value, true), _MemCard(e.key, e.key, false)]
    ]..shuffle();
    shown.clear();
    matched.clear();
    first = null;
    lock = false;
    moves = 0;
    rewarded = false;
  }

  Future<void> _tap(int i) async {
    if (lock || matched.contains(i) || shown.contains(i)) return;
    setState(() => shown.add(i));
    if (!cards[i].pic) ref.read(speechProvider).speak(cards[i].label);
    if (first == null) {
      first = i;
      return;
    }
    final a = first!;
    first = null;
    moves++;
    if (cards[a].key == cards[i].key) {
      setState(() {
        matched.addAll([a, i]);
        shown.removeAll([a, i]);
      });
      if (matched.length == cards.length && !rewarded) {
        rewarded = true;
        await ref.read(dbProvider).addXp(20);
        await ref.read(appProvider.notifier).refresh();
        if (mounted) setState(() {});
      }
    } else {
      lock = true;
      Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        setState(() {
          shown.removeAll([a, i]);
          lock = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (cards.isEmpty) {
      return Scaffold(
          appBar: AppBar(title: const Text('لعبة الذاكرة')),
          body: const Center(child: Text('تعذر تحميل الصور')));
    }
    final won = matched.length == cards.length;
    return Scaffold(
      appBar: AppBar(title: const Text('لعبة الذاكرة')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Text(won ? '🎉 أحسنت! أنهيت اللعبة في $moves محاولة (+20 نقطة)' : 'المحاولات: $moves',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (var i = 0; i < cards.length; i++)
                  InkWell(
                    onTap: () => _tap(i),
                    child: Container(
                      decoration: BoxDecoration(
                          color: matched.contains(i)
                              ? Colors.green.withValues(alpha: 0.25)
                              : (shown.contains(i) ? cs.primaryContainer : cs.primary),
                          borderRadius: BorderRadius.circular(14)),
                      child: Center(
                          child: (shown.contains(i) || matched.contains(i))
                              ? FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Text(cards[i].label,
                                          style: TextStyle(
                                              fontSize: cards[i].pic ? 44 : 22,
                                              fontWeight: FontWeight.w800))))
                              : const Text('?',
                                  style: TextStyle(
                                      fontSize: 34, color: Colors.white, fontWeight: FontWeight.w800))),
                    ),
                  ),
              ],
            ),
          ),
          FilledButton(
              onPressed: () => setState(_deal),
              child: const Padding(padding: EdgeInsets.all(8), child: Text('لعبة جديدة'))),
        ]),
      ),
    );
  }
}

class SpeedRoundPage extends ConsumerStatefulWidget {
  const SpeedRoundPage({super.key});
  @override
  ConsumerState<SpeedRoundPage> createState() => _SpeedRoundState();
}

class _SpeedRoundState extends ConsumerState<SpeedRoundPage> {
  late ExerciseFactory f;
  late List<Word> words;
  Exercise? cur;
  int score = 0;
  int left = 60;
  bool started = false;
  bool over = false;
  Timer? timer;


  @override
  void initState() {
    super.initState();
    final repo = ref.read(contentProvider);
    final w = allWords(repo, level: null);
    words = w;
    f = ExerciseFactory(w, allSents(repo));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  final _rnd = Random();
  String lastWord = '';
  String note = '';

  void _next() {
    var w = words[_rnd.nextInt(words.length)];
    if (w.en == lastWord) w = words[_rnd.nextInt(words.length)];
    lastWord = w.en;
    cur = _rnd.nextBool() ? f.mcqEnAr(w, '') : f.mcqArEn(w, '');
  }

  void _start() {
    score = 0;
    left = 60;
    over = false;
    started = true;
    _next();
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) return;
      setState(() => left--);
      if (left <= 0) {
        t.cancel();
        await ref.read(dbProvider).addXp(score * 2);
        await ref.read(appProvider.notifier).refresh();
        if (mounted) setState(() => over = true);
      }
    });
    setState(() {});
  }

  Future<void> _answer(int i) async {
    if (over || cur == null) return;
    final ok = i == cur!.answer;
    if (ok) score++;
    setState(() {
      note = ok ? 'السؤال السابق: ✅' : 'السؤال السابق: ❌ ${cur!.options[cur!.answer]}';
      _next();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('جولة السرعة')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: !started
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('⚡', style: TextStyle(fontSize: 70)),
                const SizedBox(height: 10),
                const Text('لديك 60 ثانية. أجب عن أكبر عدد من الأسئلة.\nكل إجابة صحيحة = نقطتا خبرة.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
                const SizedBox(height: 20),
                FilledButton(
                    onPressed: _start,
                    child: const Padding(padding: EdgeInsets.all(10), child: Text('ابدأ', style: TextStyle(fontSize: 18)))),
              ])
            : over
                ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('🏁', style: TextStyle(fontSize: 70)),
                    Text('إجاباتك الصحيحة: $score', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    Text('+${score * 2} نقطة خبرة'),
                    const SizedBox(height: 20),
                    FilledButton(onPressed: _start, child: const Text('جولة جديدة')),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('⏱ $left', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      Text('✅ $score', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    ]),
                    LinearProgressIndicator(value: left / 60, minHeight: 6),
                    const SizedBox(height: 24),
                    Directionality(
                        textDirection: cur!.rtl ? TextDirection.rtl : TextDirection.ltr,
                        child: Text(cur!.text ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800))),
                    const SizedBox(height: 10),
                    Center(child: Text(note, style: const TextStyle(fontSize: 18))),
                    const SizedBox(height: 10),
                    for (var i = 0; i < cur!.options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SizedBox(
                          height: 56,
                          child: OutlinedButton(
                              onPressed: () => _answer(i),
                              child: Text(cur!.options[i], style: const TextStyle(fontSize: 18))),
                        ),
                      ),
                  ]),
      ),
    );
  }
}
