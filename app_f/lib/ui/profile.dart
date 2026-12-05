import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/models.dart';
import '../core/srs.dart';
import '../data/db.dart';
import '../state.dart';
import 'settings.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final repo = ref.read(contentProvider);
    final cs = Theme.of(context).colorScheme;
    final done = app.stars.keys.where((k) => !k.contains(':test') && !k.contains(':exam')).length;
    final today = todayNum();
    final days = [for (var i = 6; i >= 0; i--) today - i];
    final vals = [for (final d in days) app.xpDay[d] ?? 0];
    final mx = vals.fold(1, (a, b) => a > b ? a : b);
    final nextXp = xpForLevel(app.level);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        _stat('🔥', '${app.streak}', 'أيام متتالية'),
        _stat('⭐', '${app.totalXp}', 'نقاط الخبرة'),
        _stat('🏅', '${app.level}', 'مستواك'),
      ]),
      const SizedBox(height: 8),
      Text('الخبرة للمستوى التالي: ${app.totalXp} / $nextXp'),
      const SizedBox(height: 4),
      LinearProgressIndicator(
          value: ((app.totalXp - xpForLevel(app.level - 1 < 0 ? 0 : app.level - 1)) /
                  (nextXp - xpForLevel(app.level - 1 < 0 ? 0 : app.level - 1)))
              .clamp(0.0, 1.0),
          minHeight: 8),
      const SizedBox(height: 22),
      Text('آخر 7 أيام', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      SizedBox(
        height: 120,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 7; i++)
            Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('${vals[i]}', style: const TextStyle(fontSize: 11)),
              Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  height: 6 + 80.0 * vals[i] / mx,
                  decoration: BoxDecoration(
                      color: i == 6 ? cs.primary : cs.primary.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(6))),
              const SizedBox(height: 4),
              Text(_dayName(DateTime(2020).add(Duration(days: days[i]))),
                  style: const TextStyle(fontSize: 11)),
            ])),
        ]),
      ),
      const SizedBox(height: 22),
      Text('تقدمك', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      Text('دروس منجزة: $done من ${repo.totalLessons}'),
      for (final lv in repo.all)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(children: [
            SizedBox(width: 36, child: Text(lv.code, style: const TextStyle(fontWeight: FontWeight.w800))),
            Expanded(
                child: LinearProgressIndicator(
                    value: lv.units.where((u) => (app.stars[u.testId] ?? 0) > 0).length / (lv.units.isEmpty ? 1 : lv.units.length),
                    minHeight: 8)),
            const SizedBox(width: 8),
            Text('${lv.units.where((u) => (app.stars[u.testId] ?? 0) > 0).length}/${lv.units.length}'),
          ]),
        ),
      const SizedBox(height: 22),
      Text('الأوسمة', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final e in badgeInfo.entries)
          Opacity(
            opacity: app.badges.contains(e.key) ? 1 : 0.3,
            child: Container(
              width: 104,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Text(e.value[0], style: const TextStyle(fontSize: 30)),
                Text(e.value[1], textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              ]),
            ),
          )
      ]),
      const SizedBox(height: 22),
      _weak(context, ref),
      const SizedBox(height: 16),
      FilledButton.tonalIcon(
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const SettingsPage())),
          icon: const Icon(Icons.settings),
          label: const Text('الإعدادات')),
    ]);
  }

  Widget _weak(BuildContext context, WidgetRef ref) {
    return FutureBuilder<Map<String, List<int>>>(
      future: ref.read(dbProvider).topicStats(),
      builder: (c, s) {
        if (!s.hasData || s.data!.isEmpty) return const SizedBox();
        final repo = ref.read(contentProvider);
        final rows = s.data!.entries
            .where((e) => e.value[0] + e.value[1] >= 4)
            .map((e) => MapEntry(e.key, weakness(e.value[0], e.value[1])))
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        if (rows.isEmpty) return const SizedBox();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('نقاط تحتاج مراجعة', style: Theme.of(context).textTheme.titleMedium),
          for (final r in rows.take(3))
            ListTile(
              dense: true,
              title: Text(repo.unitById(r.key)?.title ?? r.key),
              trailing: Text('${(r.value * 100).round()}% أخطاء'),
            ),
          const Text('الكلمات الضعيفة تتكرر تلقائياً في تبويب «مراجعة».', style: TextStyle(fontSize: 12)),
        ]);
      },
    );
  }

  String _dayName(DateTime d) => const ['اث', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'][d.weekday - 1];

  Widget _stat(String e, String v, String l) => Expanded(
          child: Column(children: [
        Text(e, style: const TextStyle(fontSize: 28)),
        Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        Text(l, style: const TextStyle(fontSize: 12)),
      ]));
}
