import 'package:material_ui/material_ui.dart';
import '../core/models.dart';

/// A list of multiple-choice questions answered together, then checked.
class QuizBlock extends StatefulWidget {
  final List<Q> qs;
  final void Function(int correct, int total) onSubmit;
  const QuizBlock(this.qs, this.onSubmit, {super.key});
  @override
  State<QuizBlock> createState() => _QuizBlockState();
}

class _QuizBlockState extends State<QuizBlock> {
  late final List<int?> sel = List<int?>.filled(widget.qs.length, null);
  bool done = false;
  int score = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < widget.qs.length; i++) ...[
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text('${i + 1}. ${widget.qs[i].q}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
        ),
        for (var j = 0; j < widget.qs[i].o.length; j++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  backgroundColor: done
                      ? (j == widget.qs[i].a
                          ? Colors.green.withValues(alpha: 0.25)
                          : (sel[i] == j ? Colors.red.withValues(alpha: 0.25) : null))
                      : (sel[i] == j ? cs.primaryContainer : null)),
              onPressed: done ? null : () => setState(() => sel[i] = j),
              child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(widget.qs[i].o[j], style: const TextStyle(fontSize: 16))),
            ),
          ),
      ],
      const SizedBox(height: 16),
      if (!done)
        FilledButton(
            onPressed: widget.qs.isNotEmpty && sel.every((e) => e != null)
                ? () {
                    var c = 0;
                    for (var i = 0; i < widget.qs.length; i++) {
                      if (sel[i] == widget.qs[i].a) c++;
                    }
                    setState(() {
                      done = true;
                      score = c;
                    });
                    widget.onSubmit(c, widget.qs.length);
                  }
                : null,
            child: const Padding(padding: EdgeInsets.all(8), child: Text('تحقق من الإجابات')))
      else
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
          child: Text('نتيجتك: $score من ${widget.qs.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      const SizedBox(height: 20),
    ]);
  }
}
