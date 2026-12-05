import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/models.dart';
import '../core/study_goal.dart';
import 'review.dart';
import '../state.dart';
import 'lesson_runner.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  Future<void> _run(BuildContext c, WidgetRef ref, RunConfig cfg) async {
    await Navigator.push(c, MaterialPageRoute(builder: (_) => LessonRunner(cfg)));
    await ref.read(appProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final repo = ref.read(contentProvider);
    final notifier = ref.read(appProvider.notifier);
    final cs = Theme.of(context).colorScheme;
    final items = <Widget>[];
    items.add(_header(context, app));
    items.add(_sessionCard(context, ref, app));
    var idx = 0;
    for (final lv in repo.all) {
      items.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 6),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(20)),
            child: Text(lv.code, style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          Text((levelNamesAr[lv.code] ?? lv.code), style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          Text('${lv.units.length} وحدة', style: TextStyle(color: cs.onSurface)),
        ]),
      ));
      for (var ui = 0; ui < lv.units.length; ui++) {
        final u = lv.units[ui];
        final myIdx = idx++;
        final unlocked = notifier.unitUnlocked(myIdx);
        final done = notifier.unitPassed(u);
        final offset = sin(myIdx * 0.9) * 36;
        items.add(Padding(
          padding: EdgeInsetsDirectional.only(top: 14, start: 40 + offset, end: 40 - offset),
          child: Center(
            child: _node(context, ref, u, unlocked, done),
          ),
        ));
      }
      // level exam
      final all = notifier.levelUnitsPassed(lv);
      final examDone = (app.stars['${lv.code}:exam'] ?? 0) > 0;
      items.add(Padding(
        padding: const EdgeInsets.fromLTRB(30, 22, 30, 4),
        child: OutlinedButton.icon(
          icon: Icon(examDone ? Icons.workspace_premium : Icons.emoji_events_outlined),
          label: Text(examDone ? 'امتحان ${lv.code} (مجتاز)' : 'الامتحان النهائي لمستوى ${lv.code}'),
          onPressed: all
              ? () => _run(
                  context,
                  ref,
                  RunConfig(
                      id: lv.examId,
                      title: 'امتحان ${lv.code}',
                      kind: RunKind.exam,
                      exercises: ExerciseFactory(lv.words, lv.sents).forLevelExam(lv)))
              : () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('أنهِ اختبارات كل وحدات المستوى لفتح الامتحان النهائي'))),
        ),
      ));
    }
    items.add(const SizedBox(height: 40));
    return ListView(children: items);
  }

  /// The next lesson or unit test that is unlocked and not finished, or null.
  RunConfig? _nextStep(WidgetRef ref) {
    final n = ref.read(appProvider.notifier);
    final repo = ref.read(contentProvider);
    final units = n.orderedUnits;
    for (var i = 0; i < units.length; i++) {
      final u = units[i];
      if (!n.unitUnlocked(i) || n.unitPassed(u)) continue;
      final lv = repo.levels[u.level];
      if (lv == null) continue;
      final fac = ExerciseFactory(lv.words, lv.sents);
      for (final l in u.lessons) {
        if (n.lessonDone(l)) continue;
        return RunConfig(
            id: l.id,
            title: l.name,
            unitId: u.id,
            kind: RunKind.lesson,
            introWords: l.type == LessonType.vocab ? l.words : const [],
            html: l.type == LessonType.grammar ? l.html : '',
            exercises: fac.forLesson(l, u.id));
      }
      return RunConfig(
          id: u.testId,
          title: 'اختبار: ${u.title}',
          unitId: u.id,
          kind: RunKind.test,
          exercises: fac.forUnitTest(u));
    }
    return null;
  }

  Future<void> _session(BuildContext c, WidgetRef ref) async {
    final n = ref.read(appProvider.notifier);
    await n.refresh();
    if (!c.mounted) return;
    if (ref.read(appProvider).due > 0) {
      await Navigator.push(
          c,
          MaterialPageRoute(
              builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('مراجعة اليوم')), body: const ReviewTab())));
      await n.refresh();
    }
    var steps = 0;
    while (c.mounted && steps < 12) {
      final app = ref.read(appProvider);
      if (remainingMinutes(app.goalMinutes, app.secondsToday) == 0) break;
      final cfg = _nextStep(ref);
      if (cfg == null) break;
      final before = ref.read(appProvider).stars[cfg.id] ?? 0;
      await Navigator.push(c, MaterialPageRoute(builder: (_) => LessonRunner(cfg)));
      await n.refresh();
      steps++;
      if (!c.mounted) return;
      final after = ref.read(appProvider);
      if ((after.stars[cfg.id] ?? 0) <= before) break; // left early or did not pass
      final left = remainingMinutes(after.goalMinutes, after.secondsToday);
      if (left == 0) break;
      final go = await showDialog<bool>(
          context: c,
          builder: (dc) => AlertDialog(
                title: const Text('أحسنت!'),
                content: Text('تبقّت نحو $left دقيقة على هدف اليوم. هل نكمل بالدرس التالي؟'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('كفاية اليوم')),
                  FilledButton(onPressed: () => Navigator.pop(dc, true), child: const Text('نكمل')),
                ],
              ));
      if (go != true) break;
    }
    await n.refresh();
    if (c.mounted && ref.read(appProvider).goalDone) {
      ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('🎉 أكملت هدف اليوم. بارك الله فيك!')));
    }
  }

  Widget _sessionCard(BuildContext context, WidgetRef ref, AppData app) {
    final cs = Theme.of(context).colorScheme;
    final mins = app.secondsToday ~/ 60;
    final left = remainingMinutes(app.goalMinutes, app.secondsToday);
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        SizedBox(
            width: 64,
            height: 64,
            child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(
                  value: goalProgress(app.goalMinutes, app.secondsToday),
                  strokeWidth: 7,
                  backgroundColor: cs.surface),
              Text(app.goalDone ? '✓' : '$mins',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: cs.onPrimaryContainer)),
            ])),
        const SizedBox(width: 14),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(app.goalDone ? 'أكملت هدف اليوم' : 'جلسة اليوم',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: cs.onPrimaryContainer)),
          const SizedBox(height: 2),
          Text(
              app.goalDone
                  ? '${app.goalMinutes} دقيقة من ${app.goalMinutes}. يمكنك المتابعة متى شئت.'
                  : 'هدفك ${app.goalMinutes} دقيقة، المتبقي نحو $left. مراجعة ثم دروس بالترتيب.',
              style: TextStyle(fontSize: 13, height: 1.4, color: cs.onPrimaryContainer)),
          const SizedBox(height: 8),
          FilledButton.icon(
              onPressed: () => _session(context, ref),
              icon: const Icon(Icons.play_arrow),
              label: Text(app.goalDone ? 'جلسة إضافية' : 'ابدأ جلسة اليوم')),
        ])),
      ]),
    );
  }

  Widget _header(BuildContext context, AppData app) {
    final cs = Theme.of(context).colorScheme;
    final pct = (app.todayXp / app.goal).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1B6B4A), Color(0xFF2F6F86)]),
          borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('🔥 ${app.streak}', style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text('المستوى ${app.level}   ⭐ ${app.totalXp}',
              style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 12),
        Text('نقاط اليوم: ${app.todayXp} / ${app.goal}',
            style: const TextStyle(color: Colors.white, fontSize: 15)),
        const SizedBox(height: 6),
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
                value: pct, minHeight: 10, backgroundColor: Colors.white24, color: Colors.amber)),
      ]),
    );
  }

  Widget _node(BuildContext context, WidgetRef ref, Unit u, bool unlocked, bool done) {
    final cs = Theme.of(context).colorScheme;
    final notifier = ref.read(appProvider.notifier);
    final doneLessons = u.lessons.where(notifier.lessonDone).length;
    return GestureDetector(
      onTap: unlocked
          ? () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => UnitPage(u)))
          : () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('اجتز اختبار الوحدة السابقة لفتح هذه الوحدة'))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: !unlocked ? cs.surfaceContainerHighest : (done ? Colors.amber.shade600 : cs.primary),
            boxShadow: unlocked
                ? [BoxShadow(color: cs.primary.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 5))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(unlocked ? u.icon : '🔒', style: const TextStyle(fontSize: 36)),
        ),
        const SizedBox(height: 6),
        SizedBox(
            width: 150,
            child: Text(u.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface))),
        if (unlocked) Text('$doneLessons/${u.lessons.length}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
      ]),
    );
  }
}

class UnitPage extends ConsumerWidget {
  final Unit unit;
  const UnitPage(this.unit, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final n = ref.read(appProvider.notifier);
    final repo = ref.read(contentProvider);
    final lv = repo.levels[unit.level]!;
    final fac = ExerciseFactory(lv.words, lv.sents);

    Future<void> run(RunConfig cfg) async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonRunner(cfg)));
      await ref.read(appProvider.notifier).refresh();
    }

    final tiles = <Widget>[];
    for (final l in unit.lessons) {
      final stars = app.stars[l.id] ?? 0;
      tiles.add(Card(
        child: ListTile(
          leading: CircleAvatar(child: Icon(_icon(l.type))),
          title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(_typeName(l.type)),
          trailing: Text(stars > 0 ? '⭐' * stars : '▶', style: const TextStyle(fontSize: 18)),
          onTap: () => run(RunConfig(
              id: l.id,
              title: l.name,
              unitId: unit.id,
              kind: RunKind.lesson,
              introWords: l.type == LessonType.vocab ? l.words : const [],
              html: l.type == LessonType.grammar ? l.html : '',
              exercises: fac.forLesson(l, unit.id))),
        ),
      ));
    }
    final ready = n.unitLessonsDone(unit);
    final passed = (app.stars[unit.testId] ?? 0) > 0;
    tiles.add(Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.fact_check)),
        title: const Text('اختبار الوحدة', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(ready ? 'يلزم 70% للنجاح' : 'أنهِ كل دروس الوحدة أولاً'),
        trailing: Text(passed ? '⭐' * (app.stars[unit.testId] ?? 1) : (ready ? '▶' : '🔒')),
        onTap: ready
            ? () => run(RunConfig(
                id: unit.testId,
                title: 'اختبار: ${unit.title}',
                unitId: unit.id,
                kind: RunKind.test,
                exercises: fac.forUnitTest(unit)))
            : null,
      ),
    ));
    return Scaffold(
      appBar: AppBar(title: Text(unit.title)),
      body: ListView(padding: const EdgeInsets.all(12), children: tiles),
    );
  }

  IconData _icon(LessonType t) => switch (t) {
        LessonType.vocab => Icons.style,
        LessonType.grammar => Icons.menu_book,
        LessonType.sentences => Icons.view_stream,
        LessonType.listen => Icons.headphones,
        LessonType.speak => Icons.mic,
      };
  String _typeName(LessonType t) => switch (t) {
        LessonType.vocab => 'مفردات مع نطق وأمثلة',
        LessonType.grammar => 'قواعد وتمارين',
        LessonType.sentences => 'قراءة وكتابة وترجمة',
        LessonType.listen => 'استماع',
        LessonType.speak => 'تحدث',
      };
}
