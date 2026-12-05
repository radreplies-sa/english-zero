import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../core/extra.dart';
import '../core/models.dart';
import '../state.dart';
import 'practice.dart';
import 'rich.dart';

class _Topic {
  final String level, name, html;
  final List<Q> qs;
  _Topic(this.level, this.name, this.html, this.qs);
}

class GrammarHubPage extends ConsumerStatefulWidget {
  const GrammarHubPage({super.key});
  @override
  ConsumerState<GrammarHubPage> createState() => _GrammarHubState();
}

class _GrammarHubState extends ConsumerState<GrammarHubPage> {
  String filter = '';

  List<_Topic> _topics(List extra) {
    final repo = ref.read(contentProvider);
    final out = <_Topic>[];
    for (final lv in repo.all) {
      for (final u in lv.units) {
        for (final l in u.lessons) {
          if (l.type == LessonType.grammar) {
            out.add(_Topic(lv.code, l.name, l.html, l.qs));
          }
        }
      }
      for (final e in extra) {
        if (e['level'] == lv.code) {
          out.add(_Topic(lv.code, e['n'], e['h'],
              [for (final q in e['q'] as List) Q.fromJson(q as Map)]));
        }
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final extra = ref.watch(grammarExtraProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('مرجع القواعد')),
      body: extra.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => const Center(child: Text('تعذر تحميل القواعد')),
        data: (ex) {
          final all = _topics(ex)
              .where((t) => filter.isEmpty || t.name.toLowerCase().contains(filter.toLowerCase()))
              .toList();
          return ListView(padding: const EdgeInsets.all(14), children: [
            TextField(
              onChanged: (v) => setState(() => filter = v.trim()),
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'ابحث عن موضوع (مثل: Passive أو الماضي)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            Text('${all.length} موضوعاً', style: const TextStyle(fontSize: 13)),
            for (final c in levelCodes) ...[
              if (all.any((t) => t.level == c))
                Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 4),
                    child: Text('$c  ${levelNamesAr[c]}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              for (final t in all.where((t) => t.level == c))
                ListTile(
                  title: Text(t.name),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => GrammarTopicPage(t.name, t.html, t.qs))),
                ),
            ],
          ]);
        },
      ),
    );
  }
}

class GrammarTopicPage extends StatelessWidget {
  final String name, html;
  final List<Q> qs;
  const GrammarTopicPage(this.name, this.html, this.qs, {super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name, style: const TextStyle(fontSize: 16))),
      body: Column(children: [
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(18), child: RichBody(html))),
        if (qs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                  onPressed: () {
                    final f = ExerciseFactory(const [], const []);
                    final list = [for (final q in qs) f.fromQ(q, '')]..shuffle();
                    runExercises(context, 'gram-${_stableId(name)}', name, list);
                  },
                  child: const Text('تمرّن على هذا الموضوع', style: TextStyle(fontSize: 17))),
            ),
          ),
      ]),
    );
  }
}

/// Stable across runs and devices (String.hashCode is not guaranteed to be).
String _stableId(String s) {
  var h = 0x811c9dc5;
  for (final u in s.codeUnits) {
    h = ((h ^ u) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16);
}
