import 'package:uuid/uuid.dart';

import 'game_event.dart';

class EventFactory {
  EventFactory({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  GameEvent create(String type, {JsonMap payload = const {}}) {
    return GameEvent(
      id: _uuid.v4(),
      type: type,
      occurredAt: DateTime.now().toUtc(),
      payload: payload,
    );
  }
}
