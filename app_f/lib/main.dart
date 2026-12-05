import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'core/content_repo.dart';
import 'data/db.dart';
import 'state.dart';
import 'ui/dictionary.dart';
import 'ui/home.dart';
import 'ui/onboarding.dart';
import 'ui/profile.dart';
import 'ui/review.dart';
import 'ui/practice.dart';
import 'ui/exam_prep.dart';
import 'ui/invite.dart';
import 'ui/welcome_glow.dart';
import 'core/extra.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppDb db;
  final ContentRepo repo;
  try {
    db = await AppDb.open();
    repo = await ContentRepo.load();
    try {
      await loadPics();
    } catch (_) {} // pictures are optional; the app works without them
  } catch (e) {
    runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'تعذر تشغيل التطبيق. أعد تشغيله، وإذا استمرت المشكلة فتحقق من مساحة التخزين أو أعد تثبيت التطبيق (تقدمك محفوظ على الجهاز ما لم تُحذف بيانات التطبيق).',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18)))))));
    return;
  }
  runApp(ProviderScope(
    overrides: [dbProvider.overrideWithValue(db), contentProvider.overrideWithValue(repo)],
    child: const EnglishApp(),
  ));
}

class EnglishApp extends ConsumerStatefulWidget {
  const EnglishApp({super.key});
  @override
  ConsumerState<EnglishApp> createState() => _EnglishAppState();
}

class _EnglishAppState extends ConsumerState<EnglishApp> with WidgetsBindingObserver {
  bool ready = false;
  DateTime lastTouch = DateTime.fromMillisecondsSinceEpoch(0);
  bool foreground = true;
  Timer? clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!ready || !foreground) return;
      if (DateTime.now().difference(lastTouch).inSeconds < 60) {
        ref.read(appProvider.notifier).addStudySeconds(15);
      }
    });
    () async {
      try {
        await ref.read(appProvider.notifier).refresh();
      } catch (_) {} // start with defaults rather than a stuck spinner
      if (!mounted) return;
      ref.read(speechProvider).baseRate = ref.read(appProvider).ttsRate;
      setState(() => ready = true);
      try {
        await ref.read(appProvider.notifier).rearmReminders();
      } catch (_) {}
    }();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState st) {
    foreground = st == AppLifecycleState.resumed;
    if (foreground && ready) {
      () async {
        try {
          await ref.read(appProvider.notifier).refresh();
          await ref.read(appProvider.notifier).rearmReminders();
        } catch (_) {}
      }();
    }
  }

  @override
  void dispose() {
    clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final mode = switch (app.theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    ThemeData t(Brightness b) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B8A5A), brightness: b),
        fontFamily: null,
        fontFamilyFallback: const ['NotoArabicTest'],
        appBarTheme: const AppBarTheme(centerTitle: true));
    return MaterialApp(
      title: 'English من الصفر',
      debugShowCheckedModeBanner: false,
      theme: t(Brightness.light),
      darkTheme: t(Brightness.dark),
      themeMode: mode,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      builder: (c, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => lastTouch = DateTime.now(),
              onPointerMove: (_) => lastTouch = DateTime.now(),
              child: Stack(children: [child!, const WelcomeGlow()]))),
      home: !ready
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (app.onboarded ? const Shell() : const OnboardingPage()),
    );
  }
}

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final due = ref.watch(appProvider).due;
    const pages = [HomeTab(), ReviewTab(), PracticeTab(), DictionaryTab(), ExamPrepTab(), ProfileTab()];
    return Scaffold(
      appBar: AppBar(title: const Text('English من الصفر'), actions: [
        IconButton(
            tooltip: 'القاموس',
            icon: const Icon(Icons.translate),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('القاموس')),
                        body: const DictionaryTab())))),
        IconButton(
            tooltip: 'شارك التطبيق',
            icon: const Icon(Icons.share),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const InvitePage()))),
      ]),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) {
          setState(() => tab = i);
          ref.read(appProvider.notifier).refresh();
        },
        destinations: [
          const NavigationDestination(icon: Icon(Icons.route), label: 'التعلم'),
          NavigationDestination(
              icon: Badge(isLabelVisible: due > 0, label: Text('$due'), child: const Icon(Icons.replay)),
              label: 'مراجعة'),
          const NavigationDestination(icon: Icon(Icons.extension), label: 'تدريب'),
          const NavigationDestination(icon: Icon(Icons.menu_book), label: 'القاموس'),
          const NavigationDestination(icon: Icon(Icons.school), label: 'IELTS'),
          const NavigationDestination(icon: Icon(Icons.person), label: 'ملفي'),
        ],
      ),
    );
  }
}
