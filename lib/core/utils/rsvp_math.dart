import '../../features/library/data/rsvp_word.dart';

class RsvpMath {
  /// Calculate the ORP index (1-based) based on the string length L
  static int calculateOrpIndex(int length) {
    if (length == 1) return 1;
    if (length >= 2 && length <= 5) return 2;
    if (length >= 6 && length <= 9) return 3;
    if (length >= 10 && length <= 13) return 4;
    return 5; // length >= 14
  }

  static RsvpWord processWordToken(String word) {
    // Determine punctuation and length multipliers
    double punctMult = 1.0;

    // Check for trailing punctuation
    if (word.endsWith('.') ||
        word.endsWith('!') ||
        word.endsWith('?') ||
        word.endsWith('…')) {
      punctMult = 2.2;
    } else if (word.endsWith(',') ||
        word.endsWith(';') ||
        word.endsWith(':') ||
        word.endsWith('—')) {
      punctMult = 1.5;
    }

    // Determine length multiplier
    // First, strip punctuation to get the true word length
    final strippedWord = word.replaceAll(RegExp(r'[^\w\s]+$'), '');
    final length = strippedWord.isEmpty ? word.length : strippedWord.length;

    double lenMult = 1.0;
    if (length >= 12) {
      lenMult = 1.5;
    } else if (length >= 8) {
      lenMult = 1.2;
    }

    // Check for high density (numbers or acronyms)
    bool isHighDensity = false;
    if (RegExp(r'\d').hasMatch(strippedWord) ||
        RegExp(r'^[A-Z]{2,}$').hasMatch(strippedWord)) {
      isHighDensity = true;
    }

    // Calculate ORP index (1-based, need to convert to 0-based for slicing)
    // We use the length of the string WITH punctuation attached to find the ORP center relative to the full token
    final orpIndex1Based = calculateOrpIndex(length);
    final orpIndex0Based = (orpIndex1Based - 1).clamp(0, word.length - 1);

    String prefix = '';
    String pivot = '';
    String suffix = '';

    if (word.isNotEmpty) {
      prefix = word.substring(0, orpIndex0Based);
      pivot = word.substring(orpIndex0Based, orpIndex0Based + 1);
      if (orpIndex0Based + 1 < word.length) {
        suffix = word.substring(orpIndex0Based + 1);
      }
    }

    return RsvpWord(
      rawWord: word,
      prefix: prefix,
      pivot: pivot,
      suffix: suffix,
      punctuationMultiplier: punctMult,
      lengthMultiplier: lenMult,
      isHighDensity: isHighDensity,
    );
  }
}
