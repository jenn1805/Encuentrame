class CompassState {
  const CompassState({
    required this.message,
    required this.isAwake,
    required this.illuminatedRoutes,
  });

  factory CompassState.initial() => const CompassState(
        message: 'La Brújula duerme, esperando tus primeras señales.',
        isAwake: false,
        illuminatedRoutes: {},
      );

  final String message;
  final bool isAwake;
  final Set<String> illuminatedRoutes;

  CompassState copyWith({
    String? message,
    bool? isAwake,
    Set<String>? illuminatedRoutes,
  }) {
    return CompassState(
      message: message ?? this.message,
      isAwake: isAwake ?? this.isAwake,
      illuminatedRoutes: illuminatedRoutes ?? this.illuminatedRoutes,
    );
  }
}
