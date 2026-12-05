import 'package:flutter_test/flutter_test.dart';
import 'package:english_zero/core/study_goal.dart';

void main() {
  test('effective minutes and intensive', () {
    expect(effectiveMinutes(20, false), 20);
    expect(effectiveMinutes(20, true), 30);
    expect(effectiveMinutes(15, true), 23);
  });
  test('remaining and progress', () {
    expect(remainingMinutes(20, 0), 20);
    expect(remainingMinutes(20, 61), 19);
    expect(remainingMinutes(20, 1200), 0);
    expect(remainingMinutes(20, 5000), 0);
    expect(goalProgress(10, 300), 0.5);
    expect(goalProgress(10, 9999), 1);
  });
  test('blocks', () {
    expect(blocksFor(0), 0);
    expect(blocksFor(1), 1);
    expect(blocksFor(10), 2);
    expect(blocksFor(60), 10);
    expect(blocksFor(500), 12);
  });
  test('nudge time', () {
    expect(nudgeMinuteOfDay(20, 0), 22 * 60);
    expect(nudgeMinuteOfDay(22, 30), 23 * 60 + 30);
    expect(nudgeMinuteOfDay(23, 45), null);
  });
}
