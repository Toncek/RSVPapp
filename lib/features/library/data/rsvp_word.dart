class RsvpWord {
  final String rawWord;
  final String prefix;
  final String pivot;
  final String suffix;
  final double punctuationMultiplier;
  final double lengthMultiplier;
  final bool isHighDensity;

  const RsvpWord({
    required this.rawWord,
    required this.prefix,
    required this.pivot,
    required this.suffix,
    required this.punctuationMultiplier,
    required this.lengthMultiplier,
    required this.isHighDensity,
  });
}
