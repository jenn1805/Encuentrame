import 'dart:async';

import 'game_event.dart';

typedef EventListener = void Function(GameEvent event);

class EventBus {
  final _controller = StreamController<GameEvent>.broadcast(sync: true);
  final List<GameEvent> _eventLog = [];

  Stream<GameEvent> get stream => _controller.stream;
  List<GameEvent> get eventLog => List.unmodifiable(_eventLog);

  void dispatch(GameEvent event) {
    _eventLog.add(event);
    _controller.add(event);
  }

  StreamSubscription<GameEvent> listen(EventListener listener) {
    return stream.listen(listener);
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
