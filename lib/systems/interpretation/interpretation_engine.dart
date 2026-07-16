import '../evidence/evidence.dart';
import 'interpretation.dart';

class InterpretationEngine {
  List<InterpretationPattern> interpret(List<Evidence> evidence) {
    final logicSignals = evidence.where((item) {
      return item.signal == 'explored_multiple_paths' ||
          item.signal == 'persisted_after_failure' ||
          item.signal == 'optimized_solution';
    }).toList();

    if (logicSignals.length < 2) return const [];

    final confidence = logicSignals
        .map((item) => item.confidence)
        .reduce((value, next) => value + next) /
        logicSignals.length;

    return [
      InterpretationPattern(
        id: 'logic_systems_emerging',
        message: 'Empiezan a aparecer señales de interés por resolver sistemas mediante lógica.',
        confidence: confidence.clamp(0.2, 0.72),
        evidenceIds: logicSignals.map((item) => item.id).toList(),
      ),
    ];
  }
}
