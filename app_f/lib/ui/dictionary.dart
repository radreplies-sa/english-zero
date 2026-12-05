import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/content_repo.dart';
import '../state.dart';
import 'pron_sheet.dart';

class DictionaryTab extends ConsumerStatefulWidget {
  const DictionaryTab({super.key});
  @override
  ConsumerState<DictionaryTab> createState() => _DictionaryTabState();
}

class _DictionaryTabState extends ConsumerState<DictionaryTab> {
  String q = '';

  List<DictEntry> _search(List<DictEntry> all) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return all.take(60).toList();
    final isAr = RegExp(r'[\u0600-\u06FF]').hasMatch(s);
    final exact = <DictEntry>[], starts = <DictEntry>[], has = <DictEntry>[];
    for (final e in all) {
      if (isAr) {
        if (e.ar.contains(s)) has.add(e);
      } else {
        final w = e.en.toLowerCase();
        if (w == s) {
          exact.add(e);
        } else if (w.startsWith(s)) {
          starts.add(e);
        } else if (s.length > 2 && w.contains(s)) {
          has.add(e);
        }
      }
    }
    starts.sort((a, b) => a.en.length.compareTo(b.en.length));
    return [...exact, ...starts, ...has].take(80).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dict = ref.watch(dictProvider);
    final sp = ref.read(speechProvider);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(14),
        child: TextField(
          onChanged: (v) => setState(() => q = v),
          decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'ابحث بالإنجليزية أو بالعربية',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        ),
      ),
      Expanded(
          child: dict.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('تعذر تحميل القاموس')),
        data: (all) {
          final r = _search(all);
          if (r.isEmpty) return const Center(child: Text('لا نتائج'));
          return ListView.separated(
            itemCount: r.length + 1,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (c, i) {
              if (i == r.length) {
                return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                        'القاموس مبني من بيانات ويكاموس المفتوحة (CC BY-SA) وقد تحتوي بعض المعاني على أخطاء. تأكد من المعنى من الجمل والدروس.',
                        style: TextStyle(fontSize: 12)));
              }
              final e = r[i];
              return ListTile(
                title: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(children: [
                      Text(e.en, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Text(e.pos, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ])),
                subtitle: Text(e.ar, style: const TextStyle(fontSize: 17)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: 'افحص نطقك',
                      icon: const Icon(Icons.mic_rounded),
                      onPressed: () => showPronSheet(context, e.en, ar: e.ar)),
                  IconButton(icon: const Icon(Icons.volume_up_rounded), onPressed: () => sp.speak(e.en)),
                ]),
              );
            },
          );
        },
      )),
    ]);
  }
}
