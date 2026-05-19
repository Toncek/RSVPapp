import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/playback_notifier.dart';
import '../domain/virtual_timeline.dart';
import '../../library/domain/history_service.dart';
import 'redicle_viewer.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  final VirtualTimeline timeline;
  final String? filePath;
  final int initialIndex;
  final int? initialWpm;

  const ReaderScreen({
    super.key,
    required this.timeline,
    this.filePath,
    this.initialIndex = 0,
    this.initialWpm,
  });

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late FocusNode _focusNode;
  final HistoryService _historyService = HistoryService();

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load initial timeline multipliers into the playback state
      final multipliers = widget.timeline.words.map((w) {
        double highDensityMult = w.isHighDensity ? 1.8 : 1.0;
        return w.punctuationMultiplier *
            w.lengthMultiplier *
            highDensityMult; // We handle slow-start in loop
      }).toList();
      ref
          .read(rsvpPlaybackProvider.notifier)
          .loadDocument(multipliers, initialIndex: widget.initialIndex);
      ref
          .read(rsvpPlaybackProvider.notifier)
          .setWpm(widget.initialWpm ?? widget.timeline.baseWpm);
    });

    // Listen to provider changes to update progress periodically
    _subscription = ref.listenManual(rsvpPlaybackProvider, (previous, next) {
      if (previous?.currentIndex != next.currentIndex &&
          next.currentIndex % 10 == 0) {
        // save every 10 words
        if (widget.filePath != null) {
          _historyService.updateProgress(
            widget.filePath!,
            next.currentIndex,
            next.wpm,
          );
        }
      }
    });
  }

  ProviderSubscription<RsvpState>? _subscription;

  @override
  void dispose() {
    _subscription?.close();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleWpmSwipe(DragEndDetails details) {
    final state = ref.read(rsvpPlaybackProvider);
    final notifier = ref.read(rsvpPlaybackProvider.notifier);

    // Swipe left (decrease speed), Swipe right (increase speed)
    if (details.primaryVelocity != null) {
      if (details.primaryVelocity! < -100) {
        notifier.setWpm((state.wpm - 50).clamp(100, 1200));
      } else if (details.primaryVelocity! > 100) {
        notifier.setWpm((state.wpm + 50).clamp(100, 1200));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Safety check
    if (widget.timeline.words.isEmpty) {
      return const Scaffold(body: Center(child: Text('Empty Document')));
    }

    return Scaffold(
      body: GestureDetector(
        onTap: () {
          ref.read(rsvpPlaybackProvider.notifier).togglePlayPause();
        },
        onHorizontalDragEnd: _handleWpmSwipe,
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: (KeyEvent event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.space) {
              ref.read(rsvpPlaybackProvider.notifier).togglePlayPause();
            }
          },
          child: Container(
            color: Colors
                .transparent, // Required to catch gestures over empty space
            child: Stack(
              children: [
                Center(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final currentIndex = ref.watch(
                        rsvpPlaybackProvider.select((s) => s.currentIndex),
                      );
                      final currentWord = widget.timeline.words[currentIndex];
                      final previousWord = currentIndex > 0
                          ? widget.timeline.words[currentIndex - 1]
                          : null;
                      final nextWord =
                          currentIndex < widget.timeline.words.length - 1
                          ? widget.timeline.words[currentIndex + 1]
                          : null;

                      return RedicleViewer(
                        currentWord: currentWord,
                        previousWord: previousWord,
                        nextWord: nextWord,
                      );
                    },
                  ),
                ),

                // Top HUD
                Positioned(
                  top: 50,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Consumer(
                        builder: (context, ref, child) {
                          final currentIndex = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.currentIndex),
                          );
                          final wpm = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.wpm),
                          );
                          return Text(
                            '${widget.timeline.getRemainingTimeSeconds(currentIndex, wpm).toStringAsFixed(1)}s left',
                            style: const TextStyle(color: Colors.white54),
                          );
                        },
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                          final wpm = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.wpm),
                          );
                          final notifier = ref.read(
                            rsvpPlaybackProvider.notifier,
                          );
                          return Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.remove,
                                  color: Colors.white,
                                ),
                                onPressed: () => notifier.setWpm(
                                  (wpm - 50).clamp(100, 1200),
                                ),
                              ),
                              Text(
                                '$wpm WPM',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                ),
                                onPressed: () => notifier.setWpm(
                                  (wpm + 50).clamp(100, 1200),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Bottom Controls
                Positioned(
                  bottom: 50,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Consumer(
                        builder: (context, ref, child) {
                          final currentIndex = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.currentIndex),
                          );
                          final wpm = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.wpm),
                          );
                          return IconButton(
                            icon: const Icon(
                              Icons.replay_10,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              final newIndex = widget.timeline.skipByTime(
                                currentIndex,
                                -10000,
                                wpm,
                              );
                              ref
                                  .read(rsvpPlaybackProvider.notifier)
                                  .seekTo(newIndex);
                            },
                          );
                        },
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                          final isPlaying = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.isPlaying),
                          );
                          return IconButton(
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_fill,
                              color: Colors.white,
                              size: 64,
                            ),
                            onPressed: () {
                              ref
                                  .read(rsvpPlaybackProvider.notifier)
                                  .togglePlayPause();
                            },
                          );
                        },
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                          final currentIndex = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.currentIndex),
                          );
                          final wpm = ref.watch(
                            rsvpPlaybackProvider.select((s) => s.wpm),
                          );
                          return IconButton(
                            icon: const Icon(
                              Icons.forward_10,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              final newIndex = widget.timeline.skipByTime(
                                currentIndex,
                                10000,
                                wpm,
                              );
                              ref
                                  .read(rsvpPlaybackProvider.notifier)
                                  .seekTo(newIndex);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
