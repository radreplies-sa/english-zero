import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/content_repo.dart';
import 'core/models.dart';
import 'core/srs.dart';
import 'core/study_goal.dart';
import 'data/db.dart';
import 'services/reminders.dart';
import 'services/speech.dart';

final dbProvider = Provider<AppDb>((ref) => throw UnimplementedError());
final contentProvider = Provider<ContentRepo>((ref) => throw UnimplementedError());
final speechProvider = Provider<SpeechService>((ref) => SpeechService());
final reminderProvider = Provider<ReminderService>((ref) => ReminderService());
final dictProvider = FutureProvider<List<DictEntry>>((ref) => ContentRepo.loadDict());

class AppData {
  final Map<String, String> kv;
  final Map<String, int> stars;
  final Map<int, int> xpDay;
  final Set<String> badges;
  final int due;
  const AppData(this.kv, this.stars, this.xpDay, this.badges, this.due);

  bool get onboarded => kv['onboarded'] == '1';
  /// Daily XP target, always derived from the study-time goal (3 XP per minute).
  int get goal => goalMinutes * 3;
  int get startIndex => int.tryParse(kv['start'] ?? '') ?? 0;
  String get theme => kv['theme'] ?? 'system';
  double get ttsRate => double.tryParse(kv['tts'] ?? '') ?? 0.34;
  bool get remind => kv['remind'] == '1';
  int get remindHour => int.tryParse(kv['rh'] ?? '') ?? 20;
  int get remindMin => int.tryParse(kv['rm'] ?? '') ?? 0;
  int get minutesGoal => int.tryParse(kv['mg'] ?? '') ?? 20;
  bool get intensive => kv['intensive'] == '1';
  int get goalMinutes => effectiveMinutes(minutesGoal, intensive);
  int get secondsToday => int.tryParse(kv['sec${todayNum()}'] ?? '') ?? 0;
  bool get goalDone => remainingMinutes(goalMinutes, secondsToday) == 0;
  int get totalXp => xpDay.values.fold(0, (a, b) => a + b);
  int get todayXp => xpDay[todayNum()] ?? 0;
  int get level => levelFromXp(totalXp);
  int get streak => streakFromDays({
        for (final e in xpDay.entries)
          if (e.value > 0) e.key
      }, todayNum());
}

class AppNotifier extends Notifier<AppData> {
  @override
  AppData build() => const AppData({}, {}, {}, {}, 0);

  AppDb get _db => ref.read(dbProvider);

  Future<void> refresh() async {
    final kv = await _db.allKv();
    final st = await _db.progressStars();
    final xp = await _db.xpByDay();
    final b = await _db.badgeIds();
    final due = await _db.dueCount();
    state = AppData(kv, st, xp, b, due);
  }

  Future<void> setKv(String k, String v) async {
    await _db.setKv(k, v);
    await refresh();
  }

  /// Active study time (screen touched in the last minute, app open). Stored on the device only.
  Future<void> addStudySeconds(int sec) async {
    final k = 'sec${todayNum()}';
    final v = '${(int.tryParse(state.kv[k] ?? '') ?? 0) + sec}';
    await _db.setKv(k, v);
    final wasDone = state.goalDone;
    state = AppData({...state.kv, k: v}, state.stars, state.xpDay, state.badges, state.due);
    if (!wasDone && state.goalDone) await rearmReminders();
  }

  /// Daily reminder plus the one-time evening nudge. Safe to call often.
  Future<void> rearmReminders() async {
    final r = ref.read(reminderProvider);
    if (!state.remind) {
      await r.cancel();
      return;
    }
    await r.schedule(state.remindHour, state.remindMin, goalMinutes: state.goalMinutes);
    final nm = nudgeMinuteOfDay(state.remindHour, state.remindMin);
    if (nm != null) {
      await r.scheduleNudge(nm, skipToday: state.goalDone, goalMinutes: state.goalMinutes);
    }
  }

  /// All units in learning order.
  List<Unit> get orderedUnits =>
      [for (final l in ref.read(contentProvider).all) ...l.units];

  bool unitUnlocked(int idx) {
    if (idx == 0 || idx <= state.startIndex) return true;
    final all = orderedUnits;
    if (idx < 0 || idx >= all.length) return false;
    final prev = all[idx - 1];
    return (state.stars[prev.testId] ?? 0) > 0;
  }

  bool lessonDone(Lesson l) => (state.stars[l.id] ?? 0) > 0;
  bool unitLessonsDone(Unit u) => u.lessons.every(lessonDone);
  bool unitPassed(Unit u) => (state.stars[u.testId] ?? 0) > 0;
  bool levelUnitsPassed(Level l) => l.units.every(unitPassed);

  Future<List<String>> finish(String id, int correct, int total,
      {int passPct = 0, int xp = 0}) async {
    final pct = total == 0 ? 0 : correct * 100 ~/ total;
    final stars = pct >= 90 ? 3 : (pct >= 75 ? 2 : 1);
    final passed = pct >= passPct;
    if (passed) await _db.saveProgress(id, stars, pct);
    if (xp > 0) await _db.addXp(xp);
    await refresh();
    return await _awardBadges();
  }

  Future<List<String>> _awardBadges() async {
    final have = state.badges;
    final newB = <String>[];
    Future<void> give(String id, bool cond) async {
      if (cond && !have.contains(id)) {
        await _db.addBadge(id);
        newB.add(id);
      }
    }

    await give('first', state.stars.keys.any((k) => !k.contains(':test') && !k.contains(':exam')));
    await give('streak3', state.streak >= 3);
    await give('streak7', state.streak >= 7);
    await give('streak30', state.streak >= 30);
    await give('xp500', state.totalXp >= 500);
    await give('xp2000', state.totalXp >= 2000);
    await give('xp10000', state.totalXp >= 10000);
    await give('cards100', await _db.cardCount() >= 100);
    for (final c in levelCodes) {
      await give('exam$c', (state.stars['$c:exam'] ?? 0) > 0);
    }
    if (newB.isNotEmpty) await refresh();
    return newB;
  }
}

final appProvider = NotifierProvider<AppNotifier, AppData>(AppNotifier.new);

const badgeInfo = {
  'first': ['🌱', 'أول درس'],
  'streak3': ['🔥', '3 أيام متتالية'],
  'streak7': ['🔥', 'أسبوع كامل'],
  'streak30': ['🏆', '30 يوماً متتالياً'],
  'xp500': ['⭐', '500 نقطة'],
  'xp2000': ['🌟', '2000 نقطة'],
  'xp10000': ['💎', '10000 نقطة'],
  'cards100': ['🧠', '100 كلمة في المراجعة'],
  'examA1': ['🥉', 'اجتزت امتحان A1'],
  'examA2': ['🥉', 'اجتزت امتحان A2'],
  'examB1': ['🥈', 'اجتزت امتحان B1'],
  'examB2': ['🥈', 'اجتزت امتحان B2'],
  'examC1': ['🥇', 'اجتزت امتحان C1'],
  'examC2': ['👑', 'اجتزت امتحان C2'],
};
