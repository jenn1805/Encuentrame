import 'package:flutter_test/flutter_test.dart';
import 'package:origen/core/events/game_event.dart';
import 'package:origen/systems/evidence/evidence_ledger.dart';

void main() {
  test('EvidenceLedger consumes EvidenceGenerated events only', () {
    final ledger = EvidenceLedger();
    final now = DateTime.utc(2026);

    ledger.consume(GameEvent(
      id: 'ignored',
      type: GameEventTypes.regionEntered,
      occurredAt: now,
      payload: {'regionId': 'code_city'},
    ));

    ledger.consume(GameEvent(
      id: 'event-1',
      type: GameEventTypes.evidenceGenerated,
      occurredAt: now,
      payload: {
        'id': 'evidence-1',
        'sourceEventId': 'event-1',
        'signal': 'optimized_solution',
        'context': 'code_city.disordered_core',
        'confidence': 0.7,
        'occurredAt': now.toIso8601String(),
      },
    ));

    expect(ledger.items, hasLength(1));
    expect(ledger.bySignal('optimized_solution').single.context, 'code_city.disordered_core');
  });
}
