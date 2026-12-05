import 'dart:math';
import 'package:flutter/services.dart';
import '../core/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/extra.dart';
import '../data/db.dart' show todayNum;
import '../state.dart';
import 'alphabet.dart';
import 'dialogues.dart';
import 'games.dart';
import 'grammar_hub.dart';
import 'invite.dart';
import 'lesson_runner.dart';
import 'study_plan.dart';

/// Opens a practice run made of the given exercises.
Future<int?> runExercises(BuildContext c, String id, String title, List<Exercise> ex) async {
  if (ex.isEmpty) return null;
  return await Navigator.push<int>(
      c,
      MaterialPageRoute(
          builder: (_) => LessonRunner(RunConfig(
              id: '$id:test', title: title, kind: RunKind.lesson, exercises: ex))));
}

const shareChannel = MethodChannel('ez/share');

class PracticeTab extends ConsumerWidget {
  const PracticeTab({super.key});

  Widget _card(BuildContext c, String icon, String title, String sub, VoidCallback onTap) {
    return Card(
      elevation: 0,
      color: Theme.of(c).colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Text(icon, style: const TextStyle(fontSize: 32)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }

  void _go(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  Future<void> _daily(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(contentProvider);
    final n = ref.read(appProvider.notifier);
    final day = todayNum();
    var idx = 0;
    for (var i = 0; i < levelCodes.length; i++) {
      final lv = repo.levels[levelCodes[i]]!;
      if (lv.units.any((u) => u.lessons.any(n.lessonDone))) idx = i;
    }
    final pool = <Word>[
      for (var i = max(0, idx - 1); i <= idx; i++) ...repo.levels[levelCodes[i]]!.words
    ];
    final rnd = Random(day);
    final f = ExerciseFactory(pool, allSents(repo), rnd: rnd);
    final ws = [...pool]..shuffle(rnd);
    final ex = <Exercise>[
      for (final w in ws.take(4)) f.mcqEnAr(w, ''),
      for (final w in ws.skip(4).take(2)) f.mcqArEn(w, ''),
      ...f.pictureSet(ws, 2, ''),
      ...f.spellSet(ws, 1, ''),
      ...[for (final s in (allSents(repo)..shuffle(rnd)).take(2)) f.buildEn(s, '')],
    ]..shuffle(rnd);
    final pct = await runExercises(context, 'daily', 'تحدي اليوم', ex);
    if (pct != null && pct >= 70 && ref.read(appProvider).kv['dc'] != '$day') {
      await ref.read(dbProvider).addXp(30);
      await n.setKv('dc', '$day');
    }
  }

  Future<void> _weak(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(contentProvider);
    final cards = await ref.read(dbProvider).weakCards(limit: 15);
    if (!context.mounted) return;
    if (cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('لا توجد كلمات ضعيفة الآن. أكمل بعض الدروس وستظهر هنا الكلمات التي أخطأت فيها.')));
      return;
    }
    final words = [for (final c in cards) Word(c.en, c.ar, c.ex, '')];
    final f = ExerciseFactory(allWords(repo, level: null), allSents(repo));
    final ex = <Exercise>[
      for (final w in words) f.mcqEnAr(w, ''),
      for (final w in words.take(8)) f.mcqArEn(w, ''),
      ...f.spellSet(words, 3, ''),
    ]..shuffle();
    await runExercises(context, 'weak', 'كلماتي الضعيفة', ex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(contentProvider);
    final app = ref.watch(appProvider);
    final doneToday = app.kv['dc'] == '${todayNum()}';
    return ListView(padding: const EdgeInsets.all(14), children: [
      _card(context, doneToday ? '✅' : '🎯', 'تحدي اليوم',
          doneToday ? 'أنهيت تحدي اليوم. عد غداً لتحدٍّ جديد' : '10 أسئلة متنوعة، وأنجزها بنسبة 70% لتأخذ +30 نقطة',
          () => _daily(context, ref)),
      _card(context, '🔁', 'كلماتي الضعيفة', 'تدريب على الكلمات التي أخطأت فيها أكثر',
          () => _weak(context, ref)),
      _card(context, '🗓️', 'خطتي ومهاراتي', 'حدّد موعداً لإنهاء الدورة وشاهد إتقانك لكل مهارة',
          () => _go(context, const StudyPlanPage())),
      _card(context, '🖼️', 'تدريب بالصور', 'خمّن الكلمة أو الجملة من الصورة، واكتب الكلمة بالحروف',
          () => _go(context, const PicturePickerPage())),
      _card(context, '📘', 'مرجع القواعد', 'شرح بالعربية + أمثلة + تمارين لكل موضوع',
          () => _go(context, const GrammarHubPage())),
      _card(context, '💬', 'الحوارات', 'حوارات قصيرة بالصوت مع الترجمة وأسئلة فهم',
          () => _go(context, const DialoguesPage())),
      _card(context, '🔡', 'الحروف والأصوات', 'الحروف الـ26 وأصواتها بالصوت البطيء',
          () => _go(context, const AlphabetPage())),
      _card(context, '🧠', 'لعبة الذاكرة', 'اقلب البطاقات: صورة وكلمتها',
          () => _go(context, const MemoryGamePage())),
      _card(context, '⚡', 'جولة السرعة', '60 ثانية: كم كلمة تعرف؟',
          () => _go(context, const SpeedRoundPage())),
      _card(context, '🔤', 'ترتيب الحروف', 'رتّب الحروف لتكوّن الكلمة', () {
        final words = allWords(repo, level: null);
        final f = ExerciseFactory(words, allSents(repo));
        runExercises(context, 'game-spell', 'ترتيب الحروف', f.spellSet(words, 10, ''));
      }),
      _card(context, '📤', 'شارك التطبيق', 'ادعُ أصدقاءك برسالة جاهزة',
          () => _go(context, const InvitePage())),
    ]);
  }
}

class PicturePickerPage extends ConsumerWidget {
  const PicturePickerPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(contentProvider);
    Future<void> start(String? level, String name) async {
      final words = allWords(repo, level: level);
      final f = ExerciseFactory(words, allSents(repo));
      await runExercises(context, 'game-pic-${level ?? 'all'}', 'صور: $name',
          f.pictureSet(words, 12, ''));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('تدريب بالصور')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('اختر المستوى. ستظهر لك صورة وعليك تخمين الكلمة أو الجملة أو كتابة الكلمة بالحروف.',
            style: TextStyle(fontSize: 16)),
        const SizedBox(height: 14),
        FilledButton(
            onPressed: () => start(null, 'كل المستويات'),
            child: const Padding(padding: EdgeInsets.all(8), child: Text('كل المستويات'))),
        const SizedBox(height: 8),
        for (final c in levelCodes)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
                onPressed: () => start(c, c),
                child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('$c  ${levelNamesAr[c]}'))),
          ),
      ]),
    );
  }
}
