import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../data/db.dart';
import '../state.dart';
import 'pron_sheet.dart';

class ReviewTab extends ConsumerStatefulWidget {
  const ReviewTab({super.key});
  @override
  ConsumerState<ReviewTab> createState() => _ReviewTabState();
}

class _ReviewTabState extends ConsumerState<ReviewTab> {
  List<CardRow>? cards;
  int i = 0;
  bool shown = false;
  bool weakMode = false;
  int reviewed = 0;

  Future<void> _load({bool weak = false}) async {
    final db = ref.read(dbProvider);
    final c = weak ? await db.weakCards() : await db.dueCards(limit: 25);
    setState(() {
      cards = c;
      i = 0;
      shown = false;
      weakMode = weak;
      reviewed = 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _grade(int q) async {
    final c = cards![i];
    await ref.read(dbProvider).gradeCard(c.id, q);
    await ref.read(dbProvider).addXp(q >= 3 ? 3 : 1);
    reviewed++;
    await ref.read(appProvider.notifier).refresh(); // keeps the due badge correct even on early exit
    if (i + 1 >= cards!.length) {
      setState(() => cards = []);
    } else {
      setState(() {
        i++;
        shown = false;
      });
      ref.read(speechProvider).speak(cards![i].en);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cards == null) return const Center(child: CircularProgressIndicator());
    if (cards!.isEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('✅', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 10),
          Text(reviewed > 0 ? 'أنهيت $reviewed بطاقة!' : 'لا توجد بطاقات مستحقة الآن',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('الكلمات التي تتعلمها في الدروس تظهر هنا في موعد مراجعتها (التكرار المتباعد).',
              textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FilledButton.tonal(
              onPressed: () => _load(weak: true), child: const Text('تدريب نقاط الضعف')),
          TextButton(onPressed: _load, child: const Text('تحديث')),
        ]),
      ));
    }
    final c = cards![i];
    final sp = ref.read(speechProvider);
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        Row(children: [
          Text(weakMode ? 'تدريب نقاط الضعف' : 'مراجعة اليوم', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Text('${i + 1} / ${cards!.length}'),
        ]),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: i / cards!.length, minHeight: 6),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() => shown = true);
              sp.speak(c.en);
            },
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                  child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(c.en, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800))),
                  const SizedBox(height: 10),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton.filledTonal(
                        onPressed: () => sp.speak(c.en), icon: const Icon(Icons.volume_up_rounded)),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                        tooltip: 'افحص نطقك',
                        onPressed: () => showPronSheet(context, c.en, ar: shown ? c.ar : null),
                        icon: const Icon(Icons.mic_rounded)),
                  ]),
                  const SizedBox(height: 20),
                  if (shown) ...[
                    Text(c.ar, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                    if (c.ex.isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(c.ex,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)))),
                  ] else
                    const Text('اضغط لإظهار المعنى'),
                ]),
              )),
            ),
          ),
        ),
        if (shown)
          Row(children: [
            for (final g in const [
              ['لم أعرف', 1, Colors.red],
              ['صعب', 3, Colors.orange],
              ['جيد', 4, Colors.green],
              ['سهل', 5, Colors.blue],
            ])
              Expanded(
                  child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: g[2] as Color),
                    onPressed: () => _grade(g[1] as int),
                    child: Text(g[0] as String)),
              )),
          ]),
      ]),
    );
  }
}
