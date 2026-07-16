import 'package:flutter_test/flutter_test.dart';
import 'package:origen/core/events/event_bus.dart';
import 'package:origen/core/events/game_event.dart';

void main() {
  test('EventBus dispatches and records events', () async {
    final bus = EventBus();
    final event = GameEvent(
      id: 'event-1',
      type: GameEventTypes.regionEntered,
      occurredAt: DateTime.utc(2026),
      payload: {'regionId': 'code_city'},
    );

    final received = <GameEvent>[];
    final sub = bus.listen(received.add);

    bus.dispatch(event);
    await Future<void>.delayed(Duration.zero);

    expect(received.single.type, GameEventTypes.regionEntered);
    expect(bus.eventLog.single.payload['regionId'], 'code_city');

    await sub.cancel();
    await bus.dispose();
  });
}
