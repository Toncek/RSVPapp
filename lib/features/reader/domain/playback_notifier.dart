import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RsvpState {
  final int currentIndex;
  final bool isPlaying;
  final int wpm;

  const RsvpState({
    required this.currentIndex,
    required this.isPlaying,
    required this.wpm,
  });

  RsvpState copyWith({int? currentIndex, bool? isPlaying, int? wpm}) {
    return RsvpState(
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      wpm: wpm ?? this.wpm,
    );
  }
}

class RsvpPlaybackNotifier extends StateNotifier<RsvpState> {
  RsvpPlaybackNotifier()
    : super(const RsvpState(currentIndex: 0, isPlaying: false, wpm: 300));

  Timer? _timer;
  List<double> _multipliers = [];
  int _totalWords = 0;

  // Ideally, timeline and multipliers come from the VirtualTimeline logic
  void loadDocument(List<double> wordMultipliers, {int initialIndex = 0}) {
    _multipliers = wordMultipliers;
    _totalWords = wordMultipliers.length;
    state = state.copyWith(currentIndex: initialIndex, isPlaying: false);
    _stopLoop();
  }

  void play() {
    if (state.isPlaying ||
        _totalWords == 0 ||
        state.currentIndex >= _totalWords) {
      return;
    }
    state = state.copyWith(isPlaying: true);
    _loop();
  }

  void pause() {
    if (!state.isPlaying) return;
    _stopLoop();
    state = state.copyWith(isPlaying: false);
  }

  void togglePlayPause() {
    if (state.isPlaying) {
      pause();
    } else {
      play();
    }
  }

  void setWpm(int newWpm) {
    state = state.copyWith(wpm: newWpm);
  }

  void seekTo(int index) {
    int safeIndex = index.clamp(0, _totalWords - 1);
    state = state.copyWith(currentIndex: safeIndex);
  }

  void _loop() {
    if (!state.isPlaying || state.currentIndex >= _totalWords) {
      _stopLoop();
      state = state.copyWith(isPlaying: false);
      return;
    }

    double currentMultiplier = _multipliers[state.currentIndex];

    // Calculate Slow-Start Mode multiplier
    // Starts at 1.5x and scales down linearly to 1.0x over the first 5 words
    double slowStartMult = 1.0;
    if (state.currentIndex < 5) {
      slowStartMult = 1.5 - (0.1 * state.currentIndex);
    }

    final frameDelayMs =
        ((60000 / state.wpm) * currentMultiplier * slowStartMult).round();

    _timer = Timer(Duration(milliseconds: frameDelayMs), () {
      if (!mounted) return;
      if (state.currentIndex + 1 < _totalWords) {
        state = state.copyWith(currentIndex: state.currentIndex + 1);
        _loop(); // Recursive loop
      } else {
        _stopLoop();
        state = state.copyWith(isPlaying: false);
      }
    });
  }

  void _stopLoop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopLoop();
    super.dispose();
  }
}

final rsvpPlaybackProvider =
    StateNotifierProvider<RsvpPlaybackNotifier, RsvpState>((ref) {
      return RsvpPlaybackNotifier();
    });
