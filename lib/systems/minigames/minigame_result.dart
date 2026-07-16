class MinigameResult {
  const MinigameResult({
    required this.minigameId,
    required this.questId,
    required this.completed,
    required this.attempts,
    required this.moves,
    required this.usedHint,
    required this.optimized,
    required this.exploredMultiplePaths,
  });

  final String minigameId;
  final String questId;
  final bool completed;
  final int attempts;
  final int moves;
  final bool usedHint;
  final bool optimized;
  final bool exploredMultiplePaths;
}
