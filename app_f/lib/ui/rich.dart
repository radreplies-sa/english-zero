import 'package:material_ui/material_ui.dart';

/// Renders the lesson markup (simple HTML subset + {{english}} + [[examples]]).
class RichBody extends StatelessWidget {
  final String html;
  const RichBody(this.html, {super.key});

  static final _block = RegExp(
      r'<(p|ul|ol|ex)>(.*?)</\1>|<table[^>]*>(.*?)</table>',
      dotAll: true);

  @override
  Widget build(BuildContext context) {
    var s = html.replaceAllMapped(RegExp(r'\[\[(.*?)\]\]', dotAll: true),
        (m) => '<ex>${m[1]}</ex>');
    final out = <Widget>[];
    final cs = Theme.of(context).colorScheme;
    for (final m in _block.allMatches(s)) {
      if (m[3] != null) {
        out.add(_table(context, m[3]!));
      } else if (m[1] == 'ex') {
        final parts = m[2]!.split(' / ');
        out.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12)),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in parts)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(_plain(p.trim()),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                  )
              ]),
        ));
      } else if (m[1] == 'ul' || m[1] == 'ol') {
        final items = RegExp(r'<li>(.*?)</li>', dotAll: true)
            .allMatches(m[2]!)
            .map((e) => e[1]!)
            .toList();
        out.add(Column(children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m[1] == 'ol' ? '${i + 1}. ' : '• ',
                    style: const TextStyle(fontSize: 16)),
                Expanded(child: _rich(context, items[i])),
              ]),
            )
        ]));
      } else {
        out.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: _rich(context, m[2]!)));
      }
    }
    if (out.isEmpty && s.trim().isNotEmpty) {
      out.add(Text(_plain(s).trim(), style: const TextStyle(fontSize: 16, height: 1.6)));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: out);
  }

  static String _plain(String s) => s.replaceAll(RegExp(r'<[^>]+>'), '').replaceAll('{{', '').replaceAll('}}', '');

  Widget _table(BuildContext context, String t) {
    final rows = RegExp(r'<tr>(.*?)</tr>', dotAll: true).allMatches(t);
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        for (final r in rows)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)))),
            child: Row(children: [
              for (final c in RegExp(r'<td>(.*?)</td>', dotAll: true).allMatches(r[1]!))
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _rich(context, c[1]!),
                )),
            ]),
          )
      ]),
    );
  }

  Widget _rich(BuildContext context, String s) {
    final spans = <InlineSpan>[];
    final re = RegExp(r'\{\{(.*?)\}\}|<b>(.*?)</b>', dotAll: true);
    var last = 0;
    final base = const TextStyle(fontSize: 16, height: 1.6);
    for (final m in re.allMatches(s)) {
      if (m.start > last) spans.add(TextSpan(text: _plain(s.substring(last, m.start))));
      if (m[1] != null) {
        spans.add(TextSpan(
            text: '\u2066${m[1]}\u2069',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary)));
      } else {
        spans.add(TextSpan(text: _plain(m[2]!), style: const TextStyle(fontWeight: FontWeight.w800)));
      }
      last = m.end;
    }
    if (last < s.length) spans.add(TextSpan(text: _plain(s.substring(last))));
    return Text.rich(TextSpan(children: spans, style: base));
  }
}
