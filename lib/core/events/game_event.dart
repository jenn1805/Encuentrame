typedef JsonMap = Map<String, Object?>;

class GameEvent {
  const GameEvent({
    required this.id,
    required this.type,
    required this.occurredAt,
    required this.payload,
  });

  final String id;
  final String type;
  final DateTime occurredAt;
  final JsonMap payload;

  JsonMap toJson() => {
        'id': id,
        'type': type,
        'occurredAt': occurredAt.toIso8601String(),
        'payload': payload,
      };

  factory GameEvent.fromJson(JsonMap json) {
    return GameEvent(
      id: json['id']! as String,
      type: json['type']! as String,
      occurredAt: DateTime.parse(json['occurredAt']! as String),
      payload: Map<String, Object?>.from(json['payload']! as Map),
    );
  }
}

abstract final class GameEventTypes {
  static const regionEntered = 'RegionEntered';
  static const npcConversationStarted = 'NpcConversationStarted';
  static const questAccepted = 'QuestAccepted';
  static const miniGameStarted = 'MiniGameStarted';
  static const miniGameCompleted = 'MiniGameCompleted';
  static const evidenceGenerated = 'EvidenceGenerated';
  static const patternUpdated = 'PatternUpdated';
  static const compassSignalChanged = 'CompassSignalChanged';
  static const routeIlluminated = 'RouteIlluminated';
  static const saveCompleted = 'SaveCompleted';
}
