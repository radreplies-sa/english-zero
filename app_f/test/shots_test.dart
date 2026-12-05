import 'dart:io';
import 'dart:ui' show ImageByteFormat;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:english_zero/core/content_repo.dart';
import 'package:english_zero/data/db.dart';
import 'package:english_zero/main.dart';
import 'package:english_zero/state.dart';

Future<void> font(String fam, List<String> files) async {
  if (!files.any((f) => File(f).existsSync())) return;
  final l = FontLoader(fam);
  for (final f in files) {
    if (!File(f).existsSync()) continue;
    l.addFont(Future.value(ByteData.view(Uint8List.fromList(File(f).readAsBytesSync()).buffer)));
  }
  await l.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  testWidgets('shots', (t) async {
    await font('Roboto', ['/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf']);
    await font('NotoArabicTest', ['/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf']);
    await font('MaterialIcons', [(Platform.environment['HOME'] ?? '') + '/android/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf', (Platform.environment['FLUTTER_ROOT'] ?? '/nonexistent') + '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    t.view.physicalSize = const Size(1080, 2160);
    t.view.devicePixelRatio = 2.75;
    final repo = (await t.runAsync(() => ContentRepo.load()))!;
    final db = (await t.runAsync(() => AppDb.open(path: inMemoryDatabasePath)))!;
    final key = GlobalKey();
    int n = 0;
    Future<void> shot(String name) async {
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(() async {
        final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1.0);
        final d = await img.toByteData(format: ImageByteFormat.png);
        File('/tmp/shots/${(++n).toString().padLeft(2, '0')}_$name.png').writeAsBytesSync(d!.buffer.asUint8List());
      });
    }
    Directory('/tmp/shots').createSync(recursive: true);
    Future<void> boot() async {
      await t.pumpWidget(RepaintBoundary(key: key, child: ProviderScope(
          key: UniqueKey(),
          overrides: [dbProvider.overrideWithValue(db), contentProvider.overrideWithValue(repo!)],
          child: const EnglishApp())));
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(seconds: 5)); // let the welcome note finish
    }
    await boot();
    await shot('onboarding');
    await t.runAsync(() async {
      await db.setKv('onboarded', '1');
      await db.setKv('theme', 'light');
      await db.setKv('name', 'محمد');
    });
    await boot();
    await shot('home');
    // open first unit
    final unitTitle = repo.all.first.units.first.title;
    if (find.text(unitTitle).evaluate().isNotEmpty) {
      await t.tap(find.text(unitTitle).first);
      await t.pump(const Duration(milliseconds: 500));
      await shot('unit');
      await t.tap(find.byType(ListTile).first);
      await t.pump(const Duration(milliseconds: 500));
      await shot('lesson_intro');
      for (var i = 0; i < 3; i++) {
        final b = find.byType(FilledButton);
        if (b.evaluate().isEmpty) break;
        await t.tap(b.first, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 500));
        await shot('lesson_step$i');
      }
    }
    Future<void> tryTap(String lab, String name) async {
      try {
        final f = find.text(lab);
        if (f.evaluate().isEmpty) return;
        await t.ensureVisible(f.first);
        await t.tap(f.first, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 500));
        await shot(name);
      } catch (_) {}
    }
    Future<void> tabs(String tag) async {
      for (final lab in ['مراجعة', 'تدريب', 'القاموس', 'IELTS', 'ملفي']) {
        await tryTap(lab, '${tag}_tab_$lab');
      }
      await tryTap('خطتي ومهاراتي', '${tag}_plan');
      await tryTap('الإعدادات', '${tag}_settings');
    }
    await t.runAsync(() => db.setKv('theme', 'dark'));
    await boot();
    await shot('home_dark');
    await tabs('dark');
    await t.runAsync(() => db.setKv('theme', 'light'));
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2.0;
    await boot();
    await shot('small_home');
    await tabs('small');
    t.view.physicalSize = const Size(1080, 2160);
    t.view.devicePixelRatio = 2.75;
    await boot();
    await tabs('light');
  });
}
