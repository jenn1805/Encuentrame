import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../events/game_event.dart';

class GameSave {
  const GameSave({
    required this.schemaVersion,
    required this.visitedRegions,
    required this.acceptedQuests,
    required this.completedQuests,
    required this.completedMinigames,
    required this.illuminatedRoutes,
    required this.compassMessage,
    required this.eventLog,
  });

  factory GameSave.empty() => const GameSave(
        schemaVersion: 1,
        visitedRegions: {},
        acceptedQuests: {},
        completedQuests: {},
        completedMinigames: {},
        illuminatedRoutes: {},
        compassMessage: 'La Brújula duerme, esperando tus primeras señales.',
        eventLog: [],
      );

  final int schemaVersion;
  final Set<String> visitedRegions;
  final Set<String> acceptedQuests;
  final Set<String> completedQuests;
  final Set<String> completedMinigames;
  final Set<String> illuminatedRoutes;
  final String compassMessage;
  final List<GameEvent> eventLog;

  GameSave copyWith({
    Set<String>? visitedRegions,
    Set<String>? acceptedQuests,
    Set<String>? completedQuests,
    Set<String>? completedMinigames,
    Set<String>? illuminatedRoutes,
    String? compassMessage,
    List<GameEvent>? eventLog,
  }) {
    return GameSave(
      schemaVersion: schemaVersion,
      visitedRegions: visitedRegions ?? this.visitedRegions,
      acceptedQuests: acceptedQuests ?? this.acceptedQuests,
      completedQuests: completedQuests ?? this.completedQuests,
      completedMinigames: completedMinigames ?? this.completedMinigames,
      illuminatedRoutes: illuminatedRoutes ?? this.illuminatedRoutes,
      compassMessage: compassMessage ?? this.compassMessage,
      eventLog: eventLog ?? this.eventLog,
    );
  }

  Map<String, Object?> toJson() => {
        'schemaVersion': schemaVersion,
        'visitedRegions': visitedRegions.toList(),
        'acceptedQuests': acceptedQuests.toList(),
        'completedQuests': completedQuests.toList(),
        'completedMinigames': completedMinigames.toList(),
        'illuminatedRoutes': illuminatedRoutes.toList(),
        'compassMessage': compassMessage,
        'eventLog': eventLog.map((event) => event.toJson()).toList(),
      };

  factory GameSave.fromJson(Map<String, Object?> json) => GameSave(
        schemaVersion: json['schemaVersion']! as int,
        visitedRegions: Set<String>.from(json['visitedRegions']! as List),
        acceptedQuests: Set<String>.from(json['acceptedQuests']! as List),
        completedQuests: Set<String>.from(json['completedQuests']! as List),
        completedMinigames: Set<String>.from(json['completedMinigames']! as List),
        illuminatedRoutes: Set<String>.from(json['illuminatedRoutes']! as List),
        compassMessage: json['compassMessage']! as String,
        eventLog: (json['eventLog']! as List)
            .map((item) => GameEvent.fromJson(Map<String, Object?>.from(item as Map)))
            .toList(),
      );
}

abstract interface class SaveRepository {
  Future<GameSave> load();
  Future<void> save(GameSave save);
}

final saveRepositoryProvider = Provider<SaveRepository>((ref) {
  throw UnimplementedError('A SaveRepository must be provided by infrastructure.');
});
