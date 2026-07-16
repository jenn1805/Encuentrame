import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/events/event_factory.dart';
import '../../core/events/event_bus.dart';
import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';
import 'minigame_result.dart';

class MinigameRunner {
  MinigameRunner(this._bus, this._factory);

  final EventBus _bus;
  final EventFactory _factory;

  void start(String minigameId) {
    _bus.dispatch(_factory.create(GameEventTypes.miniGameStarted, payload: {
      'minigameId': minigameId,
    }));
  }

  void complete(MinigameResult result) {
    _bus.dispatch(_factory.create(GameEventTypes.miniGameCompleted, payload: {
      'minigameId': result.minigameId,
      'questId': result.questId,
      'completed': result.completed,
      'attempts': result.attempts,
      'moves': result.moves,
      'usedHint': result.usedHint,
      'optimized': result.optimized,
      'exploredMultiplePaths': result.exploredMultiplePaths,
    }));

    for (final signal in _signalsFor(result)) {
      _bus.dispatch(_factory.create(GameEventTypes.evidenceGenerated, payload: {
        'id': const Uuid().v4(),
        'sourceEventId': result.minigameId,
        'signal': signal.$1,
        'context': 'code_city.disordered_core',
        'confidence': signal.$2,
        'occurredAt': DateTime.now().toUtc().toIso8601String(),
      }));
    }
  }

  List<(String, double)> _signalsFor(MinigameResult result) {
    final signals = <(String, double)>[];
    if (result.attempts > 1) signals.add(('persisted_after_failure', 0.62));
    if (result.exploredMultiplePaths) signals.add(('explored_multiple_paths', 0.58));
    if (result.optimized) signals.add(('optimized_solution', 0.7));
    if (result.usedHint) signals.add(('used_hint', 0.4));
    if (result.completed && result.attempts == 1) signals.add(('completed_without_retry', 0.52));
    return signals;
  }
}

final minigameRunnerProvider = Provider<MinigameRunner>((ref) {
  return MinigameRunner(ref.read(eventBusProvider), ref.read(eventFactoryProvider));
});
