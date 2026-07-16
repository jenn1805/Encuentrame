import '../../core/events/game_event.dart';
import 'evidence.dart';

class EvidenceLedger {
  final List<Evidence> _items = [];

  List<Evidence> get items => List.unmodifiable(_items);

  void consume(GameEvent event) {
    if (event.type != GameEventTypes.evidenceGenerated) return;
    final evidence = Evidence.fromJson(event.payload);
    _items.add(evidence);
  }

  List<Evidence> bySignal(String signal) {
    return _items.where((item) => item.signal == signal).toList(growable: false);
  }
}
