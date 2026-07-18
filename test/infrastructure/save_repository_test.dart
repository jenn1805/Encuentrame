import 'package:flutter_test/flutter_test.dart';
import 'package:origen/core/save/save_repository.dart';
import 'package:origen/infrastructure/local_storage/memory_save_repository.dart';

void main() {
  test('SaveRepository abstraction saves and loads state', () async {
    final repository = MemorySaveRepository();
    final save = GameSave.empty().copyWith(
      visitedRegions: {'code_city'},
      acceptedQuests: {'restore_disordered_core'},
      zoneStates: {'code_city_core': 'completed'},
      zoneProgress: {'code_city_core': 1},
      compassMessage: 'La Brújula despierta.',
    );

    await repository.save(save);
    final loaded = await repository.load();

    expect(loaded.visitedRegions, contains('code_city'));
    expect(loaded.acceptedQuests, contains('restore_disordered_core'));
    expect(loaded.zoneStates['code_city_core'], 'completed');
    expect(loaded.zoneProgress['code_city_core'], 1);
    expect(loaded.compassMessage, 'La Brújula despierta.');
  });
}
