import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';

class QuestState {
  const QuestState({
    required this.accepted,
    required this.completed,
  });

  factory QuestState.initial() => const QuestState(accepted: {}, completed: {});

  final Set<String> accepted;
  final Set<String> completed;

  QuestState copyWith({Set<String>? accepted, Set<String>? completed}) {
    return QuestState(
      accepted: accepted ?? this.accepted,
      completed: completed ?? this.completed,
    );
  }
}

class QuestController extends Notifier<QuestState> {
  @override
  QuestState build() {
    final sub = ref.read(eventBusProvider).listen((event) {
      if (event.type == GameEventTypes.questAccepted) {
        state = state.copyWith(accepted: {...state.accepted, event.payload['questId']! as String});
      }
      if (event.type == GameEventTypes.miniGameCompleted && event.payload['completed'] == true) {
        final questId = event.payload['questId'] as String?;
        if (questId != null) {
          state = state.copyWith(completed: {...state.completed, questId});
        }
      }
    });
    ref.onDispose(sub.cancel);
    return QuestState.initial();
  }
}

final questControllerProvider = NotifierProvider<QuestController, QuestState>(QuestController.new);
