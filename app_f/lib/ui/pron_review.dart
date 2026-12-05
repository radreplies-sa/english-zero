import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/pron.dart';
import '../state.dart';
import 'pron_sheet.dart';

class PronItem {
  final String en;
  final String? ar;
  const PronItem(this.en, [this.ar]);
}

/// After a lesson: the learner says each word or sentence and sees, per word,
/// whether the speech recogniser understood it. It compares recognised words,
/// not sounds, so green means "understood", not "perfect".
class PronReviewScreen extends ConsumerStatefulWidget {
  final String title;
  final List<PronItem> items;
  const PronReviewScreen({super.key, required this.title, required this.items});
  @override
  ConsumerState<PronReviewScreen> createState() => _PronReviewState();
}

class _PronReviewState extends ConsumerState<PronReviewScreen> {
  final Map<String, PronReport> results = {};

  @override
  Widget build(BuildContext context) {
    final done = results.values.where((r) => r.perfect).length;
    return Scaffold(
      appBar: AppBar(title: Text('نطق: ${widget.title}')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Text('قل كل كلمة أو جملة بصوت واضح. يظهر لك لكل كلمة: صحيحة أو خاطئة مع الكلمة المطلوبة.',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        const Text('ملاحظة: التطبيق يقارن الكلمات التي فهمها التعرف على الكلام، ولا يقيس الأصوات. الأخضر يعني «مفهوم» وليس «مثالي».',
            style: TextStyle(fontSize: 12.5, color: Colors.grey)),
        const SizedBox(height: 8),
        Text('مفهومة: $done من ${widget.items.length}', style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final it in widget.items) _row(it),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('تم')),
      ]),
    );
  }

  Widget _row(PronItem it) {
    final r = results[it.en];
    Color c = Colors.grey;
    String status = 'لم تُجرَّب بعد';
    if (r != null) {
      if (r.heardNothing) {
        status = 'لم يُسمع شيء';
        c = Colors.orange;
      } else if (r.perfect) {
        status = 'مفهومة ✓';
        c = Colors.green;
      } else {
        status = 'تحتاج مراجعة';
        c = Colors.red;
      }
    }
    return Card(
        child: ListTile(
      title: Text(it.en, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (it.ar != null) Text(it.ar!),
        Text(status, style: TextStyle(color: c, fontWeight: FontWeight.w600)),
        if (r != null && !r.perfect && !r.heardNothing)
          Text('المطلوب: ${r.problems.map((w) => w.word).join('، ')}', textDirection: TextDirection.ltr),
      ]),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: const Icon(Icons.volume_up), onPressed: () => ref.read(speechProvider).speak(it.en)),
        IconButton.filledTonal(
            icon: const Icon(Icons.mic),
            onPressed: () => showPronSheet(context, it.en, ar: it.ar, onResult: (rep) {
                  if (mounted) setState(() => results[it.en] = rep);
                })),
      ]),
    ));
  }
}
