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

  test('WorldState can track zones with missions and minigames', () {
    var world = WorldState.initial();

    world = world.copyWith(
      zones: {
        'code_city_core': ZoneProgress.initial(
          zoneId: 'code_city_core',
          regionId: 'code_city',
          explorationState: ExplorationState.available,
          questIds: const ['restore_disordered_core'],
          minigameIds: const ['disordered_core'],
          npcIds: const ['nara'],
          evidenceTags: const ['logic', 'persistence'],
          progressTrackers: const ['restore_disordered_core', 'disordered_core'],
        ),
      },
    );

    final zone = world.zone('code_city_core');

    expect(zone.explorationState, ExplorationState.available);
    expect(zone.tracksQuest('restore_disordered_core'), isTrue);
    expect(zone.tracksMinigame('disordered_core'), isTrue);
    expect(world.zonesForRegion('code_city').single.zoneId, 'code_city_core');
  });
}
