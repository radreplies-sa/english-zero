import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/models.dart';
import '../state.dart';

class StudyPlanPage extends ConsumerWidget {
  const StudyPlanPage({super.key});

  static const skills = {
    LessonType.vocab: ['📚', 'المفردات'],
    LessonType.grammar: ['📘', 'القواعد'],
    LessonType.sentences: ['✍️', 'بناء الجمل والكتابة'],
    LessonType.listen: ['🎧', 'الاستماع'],
    LessonType.speak: ['🗣️', 'المحادثة والنطق'],
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final n = ref.read(appProvider.notifier);
    final repo = ref.read(contentProvider);
    final lessons = [
      for (final lv in repo.all) for (final u in lv.units) ...u.lessons
    ];
    final done = lessons.where(n.lessonDone).length;
    final remaining = lessons.length - done;
    final planStr = app.kv['plan'] ?? '';
    DateTime? target = DateTime.tryParse(planStr);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int? daysLeft;
    if (target != null) daysLeft = target.difference(today).inDays;
    final cs = Theme.of(context).colorScheme;

    Widget bar(String label, int d, int t) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$label: $d من $t', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: t == 0 ? 0 : d / t, minHeight: 8),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('خطتي ومهاراتي')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('الخطة', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text('أنجزت $done من ${lessons.length} درساً، وتبقى $remaining درساً.'),
        const SizedBox(height: 10),
        FilledButton.icon(
            onPressed: () async {
              final d = await showDatePicker(
                  context: context,
                  initialDate: target ?? today.add(const Duration(days: 90)),
                  firstDate: today.add(const Duration(days: 7)),
                  lastDate: today.add(const Duration(days: 1500)));
              if (d != null) {
                await n.setKv('plan', '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
              }
            },
            icon: const Icon(Icons.event),
            label: Text(target == null ? 'حدّد تاريخ الإنهاء المستهدف' : 'غيّر التاريخ المستهدف')),
        if (remaining == 0) ...[
          const SizedBox(height: 12),
          const Text('🎉 مبروك! أنهيت كل الدروس. استمر بالمراجعة والتدريب للحفاظ على مستواك.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ] else if (daysLeft != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
            child: daysLeft <= 0
                ? const Text('وصل التاريخ المستهدف أو تجاوزته. اختر تاريخاً جديداً.')
                : Builder(builder: (_) {
                    final perDay = (remaining / daysLeft!).ceil();
                    final perWeek = (remaining * 7 / daysLeft).ceil();
                    return Text(
                        'متبقٍ $daysLeft يوماً. لتنهي في موعدك أنجز نحو $perDay درس يومياً '
                        '(حوالي $perWeek دروس في الأسبوع، وتقريباً ${perDay * 6} دقائق يومياً). '
                        'اليوم أنجزت ${app.todayXp} نقطة من هدفك ${app.goal}.',
                        style: const TextStyle(fontSize: 16, height: 1.5));
                  }),
          ),
        ],
        const SizedBox(height: 26),
        Text('إتقانك لكل مهارة', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final e in skills.entries)
          bar('${e.value[0]} ${e.value[1]}', lessons.where((l) => l.type == e.key && n.lessonDone(l)).length,
              lessons.where((l) => l.type == e.key).length),
        const SizedBox(height: 16),
        Text('حسب المستوى', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final lv in repo.all)
          bar('${lv.code} ${levelNamesAr[lv.code] ?? ''}',
              [for (final u in lv.units) ...u.lessons].where(n.lessonDone).length,
              [for (final u in lv.units) ...u.lessons].length),
        const SizedBox(height: 8),
        Text('المراجعة: ${app.due} بطاقة مستحقة اليوم.',
            style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 6),
        const Text('الإتقان هنا يعني إنهاء الدروس. الكلمات التي تحتاج مراجعة تظهر في تبويب «مراجعة».',
            style: TextStyle(fontSize: 13)),
      ]),
    );
  }
}
