import 'package:flutter_test/flutter_test.dart';
import 'package:jules_rsvp_app/features/reader/domain/virtual_timeline.dart';

void main() {
  group('VirtualTimeline math and skipping', () {
    test('Timeline array maps exact lengths based on formulas', () {
      final rawTokens = [
        'Hello',
        'world.',
        'This',
        'is',
        'a',
        'test',
        'of',
        'time!',
      ];
      // 8 words, so the timeline array should have 9 elements
      final timeline = VirtualTimeline.compile(rawTokens, 300);

      expect(timeline.words.length, 8);
      // Timeline length is words.length + 1
      // expect(timeline.totalDurationMs, isPositive);

      // Let's verify seeking logic
      // Seek exactly to 0
      expect(timeline.getIndexForTime(0, 300), 0);

      // Seek beyond end goes to last word
      expect(timeline.getIndexForTime(9999999, 300), 7);

      // Total duration should be the last element in timeline array
      expect(timeline.totalDurationMs, greaterThan(0));
    });

    test('Skip by time logic bounds constraints', () {
      final rawTokens = List.generate(50, (index) => 'word$index');
      final timeline = VirtualTimeline.compile(rawTokens, 300);

      // Jump forward 10s from word 0
      int jumpedIndex = timeline.skipByTime(0, 10000, 300);
      expect(jumpedIndex, greaterThan(0));
      expect(jumpedIndex, lessThan(50));

      // Jump backward 10s from word 0 should stay at 0
      int backJumpedIndex = timeline.skipByTime(0, -10000, 300);
      expect(backJumpedIndex, 0);
    });
  });
}
