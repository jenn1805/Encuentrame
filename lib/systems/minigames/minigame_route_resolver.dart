class MinigameRouteResolver {
  const MinigameRouteResolver();

  String routeFor(String minigameId) {
    return switch (minigameId) {
      'disordered_core' => '/minigames/disordered-core',
      _ => throw UnsupportedError('No route registered for minigame: $minigameId'),
    };
  }
}
