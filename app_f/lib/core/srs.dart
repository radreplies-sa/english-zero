/// SM-2 spaced repetition (quality 0..5).
class SrsState {
  final double ease;
  final int interval; // days
  final int reps;
  final int lapses;
  const SrsState({this.ease = 2.5, this.interval = 0, this.reps = 0, this.lapses = 0});
}

SrsState sm2(SrsState s, int quality) {
  assert(quality >= 0 && quality <= 5);
  if (quality < 3) {
    return SrsState(
        ease: (s.ease - 0.2).clamp(1.3, 3.0),
        interval: 1,
        reps: 0,
        lapses: s.lapses + 1);
  }
  final int interval;
  if (s.reps == 0) {
    interval = 1;
  } else if (s.reps == 1) {
    interval = 6;
  } else {
    interval = (s.interval * s.ease).round().clamp(1, 3650);
  }
  final d = 5 - quality;
  final ease = (s.ease + 0.1 - d * (0.08 + d * 0.02)).clamp(1.3, 3.0);
  return SrsState(ease: ease, interval: interval, reps: s.reps + 1, lapses: s.lapses);
}

/// Weakness of a topic: share of wrong answers, smoothed.
double weakness(int correct, int wrong) => (wrong + 1) / (correct + wrong + 2);

/// XP needed to reach level n (n>=1): grows slowly.
int xpForLevel(int n) => 100 * n * (n + 1) ~/ 2;

int levelFromXp(int xp) {
  var n = 0;
  while (xpForLevel(n + 1) <= xp) {
    n++;
  }
  return n + 1;
}

/// Streak length ending today (or yesterday) from sorted-unique day numbers.
int streakFromDays(Set<int> days, int today) {
  var d = days.contains(today) ? today : today - 1;
  var n = 0;
  var freezeUsed = false; // one free missed day keeps the streak alive
  while (true) {
    if (days.contains(d)) {
      n++;
      d--;
    } else if (!freezeUsed && n > 0 && days.contains(d - 1)) {
      freezeUsed = true;
      d--;
    } else {
      break;
    }
  }
  return n;
}
