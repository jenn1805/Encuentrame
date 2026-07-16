import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';

class NpcMemory {
  const NpcMemory({required this.flags});

  factory NpcMemory.initial() => const NpcMemory(flags: {});

  final Set<String> flags;

  NpcMemory add(String flag) => NpcMemory(flags: {...flags, flag});
}

class NpcMemoryController extends Notifier<NpcMemory> {
  @override
  NpcMemory build() {
    final sub = ref.read(eventBusProvider).listen((event) {
      if (event.type == GameEventTypes.miniGameCompleted && event.payload['minigameId'] == 'disordered_core') {
        state = state.add('nara_saw_core_attempt');
      }
      if (event.type == GameEventTypes.routeIlluminated) {
        state = state.add('nara_noticed_compass_route');
      }
    });
    ref.onDispose(sub.cancel);
    return NpcMemory.initial();
  }
}

final npcMemoryControllerProvider = NotifierProvider<NpcMemoryController, NpcMemory>(
  NpcMemoryController.new,
);
