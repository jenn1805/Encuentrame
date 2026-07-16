class InterpretationPattern {
  const InterpretationPattern({
    required this.id,
    required this.message,
    required this.confidence,
    required this.evidenceIds,
  });

  final String id;
  final String message;
  final double confidence;
  final List<String> evidenceIds;
}
