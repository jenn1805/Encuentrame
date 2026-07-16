import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';

enum ExplorationState {
  locked,
  available,
  explored,
  completed;

  bool get canEnter => this == available || this == explored || this == completed;
}

class RegionProgress {
  const RegionProgress({
    required this.regionId,
    required this.explorationState,
    required this.questIds,
    required this.npcIds,
    required this.evidenceTags,
    required this.progress,
  });

  factory RegionProgress.initial({
    required String regionId,
    required ExplorationState explorationState,
    List<String> questIds = const [],
    List<String> npcIds = const [],
    List<String> evidenceTags = const [],
  }) {
    return RegionProgress(
      regionId: regionId,
      explorationState: explorationState,
      questIds: questIds,
      npcIds: npcIds,
      evidenceTags: evidenceTags,
      progress: 0,
    );
  }

  final String regionId;
  final ExplorationState explorationState;
  final List<String> questIds;
  final List<String> npcIds;
  final List<String> evidenceTags;
  final double progress;

  RegionProgress copyWith({
    ExplorationState? explorationState,
    List<String>? questIds,
    List<String>? npcIds,
    List<String>? evidenceTags,
    double? progress,
  }) {
    return RegionProgress(
      regionId: regionId,
      explorationState: explorationState ?? this.explorationState,
      questIds: questIds ?? this.questIds,
      npcIds: npcIds ?? this.npcIds,
      evidenceTags: evidenceTags ?? this.evidenceTags,
      progress: progress ?? this.progress,
    );
  }
}

class WorldState {
  const WorldState({
    required this.regions,
    required this.illuminatedRoutes,
  });

  factory WorldState.initial() => const WorldState(
        regions: {},
        illuminatedRoutes: {},
      );

  final Map<String, RegionProgress> regions;
  final Set<String> illuminatedRoutes;

  Set<String> get visitedRegions {
    return regions.values
        .where(
          (region) =>
              region.explorationState == ExplorationState.explored ||
              region.explorationState == ExplorationState.completed,
        )
        .map((region) => region.regionId)
        .toSet();
  }

  WorldState copyWith({
    Map<String, RegionProgress>? regions,
    Set<String>? illuminatedRoutes,
  }) {
    return WorldState(
      regions: regions ?? this.regions,
      illuminatedRoutes: illuminatedRoutes ?? this.illuminatedRoutes,
    );
  }

  RegionProgress region(String regionId) {
    return regions[regionId] ??
        RegionProgress.initial(
          regionId: regionId,
          explorationState: ExplorationState.locked,
        );
  }
}

class WorldController extends Notifier<WorldState> {
  @override
  WorldState build() {
    final sub = ref.read(eventBusProvider).listen((event) {
      if (event.type == GameEventTypes.regionEntered) {
        final regionId = event.payload['regionId']! as String;
        final current = state.region(regionId);
        state = state.copyWith(
          regions: {
            ...state.regions,
            regionId: current.copyWith(
              explorationState: current.explorationState == ExplorationState.completed
                  ? ExplorationState.completed
                  : ExplorationState.explored,
              progress: current.progress == 0 ? 0.25 : current.progress,
            ),
          },
        );
      }
      if (event.type == GameEventTypes.miniGameCompleted && event.payload['completed'] == true) {
        final minigameId = event.payload['minigameId'];
        if (minigameId == 'disordered_core') {
          final current = state.region('code_city');
          state = state.copyWith(
            regions: {
              ...state.regions,
              'code_city': current.copyWith(
                explorationState: ExplorationState.completed,
                progress: 1,
              ),
            },
          );
        }
      }
      if (event.type == GameEventTypes.routeIlluminated) {
        state = state.copyWith(
          illuminatedRoutes: {...state.illuminatedRoutes, event.payload['routeId']! as String},
        );
      }
    });
    ref.onDispose(sub.cancel);
    return WorldState.initial();
  }

  void registerRegion({
    required String regionId,
    required ExplorationState explorationState,
    required List<String> questIds,
    required List<String> npcIds,
    required List<String> evidenceTags,
  }) {
    if (state.regions.containsKey(regionId)) return;
    state = state.copyWith(
      regions: {
        ...state.regions,
        regionId: RegionProgress.initial(
          regionId: regionId,
          explorationState: explorationState,
          questIds: questIds,
          npcIds: npcIds,
          evidenceTags: evidenceTags,
        ),
      },
    );
  }
}

final worldControllerProvider = NotifierProvider<WorldController, WorldState>(WorldController.new);
