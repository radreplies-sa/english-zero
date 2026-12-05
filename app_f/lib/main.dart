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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await AppDb.open();
  final repo = await ContentRepo.load();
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

class _EnglishAppState extends ConsumerState<EnglishApp> {
  bool ready = false;

  @override
  void initState() {
    super.initState();
    ref.read(appProvider.notifier).refresh().then((_) => setState(() => ready = true));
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
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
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
    const pages = [HomeTab(), ReviewTab(), DictionaryTab(), ProfileTab()];
    return Scaffold(
      appBar: AppBar(title: const Text('English من الصفر')),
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
          const NavigationDestination(icon: Icon(Icons.translate), label: 'القاموس'),
          const NavigationDestination(icon: Icon(Icons.person), label: 'ملفي'),
        ],
      ),
    );
  }
}
