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

class ZoneProgress {
  const ZoneProgress({
    required this.zoneId,
    required this.regionId,
    required this.explorationState,
    required this.questIds,
    required this.minigameIds,
    required this.npcIds,
    required this.evidenceTags,
    required this.progressTrackers,
    required this.progress,
  });

  factory ZoneProgress.initial({
    required String zoneId,
    required String regionId,
    required ExplorationState explorationState,
    List<String> questIds = const [],
    List<String> minigameIds = const [],
    List<String> npcIds = const [],
    List<String> evidenceTags = const [],
    List<String> progressTrackers = const [],
  }) {
    return ZoneProgress(
      zoneId: zoneId,
      regionId: regionId,
      explorationState: explorationState,
      questIds: questIds,
      minigameIds: minigameIds,
      npcIds: npcIds,
      evidenceTags: evidenceTags,
      progressTrackers: progressTrackers,
      progress: 0,
    );
  }

  final String zoneId;
  final String regionId;
  final ExplorationState explorationState;
  final List<String> questIds;
  final List<String> minigameIds;
  final List<String> npcIds;
  final List<String> evidenceTags;
  final List<String> progressTrackers;
  final double progress;

  bool tracksQuest(String questId) => progressTrackers.contains(questId) || questIds.contains(questId);
  bool tracksMinigame(String minigameId) => progressTrackers.contains(minigameId) || minigameIds.contains(minigameId);

  ZoneProgress copyWith({
    ExplorationState? explorationState,
    List<String>? questIds,
    List<String>? minigameIds,
    List<String>? npcIds,
    List<String>? evidenceTags,
    List<String>? progressTrackers,
    double? progress,
  }) {
    return ZoneProgress(
      zoneId: zoneId,
      regionId: regionId,
      explorationState: explorationState ?? this.explorationState,
      questIds: questIds ?? this.questIds,
      minigameIds: minigameIds ?? this.minigameIds,
      npcIds: npcIds ?? this.npcIds,
      evidenceTags: evidenceTags ?? this.evidenceTags,
      progressTrackers: progressTrackers ?? this.progressTrackers,
      progress: progress ?? this.progress,
    );
  }
}

class WorldState {
  const WorldState({
    required this.regions,
    required this.zones,
    required this.illuminatedRoutes,
  });

  factory WorldState.initial() => const WorldState(
        regions: {},
        zones: {},
        illuminatedRoutes: {},
      );

  final Map<String, RegionProgress> regions;
  final Map<String, ZoneProgress> zones;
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
    Map<String, ZoneProgress>? zones,
    Set<String>? illuminatedRoutes,
  }) {
    return WorldState(
      regions: regions ?? this.regions,
      zones: zones ?? this.zones,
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

  ZoneProgress zone(String zoneId) {
    return zones[zoneId] ??
        ZoneProgress.initial(
          zoneId: zoneId,
          regionId: '',
          explorationState: ExplorationState.locked,
        );
  }

  List<ZoneProgress> zonesForRegion(String regionId) {
    return zones.values.where((zone) => zone.regionId == regionId).toList(growable: false);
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
        final minigameId = event.payload['minigameId']! as String;
        final updatedZones = <String, ZoneProgress>{...state.zones};
        final completedRegionIds = <String>{};

        for (final zone in state.zones.values) {
          if (!zone.tracksMinigame(minigameId)) continue;
          updatedZones[zone.zoneId] = zone.copyWith(
            explorationState: ExplorationState.completed,
            progress: 1,
          );
          completedRegionIds.add(zone.regionId);
        }

        if (updatedZones.length != state.zones.length || completedRegionIds.isNotEmpty) {
          final updatedRegions = <String, RegionProgress>{...state.regions};
          for (final regionId in completedRegionIds) {
            final current = state.region(regionId);
            final regionZones = updatedZones.values.where((zone) => zone.regionId == regionId).toList();
            final completedZones = regionZones
                .where((zone) => zone.explorationState == ExplorationState.completed)
                .length;
            final progress = regionZones.isEmpty ? current.progress : completedZones / regionZones.length;
            updatedRegions[regionId] = current.copyWith(
              explorationState: progress >= 1 ? ExplorationState.completed : ExplorationState.explored,
              progress: progress,
            );
          }
          state = state.copyWith(
            regions: updatedRegions,
            zones: updatedZones,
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

  void registerZone({
    required String zoneId,
    required String regionId,
    required ExplorationState explorationState,
    required List<String> questIds,
    required List<String> minigameIds,
    required List<String> npcIds,
    required List<String> evidenceTags,
    required List<String> progressTrackers,
  }) {
    if (state.zones.containsKey(zoneId)) return;
    state = state.copyWith(
      zones: {
        ...state.zones,
        zoneId: ZoneProgress.initial(
          zoneId: zoneId,
          regionId: regionId,
          explorationState: explorationState,
          questIds: questIds,
          minigameIds: minigameIds,
          npcIds: npcIds,
          evidenceTags: evidenceTags,
          progressTrackers: progressTrackers,
        ),
      },
    );
  }
}

final worldControllerProvider = NotifierProvider<WorldController, WorldState>(WorldController.new);
