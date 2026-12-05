import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/study_goal.dart';
import '../state.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final n = ref.read(appProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(children: [
        ListTile(title: const Text('المظهر')),
        RadioGroup<String>(
          groupValue: app.theme,
          onChanged: (v) => n.setKv('theme', v ?? 'system'),
          child: const Column(children: [
            RadioListTile<String>(title: Text('حسب النظام'), value: 'system'),
            RadioListTile<String>(title: Text('فاتح'), value: 'light'),
            RadioListTile<String>(title: Text('داكن'), value: 'dark'),
          ]),
        ),
        const Divider(),
        const ListTile(
            title: Text('سرعة النطق'),
            subtitle: Text('كلما كان الرقم أقل كان الصوت أبطأ وأوضح')),
        RadioGroup<String>(
          groupValue: app.ttsRate <= 0.25 ? '0.22' : (app.ttsRate <= 0.4 ? '0.34' : '0.5'),
          onChanged: (v) async {
            final r = double.tryParse(v ?? '') ?? 0.34;
            ref.read(speechProvider).baseRate = r;
            await n.setKv('tts', '$r');
            ref.read(speechProvider).speak('Hello, how are you today?');
          },
          child: const Column(children: [
            RadioListTile<String>(title: Text('بطيء جداً'), value: '0.22'),
            RadioListTile<String>(title: Text('بطيء وواضح (الافتراضي)'), value: '0.34'),
            RadioListTile<String>(title: Text('عادي'), value: '0.5'),
          ]),
        ),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
                'جودة الصوت تعتمد على محرك الصوت في هاتفك. للحصول على صوت أوضح: إعدادات الهاتف > اللغة > تحويل النص إلى كلام > Google > ثبّت بيانات صوت English (US) لتعمل دون إنترنت.',
                style: TextStyle(fontSize: 13))),
        const Divider(),
        ListTile(
            title: const Text('الهدف اليومي'),
            subtitle: const Text('هدف ثانوي للنقاط (الهدف الرئيسي بالدقائق)'),
            trailing: DropdownButton<int>(
              value: [20, 50, 100, 150].contains(app.goal) ? app.goal : 50,
              items: const [
                DropdownMenuItem(value: 20, child: Text('20 (خفيف)')),
                DropdownMenuItem(value: 50, child: Text('50 (عادي)')),
                DropdownMenuItem(value: 100, child: Text('100 (جاد)')),
                DropdownMenuItem(value: 150, child: Text('150 (مكثف)')),
              ],
              onChanged: (v) => n.setKv('goal', '${v ?? 50}'),
            )),
        ListTile(
            title: const Text('هدف الدراسة اليومي بالدقائق'),
            subtitle: Text('${app.goalMinutes} دقيقة فعلية يومياً${app.intensive ? ' (مكثف)' : ''}'),
            trailing: DropdownButton<int>(
              value: minuteGoals.contains(app.minutesGoal) ? app.minutesGoal : 20,
              items: [
                for (final m in minuteGoals)
                  DropdownMenuItem(value: m, child: Text(m == 60 ? 'ساعة' : '$m دقيقة')),
              ],
              onChanged: (v) async {
                await n.setKv('mg', '${v ?? 20}');
                await n.rearmReminders();
              },
            )),
        SwitchListTile(
          title: const Text('وضع مكثف'),
          subtitle: const Text('يرفع هدفك بمقدار النصف (مثلاً 20 دقيقة تصبح 30)'),
          value: app.intensive,
          onChanged: (v) async {
            await n.setKv('intensive', v ? '1' : '0');
            await n.rearmReminders();
          },
        ),
        SwitchListTile(
          title: const Text('تذكير يومي'),
          subtitle: Text(
              'الساعة ${app.remindHour.toString().padLeft(2, '0')}:${app.remindMin.toString().padLeft(2, '0')}'),
          value: app.remind,
          onChanged: (v) async {
            final r = ref.read(reminderProvider);
            if (v) {
              await r.requestPermission();
            } else {
              await r.cancel();
            }
            await n.setKv('remind', v ? '1' : '0');
            if (v) await n.rearmReminders();
          },
        ),
        ListTile(
          title: const Text('وقت التذكير'),
          trailing: const Icon(Icons.access_time),
          onTap: () async {
            final t = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: app.remindHour, minute: app.remindMin));
            if (t != null) {
              await n.setKv('rh', '${t.hour}');
              await n.setKv('rm', '${t.minute}');
              await n.rearmReminders();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('تم حفظ وقت التذكير: ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')));
              }
            }
          },
        ),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
                'عن التذكيرات: يصلك تذكير يومي في الوقت الذي تختاره، وتنبيه مسائي بعده بساعتين إن لم يكتمل هدفك. '
                'المدة تُحسب من وقت استخدامك الفعلي للتطبيق ويبقى كل شيء على جهازك دون تتبع. '
                'على أندرويد 13 وما بعده يجب السماح بالإشعارات عند الطلب. وبعض الهواتف توفّر البطارية فتؤخر الإشعارات أو توقفها: '
                'إن لم تصلك فاستثنِ التطبيق من توفير البطارية في إعدادات الهاتف. '
                'يُجدَّد التنبيه كلما فتحت التطبيق، فإن لم تفتحه أيام فقد لا يصلك سوى تنبيه واحد.',
                style: TextStyle(fontSize: 13, height: 1.5))),
        const Divider(),
        ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('شكر ومصادر وعن التطبيق'),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AboutPage()))),
      ]),
    );
  }
}

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.read(contentProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('شكر ومصادر')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text('English من الصفر', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('${r.totalUnits} وحدة، ${r.totalLessons} درساً، ${r.totalWords} كلمة. يعمل بالكامل بدون إنترنت.'),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14)),
          child: const Text(
              'هذا التطبيق مجاني بالكامل لوجه الله تعالى، صدقة جارية عن صاحبه ووالدته، وليس للبيع. '
              'لا يجمع بياناتك ولا يحتوي على إعلانات. إن نفعك فادعُ لوالدته بالرحمة وادعُ له بالتوفيق وتيسير حاله، وشاركه مع من تحب.',
              style: TextStyle(fontSize: 16, height: 1.6)),
        ),
        const SizedBox(height: 18),
        const Text('شكر لأصحاب البيانات المفتوحة',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 6),
        const Text('شكراً لمتطوعي Tatoeba وويكاموس وwordfreq على عملهم المفتوح الذي جعل هذا التطبيق ممكناً.'),
        const SizedBox(height: 18),
        const Text('المصادر والتراخيص', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 8),
        const Text(
            '• جمل الأمثلة وترجماتها العربية: مشروع Tatoeba (tatoeba.org)، رخصة CC BY 2.0 FR، من إسهامات متطوعين.\n\n'
            '• القاموس الإنجليزي-العربي وبعض معاني الكلمات: ويكاموس (Wiktionary) عبر kaikki.org، رخصة CC BY-SA 4.0. التعديلات: اختيار وتصفية وإعادة ترتيب.\n\n'
            '• ترتيب الكلمات حسب الشيوع: مكتبة wordfreq (Apache 2.0، بيانات بمصادر مفتوحة).\n\n'
            '• الدروس والقواعد والتمارين والمفردات المصنفة بالمواضيع: محتوى أصلي كُتب لهذا التطبيق.\n\n'
            '• النطق يستخدم صوت الإنجليزية المثبت في هاتفك (محرك تحويل النص إلى كلام)، ويعمل دون إنترنت إذا كان صوت الإنجليزية محمّلاً.\n\n'
            'القاموس قد يحتوي على معانٍ غير دقيقة في بعض الكلمات النادرة. والدروس مراجعة ومصححة بدرجة أكبر من القاموس.'),
      ]),
    );
  }
}
