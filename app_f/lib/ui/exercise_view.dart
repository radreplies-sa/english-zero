import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/exercises.dart';
import '../services/speech.dart';
import '../state.dart';
import 'pron_sheet.dart';

/// Shows one exercise. Calls [onDone] once with (correct) after the user
/// pressed "تحقق" and then "متابعة".
class ExerciseView extends ConsumerStatefulWidget {
  final Exercise ex;
  final void Function(bool correct) onDone;
  const ExerciseView(this.ex, this.onDone, {super.key});
  @override
  ConsumerState<ExerciseView> createState() => _ExerciseViewState();
}

class _ExerciseViewState extends ConsumerState<ExerciseView> {
  int? sel;
  bool checked = false;
  bool correct = false;
  final ctrl = TextEditingController();
  final placed = <int>[]; // indices into chips
  // match
  late List<String> leftItems, rightItems;
  Map<String, String> arToEn = {};
  String? selLeft;
  final matched = <String>{};
  int wrongTaps = 0;
  // speak
  String heard = '';
  bool listening = false;
  bool sttOk = true;
  int score = 0;
  Timer? _listenTimer;

  Exercise get ex => widget.ex;

  @override
  void initState() {
    super.initState();
    if (ex.type == ExType.match) {
      arToEn = {for (final p in ex.pairs) p[1]: p[0]};
      leftItems = [for (final p in ex.pairs) p[0]]..shuffle();
      rightItems = [for (final p in ex.pairs) p[1]]..shuffle();
    }
    if (ex.type == ExType.listenType) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _say());
    }
    if (ex.type == ExType.mcq && ex.speak != null && !ex.rtl) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _say());
    }
  }

  @override
  void dispose() {
    _listenTimer?.cancel();
    ctrl.dispose();
    super.dispose();
  }

  void _say([double? rate]) {
    if (ex.speak != null) ref.read(speechProvider).speak(ex.speak!, rate: rate);
  }

  void _check() {
    bool ok = false;
    switch (ex.type) {
      case ExType.mcq:
      case ExType.fill:
        ok = sel == ex.answer;
      case ExType.build:
        ok = placed.length == ex.target.length &&
            [for (final i in placed) ex.chips[i]].join(' ') == ex.target.join(' ');
      case ExType.listenType:
        ok = normEn(ctrl.text) == normEn(ex.text ?? '');
      case ExType.match:
        ok = wrongTaps <= 2;
      case ExType.speak:
        ok = score >= 70;
      case ExType.intro:
        ok = true;
    }
    setState(() {
      checked = true;
      correct = ok;
    });
  }

  bool get canCheck {
    switch (ex.type) {
      case ExType.mcq:
      case ExType.fill:
        return sel != null;
      case ExType.build:
        return placed.isNotEmpty;
      case ExType.listenType:
        return ctrl.text.trim().isNotEmpty;
      case ExType.match:
        return matched.length == ex.pairs.length;
      case ExType.speak:
        return heard.isNotEmpty;
      case ExType.intro:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Expanded(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(ex.prompt,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                _body(context),
              ]))),
      if (checked) _feedback(context, cs),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
        child: SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: checked
                ? () => widget.onDone(correct)
                : (canCheck ? _check : null),
            style: checked
                ? FilledButton.styleFrom(
                    backgroundColor: correct ? Colors.green.shade600 : Colors.red.shade600)
                : null,
            child: Text(checked ? 'متابعة' : 'تحقق',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    ]);
  }

  Widget _feedback(BuildContext context, ColorScheme cs) {
    String ans = '';
    switch (ex.type) {
      case ExType.mcq:
      case ExType.fill:
        ans = (ex.answer >= 0 && ex.answer < ex.options.length) ? ex.options[ex.answer] : '';
      case ExType.build:
        ans = ex.target.join(ex.hint == 'spell' ? '' : ' ');
      case ExType.listenType:
        ans = ex.text ?? '';
      default:
        ans = '';
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: (correct ? Colors.green : Colors.red).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(correct ? '✅ أحسنت!' : '❌ ليست الإجابة الصحيحة',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                color: correct ? Colors.green.shade800 : Colors.red.shade800)),
        if (!correct && ans.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('الإجابة: $ans', style: const TextStyle(fontSize: 16))),
        if (!correct && ex.why != null)
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('💡 ${ex.why}', style: const TextStyle(fontSize: 15))),
        if (ex.type == ExType.speak && score > 0)
          Text('دقة النطق: $score%'),
      ]),
    );
  }

  Widget _picHeader() => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18)),
        child: Center(child: Text(ex.pic!, style: const TextStyle(fontSize: 96))),
      );

  Widget _picOption(int i) {
    final cs = Theme.of(context).colorScheme;
    final isSel = sel == i;
    Color? bg;
    if (checked) {
      if (i == ex.answer) {
        bg = Colors.green.withValues(alpha: 0.25);
      } else if (isSel) {
        bg = Colors.red.withValues(alpha: 0.25);
      }
    } else if (isSel) {
      bg = cs.primaryContainer;
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(backgroundColor: bg),
      onPressed: checked ? null : () => setState(() => sel = i),
      child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(ex.options[i], style: const TextStyle(fontSize: 64))),
    );
  }

  Widget _speakBtn() => IconButton.filledTonal(
      iconSize: 30,
      onPressed: _say,
      icon: const Icon(Icons.volume_up_rounded));

  Widget _body(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    switch (ex.type) {
      case ExType.mcq:
      case ExType.fill:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (ex.pic != null) _picHeader(),
          if (ex.text != null)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                if (ex.speak != null && !ex.rtl) _speakBtn(),
                if (ex.speak != null && !ex.rtl) const SizedBox(width: 10),
                Expanded(
                    child: Directionality(
                  textDirection: ex.rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Text(ex.text!,
                      style: TextStyle(fontSize: ex.text!.length > 30 ? 19 : 26, fontWeight: FontWeight.w700)),
                )),
              ]),
            ),
          if (ex.grid)
            GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [for (var i = 0; i < ex.options.length; i++) _picOption(i)])
          else
            for (var i = 0; i < ex.options.length; i++) _option(context, i),
        ]);
      case ExType.listenType:
        return Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.filled(
                iconSize: 44,
                onPressed: _say,
                icon: const Icon(Icons.volume_up_rounded)),
            const SizedBox(width: 16),
            IconButton.filledTonal(
                iconSize: 30,
                tooltip: 'أبطأ',
                onPressed: () => _say(0.2),
                icon: const Icon(Icons.slow_motion_video_rounded)),
          ]),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: ctrl,
              enabled: !checked,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                  border: OutlineInputBorder(), hintText: 'اكتب ما سمعته'),
            ),
          ),
          if (ex.hint != null && checked)
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('المعنى: ${ex.hint}')),
        ]);
      case ExType.build:
        final isAr = ex.hint == 'ar';
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (ex.pic != null) _picHeader(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              if (ex.speak != null && isAr) _speakBtn(),
              Expanded(
                  child: Directionality(
                      textDirection: isAr ? TextDirection.ltr : TextDirection.rtl,
                      child: Text(ex.text ?? '', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)))),
            ]),
          ),
          const SizedBox(height: 16),
          Container(
            constraints: const BoxConstraints(minHeight: 90),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                border: Border.all(color: cs.outline), borderRadius: BorderRadius.circular(14)),
            child: Directionality(
              textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final i in placed)
                  ActionChip(
                      label: Text(ex.chips[i], style: const TextStyle(fontSize: 17)),
                      onPressed: checked ? null : () => setState(() => placed.remove(i))),
              ]),
            ),
          ),
          const SizedBox(height: 18),
          Directionality(
            textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
            child: Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              for (var i = 0; i < ex.chips.length; i++)
                if (!placed.contains(i))
                  FilledButton.tonal(
                      onPressed: checked ? null : () => setState(() => placed.add(i)),
                      child: Text(ex.chips[i], style: const TextStyle(fontSize: 17))),
            ]),
          ),
        ]);
      case ExType.match:
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Column(children: [
            for (final l in leftItems)
              _matchTile(l, true, matched.contains(l), selLeft == l),
          ])),
          const SizedBox(width: 12),
          Expanded(
              child: Column(children: [
            for (final r in rightItems)
              _matchTile(r, false, matched.contains(_enOf(r)), false),
          ])),
        ]);
      case ExType.speak:
        return Column(children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(ex.text ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
              if (ex.hint != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(ex.hint!)),
            ]),
          ),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _speakBtn(),
            const SizedBox(width: 24),
            IconButton.filled(
                iconSize: 48,
                style: IconButton.styleFrom(
                    backgroundColor: listening ? Colors.red : null),
                onPressed: checked ? null : _toggleListen,
                icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded)),
          ]),
          const SizedBox(height: 10),
          Text(listening ? 'جاري الاستماع...' : 'اضغط على الميكروفون وانطق الجملة'),
          if (heard.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('"$heard"', style: const TextStyle(fontSize: 17, fontStyle: FontStyle.italic)))),
          if (heard.isNotEmpty)
            TextButton.icon(
                onPressed: () => showPronSheet(context, ex.text ?? ''),
                icon: const Icon(Icons.spellcheck),
                label: const Text('افحص نطقك كلمة بكلمة')),
          if (!sttOk)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(children: [
                const Text('التعرف على الصوت غير متاح على هذا الجهاز بدون إنترنت. قيّم نفسك:',
                    textAlign: TextAlign.center),
                const SizedBox(height: 6),
                OutlinedButton(
                    onPressed: checked
                        ? null
                        : () {
                            setState(() {
                              heard = ex.text ?? '';
                              score = 100;
                            });
                          },
                    child: const Text('نطقتها بشكل صحيح')),
              ]),
            ),
        ]);
      case ExType.intro:
        return const SizedBox();
    }
  }

  String _enOf(String ar) => arToEn[ar] ?? '';

  Widget _matchTile(String t, bool left, bool done, bool selected) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
              backgroundColor: done
                  ? Colors.green.withValues(alpha: 0.2)
                  : (selected ? cs.primaryContainer : null)),
          onPressed: done || checked
              ? null
              : () {
                  if (left) {
                    setState(() => selLeft = t);
                    ref.read(speechProvider).speak(t);
                  } else if (selLeft != null) {
                    final en = _enOf(t);
                    if (en == selLeft) {
                      setState(() {
                        matched.add(en);
                        selLeft = null;
                      });
                    } else {
                      setState(() {
                        wrongTaps++;
                        selLeft = null;
                      });
                    }
                  }
                },
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(t, style: const TextStyle(fontSize: 17))),
        ),
      ),
    );
  }

  Widget _option(BuildContext context, int i) {
    final cs = Theme.of(context).colorScheme;
    final isSel = sel == i;
    Color? bg;
    if (checked) {
      if (i == ex.answer) {
        bg = Colors.green.withValues(alpha: 0.25);
      } else if (isSel) {
        bg = Colors.red.withValues(alpha: 0.25);
      }
    } else if (isSel) {
      bg = cs.primaryContainer;
    }
    final optIsAr = RegExp(r'[\u0600-\u06FF]').hasMatch(ex.options[i]);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 56,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
              backgroundColor: bg,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16)),
          onPressed: checked ? null : () => setState(() => sel = i),
          child: Align(
            alignment: optIsAr ? Alignment.centerRight : Alignment.centerLeft,
            child: Directionality(
              textDirection: optIsAr ? TextDirection.rtl : TextDirection.ltr,
              child: Text(ex.options[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleListen() async {
    final sp = ref.read(speechProvider);
    if (listening) {
      await sp.stopListening();
      setState(() => listening = false);
      return;
    }
    final ok = await sp.initStt();
    if (!ok) {
      setState(() => sttOk = false);
      return;
    }
    setState(() {
      listening = true;
      heard = '';
    });
    await sp.listen((t, done) {
      if (!mounted) return;
      setState(() {
        heard = t;
        score = speakScore(ex.text ?? '', t);
        if (done) listening = false;
      });
    });
    _listenTimer?.cancel();
    _listenTimer = Timer(const Duration(seconds: 14), () {
      if (mounted && listening) setState(() => listening = false);
    });
  }
}
