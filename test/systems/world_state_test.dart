import 'package:flutter_test/flutter_test.dart';
import 'package:origen/systems/world/world_state.dart';

void main() {
  test('WorldState tracks region exploration lifecycle', () {
    var world = WorldState.initial();
    const codeCity = 'code_city';

    world = world.copyWith(
      regions: {
        codeCity: RegionProgress.initial(
          regionId: codeCity,
          explorationState: ExplorationState.available,
          questIds: const ['restore_disordered_core'],
          npcIds: const ['nara'],
          evidenceTags: const ['logic'],
        ),
      },
    );

    expect(world.region(codeCity).explorationState, ExplorationState.available);
    expect(world.region(codeCity).questIds, contains('restore_disordered_core'));

    world = world.copyWith(
      regions: {
        ...world.regions,
        codeCity: world.region(codeCity).copyWith(
          explorationState: ExplorationState.completed,
          progress: 1,
        ),
      },
    );

    expect(world.visitedRegions, contains(codeCity));
    expect(world.region(codeCity).progress, 1);
  });
}
