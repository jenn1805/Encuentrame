import 'package:flutter_test/flutter_test.dart';
import 'package:origen/systems/evidence/evidence.dart';
import 'package:origen/systems/interpretation/interpretation_engine.dart';

void main() {
  test('InterpretationEngine does not force conclusions from one evidence', () {
    final engine = InterpretationEngine();
    final patterns = engine.interpret([
      Evidence(
        id: 'e1',
        sourceEventId: 'event-1',
        signal: 'optimized_solution',
        context: 'code_city.disordered_core',
        confidence: 0.7,
        occurredAt: DateTime.utc(2026),
      ),
    ]);

    expect(patterns, isEmpty);
  });

  test('InterpretationEngine detects early logic pattern from accumulated evidence', () {
    final engine = InterpretationEngine();
    final patterns = engine.interpret([
      Evidence(
        id: 'e1',
        sourceEventId: 'event-1',
        signal: 'optimized_solution',
        context: 'code_city.disordered_core',
        confidence: 0.7,
        occurredAt: DateTime.utc(2026),
      ),
      Evidence(
        id: 'e2',
        sourceEventId: 'event-2',
        signal: 'explored_multiple_paths',
        context: 'code_city.disordered_core',
        confidence: 0.58,
        occurredAt: DateTime.utc(2026),
      ),
    ]);

    expect(patterns.single.id, 'logic_systems_emerging');
    expect(patterns.single.message, contains('Empiezan a aparecer señales'));
  });
}
