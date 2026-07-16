import '../../core/events/game_event.dart';

class Evidence {
  const Evidence({
    required this.id,
    required this.sourceEventId,
    required this.signal,
    required this.context,
    required this.confidence,
    required this.occurredAt,
  });

  final String id;
  final String sourceEventId;
  final String signal;
  final String context;
  final double confidence;
  final DateTime occurredAt;

  JsonMap toJson() => {
        'id': id,
        'sourceEventId': sourceEventId,
        'signal': signal,
        'context': context,
        'confidence': confidence,
        'occurredAt': occurredAt.toIso8601String(),
      };

  factory Evidence.fromJson(JsonMap json) => Evidence(
        id: json['id']! as String,
        sourceEventId: json['sourceEventId']! as String,
        signal: json['signal']! as String,
        context: json['context']! as String,
        confidence: (json['confidence']! as num).toDouble(),
        occurredAt: DateTime.parse(json['occurredAt']! as String),
      );
}
