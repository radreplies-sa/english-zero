import 'package:flutter/services.dart';
import '../core/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/extra.dart';
import '../state.dart';
import 'alphabet.dart';
import 'dialogues.dart';
import 'games.dart';
import 'grammar_hub.dart';
import 'invite.dart';
import 'lesson_runner.dart';

/// Opens a practice run made of the given exercises.
Future<void> runExercises(BuildContext c, String id, String title, List<Exercise> ex) async {
  if (ex.isEmpty) return;
  await Navigator.push(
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(contentProvider);
    return ListView(padding: const EdgeInsets.all(14), children: [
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
