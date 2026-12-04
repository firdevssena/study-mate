import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/world/domain/motion.dart';

void main() {
  final times = [for (var i = 0; i < 400; i++) i * 0.73];

  test('orbit keeps its ellipse and loops every period', () {
    for (final t in times) {
      final (x, y) = Motion.orbit(cx: 0.5, cy: 0.5, rx: 0.3, ry: 0.1, period: 60, phase: 0.2, t: t);
      final e = math.pow((x - 0.5) / 0.3, 2) + math.pow((y - 0.5) / 0.1, 2);
      expect(e, closeTo(1, 1e-9));
    }
    final a = Motion.orbit(cx: 0, cy: 0, rx: 1, ry: 1, period: 60, phase: 0, t: 7);
    final b = Motion.orbit(cx: 0, cy: 0, rx: 1, ry: 1, period: 60, phase: 0, t: 67);
    expect(a.$1, closeTo(b.$1, 1e-9));
    expect(a.$2, closeTo(b.$2, 1e-9));
  });

  test('swimming is seeded and never leaves its box', () {
    for (final t in times) {
      final p = Motion.swim(t: t, seed: 11, xMin: 0.1, xMax: 0.9, yMin: 0.3, yMax: 0.5);
      expect(p.x, inInclusiveRange(0.1, 0.9));
      expect(p.y, inInclusiveRange(0.3, 0.5));
      expect(p.facing.abs(), 1);
      final again = Motion.swim(t: t, seed: 11, xMin: 0.1, xMax: 0.9, yMin: 0.3, yMax: 0.5);
      expect(again, p, reason: 'same seed, same time → same pose');
    }
    final other = Motion.swim(t: 5, seed: 12, xMin: 0.1, xMax: 0.9, yMin: 0.3, yMax: 0.5);
    expect(other, isNot(Motion.swim(t: 5, seed: 11, xMin: 0.1, xMax: 0.9, yMin: 0.3, yMax: 0.5)));
  });

  test('facing follows the direction of travel', () {
    for (final t in times) {
      final now = Motion.swim(t: t, seed: 3, xMin: 0, xMax: 1, yMin: 0, yMax: 1);
      final later = Motion.swim(t: t + 0.05, seed: 3, xMin: 0, xMax: 1, yMin: 0, yMax: 1);
      if ((later.x - now.x).abs() > 1e-4) {
        expect(now.facing, (later.x - now.x).sign);
      }
    }
  });

  test('school members stay close to the leader and share its heading', () {
    final lead = Motion.swim(t: 9, seed: 11, xMin: 0.1, xMax: 0.9, yMin: 0.3, yMax: 0.5);
    for (var i = 0; i < 4; i++) {
      final m = Motion.schoolMember(lead, i, 9, 11);
      expect((m.x - lead.x).abs(), lessThan(0.2));
      expect((m.y - lead.y).abs(), lessThan(0.06));
      expect(m.facing, lead.facing);
    }
    expect(Motion.schoolMember(lead, 0, 9, 11), lead);
  });

  test('walkers go back and forth on their line', () {
    var turns = 0;
    double? last;
    for (final t in times) {
      final p = Motion.walk(t: t, xMin: 0.2, xMax: 0.5, y: 0.9, speed: 0.03, seed: 4);
      expect(p.x, inInclusiveRange(0.2, 0.5));
      expect(p.y, 0.9);
      if (last != null && last != p.facing) turns++;
      last = p.facing;
    }
    expect(turns, greaterThan(2));
  });

  test('passes cross now and then, alternating direction', () {
    var visible = 0;
    for (final t in times) {
      final p = Motion.pass(t: t, interval: 20, duration: 5, yMin: 0.3, yMax: 0.4, seed: 8);
      if (p.visible) {
        visible++;
        expect(p.x, inInclusiveRange(-0.2, 1.2));
        expect(p.y, inInclusiveRange(0.29, 0.41));
      }
    }
    expect(visible / times.length, closeTo(5 / 20, 0.08));
    final first = Motion.pass(t: 2, interval: 20, duration: 5, yMin: 0, yMax: 1, seed: 8);
    final second = Motion.pass(t: 22, interval: 20, duration: 5, yMin: 0, yMax: 1, seed: 8);
    expect(first.facing, -second.facing);
  });

  test('bubbles rise and loop; scatter is seeded', () {
    for (final t in times) {
      final (x, y) = Motion.bubble(3, t, 11);
      expect(x, inInclusiveRange(0, 1));
      expect(y, inInclusiveRange(-0.1, 1.05));
    }
    expect(Motion.scatter(7, 20), Motion.scatter(7, 20));
    expect(Motion.scatter(7, 20), isNot(Motion.scatter(8, 20)));
  });
}
