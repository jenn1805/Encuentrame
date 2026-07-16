import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../evidence/evidence_providers.dart';
import 'interpretation.dart';
import 'interpretation_engine.dart';

final interpretationEngineProvider = Provider((ref) => InterpretationEngine());

final interpretationPatternsProvider = Provider<List<InterpretationPattern>>((ref) {
  final ledger = ref.watch(evidenceLedgerProvider);
  return ref.watch(interpretationEngineProvider).interpret(ledger.items);
});
