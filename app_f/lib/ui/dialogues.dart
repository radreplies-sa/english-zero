import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/extra.dart';
import '../core/models.dart';
import '../state.dart';
import 'practice.dart';

class DialoguesPage extends ConsumerWidget {
  const DialoguesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialoguesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('الحوارات')),
      body: d.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('تعذر تحميل الحوارات')),
        data: (list) => ListView(padding: const EdgeInsets.all(14), children: [
          for (final m in list)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: Text(m['icon'], style: const TextStyle(fontSize: 30)),
                title: Text(m['title'], style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('المستوى ${m['level']}'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DialoguePage(m as Map))),
              ),
            ),
        ]),
      ),
    );
  }
}

class DialoguePage extends ConsumerStatefulWidget {
  final Map d;
  const DialoguePage(this.d, {super.key});
  @override
  ConsumerState<DialoguePage> createState() => _DialoguePageState();
}

class _DialoguePageState extends ConsumerState<DialoguePage> {
  bool showAr = true;
  int? playing;
  int? myRole; // null = listening mode; 0 = I speak the first side, 1 = the second
  int step = 0;

  bool _mine(int i) => myRole != null && i % 2 == myRole;

  void _advance(List lines) {
    if (step + 1 >= lines.length) {
      setState(() => step = lines.length);
      return;
    }
    setState(() => step++);
    if (!_mine(step)) ref.read(speechProvider).speak(lines[step]['en']);
  }

  void _startRole(int role, List lines) {
    setState(() {
      myRole = role;
      step = 0;
    });
    if (!_mine(0)) ref.read(speechProvider).speak(lines[0]['en']);
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.d['lines'] as List;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.d['title'])),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        SwitchListTile(
            title: const Text('إظهار الترجمة العربية'),
            value: showAr,
            onChanged: (v) => setState(() => showAr = v)),
        const Text('اضغط على أي جملة لتسمعها بصوت واضح وبطيء. اضغط ➕ لإضافة الجملة إلى المراجعة.'),
        const SizedBox(height: 8),
        if (myRole == null)
          Wrap(spacing: 8, children: [
            OutlinedButton(onPressed: () => _startRole(0, lines), child: const Text('تمثيل أدوار: أبدأ أنا')),
            OutlinedButton(onPressed: () => _startRole(1, lines), child: const Text('تمثيل أدوار: أرد أنا')),
          ])
        else
          Row(children: [
            Expanded(
                child: Text(step >= lines.length
                    ? '🎉 أنهيت الحوار'
                    : (_mine(step) ? '🎤 دورك: اقرأ الجملة بصوت عالٍ ثم اضغط «قلتها»' : '🔊 اسمع الطرف الآخر')),
            ),
            TextButton(onPressed: () => setState(() => myRole = null), child: const Text('خروج')),
          ]),
        const SizedBox(height: 8),
        for (var i = 0; i < (myRole == null ? lines.length : (step + 1).clamp(0, lines.length)); i++)
          Align(
            alignment: i.isEven ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              constraints: const BoxConstraints(maxWidth: 320),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() => playing = i);
                  ref.read(speechProvider).speak(lines[i]['en']);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: playing == i
                          ? cs.primary.withValues(alpha: 0.25)
                          : (i.isEven ? cs.primaryContainer : cs.secondaryContainer),
                      borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(children: [
                          const Icon(Icons.volume_up_rounded, size: 20),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(lines[i]['en'],
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                        ])),
                    if (myRole == null)
                      Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                              tooltip: 'أضف للمراجعة',
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                final en = lines[i]['en'] as String;
                                await ref.read(dbProvider).ensureCard(
                                    en.toLowerCase(), en, lines[i]['ar'] as String, '', 'dialogue');
                                await ref.read(appProvider.notifier).refresh();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(content: Text('أُضيفت للمراجعة')));
                                }
                              })),
                    if (showAr)
                      Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(lines[i]['ar'], style: const TextStyle(fontSize: 15))),
                  ]),
                ),
              ),
            ),
          ),
        if (myRole != null && step < lines.length)
          FilledButton(
              onPressed: () => _advance(lines),
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(_mine(step) ? 'قلتها' : 'التالي'))),
        const SizedBox(height: 10),
        FilledButton(
            onPressed: () {
              final f = ExerciseFactory(const [], const []);
              final qs = [for (final q in widget.d['qs'] as List) Q.fromJson(q as Map)];
              runExercises(context, 'dlg-${widget.d['id']}', 'أسئلة الفهم',
                  [for (final q in qs) f.fromQ(q, '')]);
            },
            child: const Padding(padding: EdgeInsets.all(10), child: Text('اختبر فهمك'))),
      ]),
    );
  }
}
