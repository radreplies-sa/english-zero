import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/pron.dart';
import '../state.dart';

/// Opens the pronunciation check for a word or a sentence.
void showPronSheet(BuildContext context, String text,
    {String? ar, void Function(PronReport)? onResult}) {
  showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PronSheet(text: text, ar: ar, onResult: onResult));
}

class PronSheet extends ConsumerStatefulWidget {
  final String text;
  final String? ar;
  final void Function(PronReport)? onResult;
  const PronSheet({super.key, required this.text, this.ar, this.onResult});
  @override
  ConsumerState<PronSheet> createState() => _PronSheetState();
}

class _PronSheetState extends ConsumerState<PronSheet> {
  bool listening = false;
  bool sttOk = true;
  bool allowOnline = false;
  bool problem = false;
  bool noPermission = false;
  bool noMatch = false;
  String heard = '';
  PronReport? rep;
  Timer? _timer;

  bool get _isWord => !widget.text.trim().contains(' ');

  @override
  void dispose() {
    _timer?.cancel();
    final sp = ref.read(speechProvider);
    sp.onError = null;
    sp.onStatus = null;
    sp.stopListening();
    sp.stopSpeak();
    super.dispose();
  }

  void _finish() {
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      listening = false;
      if (heard.trim().isEmpty) {
        noMatch = true;
        rep = null;
      } else {
        rep = comparePron(widget.text, heard);
        widget.onResult?.call(rep!);
      }
    });
  }

  Future<void> _mic() async {
    final sp = ref.read(speechProvider);
    if (listening) {
      await sp.stopListening();
      return;
    }
    await sp.stopSpeak();
    final ok = await sp.initStt();
    if (!ok) {
      if (mounted) setState(() => sttOk = false);
      return;
    }
    setState(() {
      listening = true;
      heard = '';
      rep = null;
      problem = false;
      noPermission = false;
      noMatch = false;
    });
    sp.onError = (code) {
      if (!mounted) return;
      if (code.contains('no_match') || code.contains('speech_timeout')) {
        _finish();
      } else {
        _timer?.cancel();
        setState(() {
          listening = false;
          if (code.contains('permission')) {
            noPermission = true;
          } else {
            problem = true;
          }
        });
      }
    };
    await sp.listen((t, done) {
      if (!mounted) return;
      heard = t;
      if (done) {
        _finish();
      } else {
        setState(() {});
      }
    }, onDevice: !allowOnline);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 14), () {
      if (mounted && listening) _finish();
    });
  }

  Color _color(WordState s) {
    switch (s) {
      case WordState.ok:
        return Colors.green;
      case WordState.close:
        return Colors.orange;
      case WordState.missed:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = ref.read(speechProvider);
    final r = rep;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('افحص نطقك', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Directionality(
              textDirection: TextDirection.ltr,
              child: Text(widget.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
          if (widget.ar != null && widget.ar!.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(widget.ar!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17))),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton.icon(
                onPressed: () => sp.speak(widget.text, rate: _isWord ? 0.2 : 0.26),
                icon: const Icon(Icons.slow_motion_video),
                label: const Text('استمع ببطء')),
            const SizedBox(width: 10),
            OutlinedButton.icon(
                onPressed: () => sp.speak(widget.text, rate: 0.45),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('عادي')),
          ]),
          const SizedBox(height: 14),
          Center(
              child: IconButton.filled(
                  iconSize: 52,
                  style: IconButton.styleFrom(backgroundColor: listening ? Colors.red : null),
                  onPressed: _mic,
                  icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded))),
          const SizedBox(height: 6),
          Text(listening ? 'جاري الاستماع... انطق ثم توقف' : 'اضغط الميكروفون وانطق',
              textAlign: TextAlign.center),
          if (heard.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('فهم الجهاز: "$heard"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)))),
          if (!sttOk) _info('التعرف على الصوت غير متاح على هذا الجهاز. يعمل الفحص بخدمة التعرف على الكلام في أندرويد (Google). فعّلها من إعدادات الهاتف أو ثبّت تطبيق Google، وتأكد من السماح بالميكروفون. يمكنك الاستماع للنطق البطيء وتقليده.'),
          if (noPermission) _info('لا يوجد إذن للميكروفون. فعّله من إعدادات التطبيق ثم أعد المحاولة.'),
          if (problem) ...[
            _info(allowOnline
                ? 'تعذر التعرف على الصوت الآن. تأكد من اتصال الإنترنت وخدمة Google ثم أعد المحاولة.'
                : 'التعرف على الصوت بدون إنترنت غير متاح لديك. لتفعيله: إعدادات الهاتف > اللغة والإدخال > الإدخال الصوتي (Google) > التعرف على الكلام دون اتصال > نزّل English. قد تختلف التسمية حسب الجهاز.'),
            if (!allowOnline)
              OutlinedButton(
                  onPressed: () => setState(() {
                        allowOnline = true;
                        problem = false;
                      }),
                  child: const Text('استخدم التعرف عبر الإنترنت (يرسل الصوت إلى خدمة Google)')),
          ],
          if (noMatch) _info(pronFeedback(const PronReport([], [], 0, true))),
          if (r != null) ...[
            const SizedBox(height: 14),
            Directionality(
                textDirection: TextDirection.ltr,
                child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                  for (final w in r.words)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: _color(w.state).withValues(alpha: 0.15),
                          border: Border.all(color: _color(w.state)),
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(w.word, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _color(w.state))),
                        if (w.state == WordState.close) Text('سُمعت: ${w.heardAs}', style: const TextStyle(fontSize: 12)),
                        if (w.state == WordState.missed) const Text('لم تُفهم', style: TextStyle(fontSize: 12)),
                      ]),
                    ),
                ])),
            const SizedBox(height: 10),
            Text('الفهم: ${r.score}%', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(pronFeedback(r), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            for (final t in pronTips(r))
              Padding(padding: const EdgeInsets.only(top: 6), child: Text('• $t')),
            const SizedBox(height: 8),
            FilledButton.icon(
                onPressed: _mic, icon: const Icon(Icons.refresh), label: const Text('حاول مرة أخرى')),
          ],
          const SizedBox(height: 14),
          const Text(
              'ملاحظة صادقة: هذا الفحص يقارن الكلمات التي فهمها التعرف على الصوت بالكلمات المطلوبة. لا يقيس الأصوات الدقيقة ولا يكشف كل أخطاء النطق، وقد يخطئ مع اللهجات أو الضجيج. الأخضر معناه أن الجهاز فهم الكلمة، وليس أن نطقك مثالي. لا يحفظ التطبيق صوتك.',
              style: TextStyle(fontSize: 12)),
        ]),
      ),
    );
  }

  Widget _info(String t) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)));
}
