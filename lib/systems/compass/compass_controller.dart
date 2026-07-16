import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/events/event_factory.dart';
import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';
import '../evidence/evidence_providers.dart';
import '../interpretation/interpretation_providers.dart';
import 'compass_state.dart';

class CompassController extends Notifier<CompassState> {
  @override
  CompassState build() => CompassState.initial();

  void refreshFromInterpretation() {
    final ledger = ref.read(evidenceLedgerProvider);
    final engine = ref.read(interpretationEngineProvider);
    final patterns = engine.interpret(ledger.items);
    if (patterns.isEmpty) return;

    final pattern = patterns.first;
    final routes = {...state.illuminatedRoutes, 'tower_algorithm'};
    state = state.copyWith(
      isAwake: true,
      illuminatedRoutes: routes,
      message: '${pattern.message} Una ruta tenue se ilumina hacia la Torre Algoritmo.',
    );

    final factory = ref.read(eventFactoryProvider);
    final bus = ref.read(eventBusProvider);
    bus.dispatch(factory.create(GameEventTypes.patternUpdated, payload: {
      'patternId': pattern.id,
      'confidence': pattern.confidence,
      'evidenceIds': pattern.evidenceIds,
    }));
    bus.dispatch(factory.create(GameEventTypes.compassSignalChanged, payload: {
      'message': state.message,
      'isAwake': state.isAwake,
    }));
    bus.dispatch(factory.create(GameEventTypes.routeIlluminated, payload: {
      'routeId': 'tower_algorithm',
      'reason': pattern.message,
    }));
  }
}

final compassControllerProvider = NotifierProvider<CompassController, CompassState>(
  CompassController.new,
);
