import '../../library/data/rsvp_word.dart';
import '../../../core/utils/rsvp_math.dart';

class VirtualTimeline {
  final List<RsvpWord> words;
  final int baseWpm;

  /// Array of absolute start times in milliseconds for each word index.
  /// Compiled using the baseWpm.
  final List<int> _timelineMs;

  VirtualTimeline._(this.words, this.baseWpm, this._timelineMs);

  factory VirtualTimeline.compile(List<String> rawTokens, int wpm) {
    List<RsvpWord> words = [];
    List<int> timeline = [0]; // Index 0 starts at 0ms
    int currentMs = 0;

    for (int i = 0; i < rawTokens.length; i++) {
      final word = RsvpMath.processWordToken(rawTokens[i]);
      words.add(word);

      double slowStartMult = 1.0;
      if (i < 5) {
        slowStartMult = 1.5 - (0.1 * i);
      }

      double highDensityMult = word.isHighDensity ? 1.8 : 1.0;

      double frameDelayMs =
          (60000 / wpm) *
          word.punctuationMultiplier *
          word.lengthMultiplier *
          highDensityMult *
          slowStartMult;

      currentMs += frameDelayMs.round();
      timeline.add(currentMs);
    }

    return VirtualTimeline._(words, wpm, timeline);
  }

  int get totalDurationMs => _timelineMs.isNotEmpty ? _timelineMs.last : 0;

  double getRemainingTimeSeconds(int currentIndex, int currentWpm) {
    if (currentIndex < 0 || currentIndex >= _timelineMs.length - 1) return 0.0;
    int remainingMs = totalDurationMs - _timelineMs[currentIndex];

    // Scale the remaining time if WPM has changed
    double ratio = baseWpm / currentWpm;
    return (remainingMs * ratio) / 1000.0;
  }

  int getIndexForTime(int targetMs, int currentWpm) {
    // Scale targetMs back to the base timeline domain
    double ratio = currentWpm / baseWpm;
    int scaledTargetMs = (targetMs * ratio).round();

    if (scaledTargetMs <= 0) return 0;
    if (scaledTargetMs >= totalDurationMs) return words.length - 1;

    int low = 0;
    int high = _timelineMs.length - 1;

    while (low <= high) {
      int mid = low + (high - low) ~/ 2;
      if (_timelineMs[mid] == scaledTargetMs) {
        return mid;
      } else if (_timelineMs[mid] < scaledTargetMs) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    if (high < 0) return 0;
    if (low >= _timelineMs.length - 1) return _timelineMs.length - 2;

    int diffHigh = scaledTargetMs - _timelineMs[high];
    int diffLow = _timelineMs[low] - scaledTargetMs;

    int closestIndex = diffHigh <= diffLow ? high : low;
    return closestIndex >= words.length ? words.length - 1 : closestIndex;
  }

  int skipByTime(int currentIndex, int offsetMs, int currentWpm) {
    if (currentIndex < 0 || currentIndex >= words.length) return currentIndex;

    // Convert current index start time into the current WPM domain
    double ratioToCurrent = baseWpm / currentWpm;
    int currentScaledMs = (_timelineMs[currentIndex] * ratioToCurrent).round();

    int targetMs = currentScaledMs + offsetMs;
    return getIndexForTime(targetMs, currentWpm);
  }
}
