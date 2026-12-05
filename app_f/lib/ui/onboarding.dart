import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/models.dart';
import '../state.dart';
import 'lesson_runner.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int step = 0;
  String levelChoice = 'A1';
  int goal = 20; // minutes per day
  TimeOfDay time = const TimeOfDay(hour: 20, minute: 0);
  bool remind = true;

  int _startIndex(String code) {
    final repo = ref.read(contentProvider);
    var i = 0;
    for (final l in repo.all) {
      if (l.code == code) return i;
      i += l.units.length;
    }
    return 0;
  }

  Future<void> _placement() async {
    final repo = ref.read(contentProvider);
    final ex = ExerciseFactory.placement(repo.all, Random());
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => LessonRunner(RunConfig(
                id: 'placement',
                title: 'اختبار تحديد المستوى',
                kind: RunKind.placement,
                exercises: ex,
                onPlacement: (c, t) {
                  final idx = (t <= 0 ? 0 : (c * 6) ~/ (t + 1)).clamp(0, levelCodes.length - 1);
                  setState(() => levelChoice = levelCodes[idx]);
                }))));
    if (!mounted) return;
    setState(() => step = 2);
  }

  Future<void> _finish() async {
    final n = ref.read(appProvider.notifier);
    await n.setKv('start', '${_startIndex(levelChoice)}');
    await n.setKv('mg', '$goal');
    await n.setKv('rh', '${time.hour}');
    await n.setKv('rm', '${time.minute}');
    await n.setKv('remind', remind ? '1' : '0');
    if (remind) {
      try {
        await ref.read(reminderProvider).requestPermission();
        await n.rearmReminders();
      } catch (_) {} // a notification problem must not block onboarding
    }
    await n.setKv('onboarded', '1');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget body;
    switch (step) {
      case 0:
        body = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('👋', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 10),
          Text('أهلاً بك في English من الصفر',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const Text('تعلّم الإنجليزية من المستوى الأول إلى الاحتراف، بدون إنترنت، خطوة بخطوة.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
        ]);
      case 1:
        body = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('من أين تريد أن تبدأ؟', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 18),
          FilledButton.icon(
              onPressed: _placement,
              icon: const Icon(Icons.quiz),
              label: const Padding(
                  padding: EdgeInsets.all(10), child: Text('اختبار تحديد المستوى (24 سؤالاً)'))),
          const SizedBox(height: 14),
          const Text('أو اختر مستواك بنفسك:'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in levelCodes)
              ChoiceChip(
                  label: Text('$c ${levelNamesAr[c]}'),
                  selected: levelChoice == c,
                  onSelected: (_) => setState(() {
                        levelChoice = c;
                        step = 2;
                      })),
          ]),
        ]);
      case 2:
        body = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('مستوى البداية: $levelChoice (${levelNamesAr[levelChoice]})',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 22),
          Text('كم تريد أن تتعلم يومياً؟', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          for (final g in const [
            [10, 'خفيف · 10 دقائق'],
            [20, 'عادي · 20 دقيقة'],
            [30, 'جاد · 30 دقيقة'],
            [60, 'مكثف · ساعة'],
          ])
            Card(
              color: goal == g[0] ? cs.primaryContainer : null,
              child: ListTile(
                  title: Text(g[1] as String),
                  trailing: goal == g[0] ? const Icon(Icons.check_circle) : null,
                  onTap: () => setState(() => goal = g[0] as int)),
            ),
        ]);
      default:
        body = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('⏰', style: TextStyle(fontSize: 64)),
          Text('تذكير يومي', style: Theme.of(context).textTheme.headlineSmall),
          SwitchListTile(
              title: const Text('ذكّرني كل يوم'),
              value: remind,
              onChanged: (v) => setState(() => remind = v)),
          ListTile(
              enabled: remind,
              title: Text('الوقت: ${time.format(context)}'),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: time);
                if (t != null) setState(() => time = t);
              }),
        ]);
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(children: [
            Expanded(child: SingleChildScrollView(child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height * 0.6),
                child: body))),
            if (step != 1)
              SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                      onPressed: () {
                        if (step < 3) {
                          setState(() => step++);
                        } else {
                          _finish();
                        }
                      },
                      child: Text(step < 3 ? 'التالي' : 'ابدأ التعلم',
                          style: const TextStyle(fontSize: 18)))),
          ]),
        ),
      ),
    );
  }
}
