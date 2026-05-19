import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/playback_notifier.dart';
import '../domain/virtual_timeline.dart';
import 'redicle_viewer.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  final VirtualTimeline timeline;

  const ReaderScreen({super.key, required this.timeline});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load initial timeline multipliers into the playback state
      final multipliers = widget.timeline.words.map((w) {
         double slowStartMult = 1.0;
         double highDensityMult = w.isHighDensity ? 1.8 : 1.0;
         return w.punctuationMultiplier * w.lengthMultiplier * highDensityMult; // We handle slow-start in loop
      }).toList();
      ref.read(rsvpPlaybackProvider.notifier).loadDocument(multipliers);
      ref.read(rsvpPlaybackProvider.notifier).setWpm(widget.timeline.baseWpm);
    });
  }

  @override
  void dispose() {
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
            if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
              ref.read(rsvpPlaybackProvider.notifier).togglePlayPause();
            }
          },
          child: Container(
            color: Colors.transparent, // Required to catch gestures over empty space
            child: Stack(
              children: [
                Center(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final currentIndex = ref.watch(rsvpPlaybackProvider.select((s) => s.currentIndex));
                      final currentWord = widget.timeline.words[currentIndex];
                      final previousWord = currentIndex > 0 ? widget.timeline.words[currentIndex - 1] : null;
                      final nextWord = currentIndex < widget.timeline.words.length - 1 ? widget.timeline.words[currentIndex + 1] : null;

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
                           final currentIndex = ref.watch(rsvpPlaybackProvider.select((s) => s.currentIndex));
                           final wpm = ref.watch(rsvpPlaybackProvider.select((s) => s.wpm));
                           return Text(
                            '${widget.timeline.getRemainingTimeSeconds(currentIndex, wpm).toStringAsFixed(1)}s left',
                            style: const TextStyle(color: Colors.white54),
                           );
                        }
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                          final wpm = ref.watch(rsvpPlaybackProvider.select((s) => s.wpm));
                          return Text(
                            '$wpm WPM',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        }
                      )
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
                          final currentIndex = ref.watch(rsvpPlaybackProvider.select((s) => s.currentIndex));
                          final wpm = ref.watch(rsvpPlaybackProvider.select((s) => s.wpm));
                          return IconButton(
                            icon: const Icon(Icons.replay_10, color: Colors.white),
                            onPressed: () {
                              final newIndex = widget.timeline.skipByTime(currentIndex, -10000, wpm);
                              ref.read(rsvpPlaybackProvider.notifier).seekTo(newIndex);
                            },
                          );
                        }
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                           final isPlaying = ref.watch(rsvpPlaybackProvider.select((s) => s.isPlaying));
                           return IconButton(
                            icon: Icon(
                              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                              color: Colors.white,
                              size: 64,
                            ),
                            onPressed: () {
                              ref.read(rsvpPlaybackProvider.notifier).togglePlayPause();
                            },
                          );
                        }
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                           final currentIndex = ref.watch(rsvpPlaybackProvider.select((s) => s.currentIndex));
                           final wpm = ref.watch(rsvpPlaybackProvider.select((s) => s.wpm));
                           return IconButton(
                            icon: const Icon(Icons.forward_10, color: Colors.white),
                            onPressed: () {
                              final newIndex = widget.timeline.skipByTime(currentIndex, 10000, wpm);
                              ref.read(rsvpPlaybackProvider.notifier).seekTo(newIndex);
                            },
                          );
                        }
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
