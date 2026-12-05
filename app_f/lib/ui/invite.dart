import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../state.dart';
import 'practice.dart';

const pageUrl = 'https://radreplies-sa.github.io/english-zero/';

String _newCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
}

String inviteText(String code) =>
    'أتعلم الإنجليزية من الصفر إلى الاحتراف مجاناً وبدون إنترنت مع تطبيق «English من الصفر»: '
    'قواعد وصور وحوارات ونطق بطيء واضح وتحضير IELTS/TOEFL. حمّله من هنا: $pageUrl?ref=$code';

Future<void> shareApp(String code) async {
  try {
    await shareChannel.invokeMethod('share', {'text': inviteText(code)});
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: inviteText(code)));
  }
}

class InvitePage extends ConsumerStatefulWidget {
  const InvitePage({super.key});
  @override
  ConsumerState<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends ConsumerState<InvitePage> {
  final ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    if ((app.kv['invite'] ?? '').isEmpty) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => ref.read(appProvider.notifier).setKv('invite', _newCode()));
    }
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final code = app.kv['invite'] ?? '......';
    final by = app.kv['invitedBy'] ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('شارك التطبيق')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('ادعُ أصدقاءك', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('رمز دعوتك الشخصي:'),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14)),
          child: Center(
              child: Text(code,
                  style: const TextStyle(fontSize: 32, letterSpacing: 6, fontWeight: FontWeight.w800))),
        ),
        FilledButton.icon(
            onPressed: () => shareApp(code),
            icon: const Icon(Icons.share),
            label: const Padding(padding: EdgeInsets.all(10), child: Text('شارك عبر واتساب أو أي تطبيق'))),
        const SizedBox(height: 8),
        OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: inviteText(code)));
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('تم نسخ رسالة الدعوة')));
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('نسخ رسالة الدعوة')),
        const SizedBox(height: 22),
        const Text('من دعاك؟', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        if (by.isNotEmpty)
          Text('دعاك صاحب الرمز: $by')
        else
          Row(children: [
            Expanded(
                child: TextField(
                    controller: ctrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                        border: OutlineInputBorder(), hintText: 'رمز صديقك (اختياري)'))),
            const SizedBox(width: 8),
            FilledButton(
                onPressed: () {
                  final v = ctrl.text.trim().toUpperCase();
                  if (v.isNotEmpty) ref.read(appProvider.notifier).setKv('invitedBy', v);
                },
                child: const Text('حفظ')),
          ]),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14)),
          child: const Text(
              'خصوصيتك: التطبيق لا يرسل أي بيانات ولا يتتبعك، ولا يوجد خادم. '
              'لهذا لا يستطيع أحد (ولا نحن) معرفة من حمّل التطبيق أو من دعا من. '
              'الرمز والرسالة لمساعدتك على المشاركة فقط، ورمز من دعاك محفوظ على جهازك وحده.'),
        ),
      ]),
    );
  }
}
