import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/events/event_providers.dart';
import 'evidence_ledger.dart';

final evidenceLedgerProvider = Provider<EvidenceLedger>((ref) {
  final ledger = EvidenceLedger();
  final subscription = ref.read(eventBusProvider).listen(ledger.consume);
  ref.onDispose(subscription.cancel);
  return ledger;
});
