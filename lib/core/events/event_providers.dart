import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'event_bus.dart';
import 'event_factory.dart';

final eventBusProvider = Provider<EventBus>((ref) {
  final bus = EventBus();
  ref.onDispose(bus.dispose);
  return bus;
});

final eventFactoryProvider = Provider<EventFactory>((ref) => EventFactory());
