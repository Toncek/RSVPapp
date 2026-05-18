import 'package:flutter/material.dart';
import '../../library/data/rsvp_word.dart';
import 'package:google_fonts/google_fonts.dart';

class RedicleViewer extends StatelessWidget {
  final RsvpWord currentWord;
  final RsvpWord? previousWord;
  final RsvpWord? nextWord;

  const RedicleViewer({
    super.key,
    required this.currentWord,
    this.previousWord,
    this.nextWord,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Previous Context Word
            if (previousWord != null)
              Opacity(
                opacity: 0.3,
                child: Text(
                  previousWord!.rawWord,
                  style: GoogleFonts.robotoMono(fontSize: 20),
                ),
              )
            else
              const SizedBox(height: 24), // Placeholder for consistent height

            const SizedBox(height: 16),

            // Active Word Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                // Prefix (Right-aligned, expands to the left)
                Expanded(
                  child: Container(
                    alignment: Alignment.centerRight,
                    child: Text(
                      currentWord.prefix,
                      style: GoogleFonts.robotoMono(
                        fontSize: 40,
                        fontWeight: FontWeight.normal,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),

                // Pivot (Fixed, high contrast)
                Text(
                  currentWord.pivot,
                  style: GoogleFonts.robotoMono(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrangeAccent,
                  ),
                ),

                // Suffix (Left-aligned, expands to the right)
                Expanded(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      currentWord.suffix,
                      style: GoogleFonts.robotoMono(
                        fontSize: 40,
                        fontWeight: FontWeight.normal,
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Next Context Word
            if (nextWord != null)
              Opacity(
                opacity: 0.3,
                child: Text(
                  nextWord!.rawWord,
                  style: GoogleFonts.robotoMono(fontSize: 20),
                ),
              )
            else
              const SizedBox(height: 24), // Placeholder for consistent height
          ],
        ),
      ),
    );
  }
}
