/// Pure helpers for the daily study-time goal. No Flutter, no storage, so they are unit tested.
const minuteGoals = [10, 15, 20, 30, 50, 60];

/// Intensive mode raises the goal by half (20 -> 30, 60 -> 90), rounded to a multiple of 5.
int effectiveMinutes(int minutes, bool intensive) =>
    intensive ? ((minutes * 3 / 2) / 5).round() * 5 : minutes;

/// Whole minutes still to study today (never negative).
int remainingMinutes(int goalMinutes, int secondsToday) {
  final left = goalMinutes * 60 - secondsToday;
  return left <= 0 ? 0 : (left + 59) ~/ 60;
}

/// How many lesson blocks fill the remaining time (about 6 minutes each, at most 12).
int blocksFor(int remainingMin) {
  if (remainingMin <= 0) return 0;
  final n = (remainingMin + 3) ~/ 6;
  return n < 1 ? 1 : (n > 12 ? 12 : n);
}

/// Progress 0..1 toward the goal.
double goalProgress(int goalMinutes, int secondsToday) {
  if (goalMinutes <= 0) return 0;
  final p = secondsToday / (goalMinutes * 60);
  return p < 0 ? 0 : (p > 1 ? 1 : p);
}

/// Minute of day for the evening nudge: two hours after the daily reminder, never later
/// than 23:30. Returns null when that would not be after the reminder itself.
int? nudgeMinuteOfDay(int hour, int minute) {
  final rem = hour * 60 + minute;
  var n = rem + 120;
  if (n > 23 * 60 + 30) n = 23 * 60 + 30;
  return n > rem ? n : null;
}
