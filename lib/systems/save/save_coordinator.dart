import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';
import '../../core/save/save_repository.dart';
import '../compass/compass_controller.dart';
import '../quests/quest_state.dart';
import '../world/world_state.dart';

class SaveCoordinator {
  SaveCoordinator(this.ref);

  final Ref ref;

  Future<void> persist() async {
    final world = ref.read(worldControllerProvider);
    final quests = ref.read(questControllerProvider);
    final compass = ref.read(compassControllerProvider);
    final bus = ref.read(eventBusProvider);
    final repository = ref.read(saveRepositoryProvider);
    final factory = ref.read(eventFactoryProvider);

    await repository.save(
      GameSave.empty().copyWith(
        visitedRegions: world.visitedRegions,
        acceptedQuests: quests.accepted,
        completedQuests: quests.completed,
        completedMinigames: quests.completed.isEmpty ? {} : {'disordered_core'},
        illuminatedRoutes: world.illuminatedRoutes,
        compassMessage: compass.message,
        eventLog: bus.eventLog,
      ),
    );

    bus.dispatch(factory.create(GameEventTypes.saveCompleted, payload: {
      'schemaVersion': 1,
    }));
  }
}

final saveCoordinatorProvider = Provider<SaveCoordinator>((ref) => SaveCoordinator(ref));
