import '../events/game_event.dart';

class RegionContent {
  const RegionContent({
    required this.id,
    required this.name,
    required this.description,
    required this.map,
    required this.initialExplorationState,
    required this.npcIds,
    required this.questIds,
    required this.minigameIds,
    required this.evidenceTags,
    required this.progressTrackers,
    required this.zoneIds,
  });

  final String id;
  final String name;
  final String description;
  final RegionMapContent map;
  final String initialExplorationState;
  final List<String> npcIds;
  final List<String> questIds;
  final List<String> minigameIds;
  final List<String> evidenceTags;
  final List<String> progressTrackers;
  final List<String> zoneIds;

  factory RegionContent.fromJson(JsonMap json) => RegionContent(
        id: json['id']! as String,
        name: json['name']! as String,
        description: json['description']! as String,
        map: RegionMapContent.fromJson(Map<String, Object?>.from(json['map']! as Map)),
        initialExplorationState: json['initialExplorationState']! as String,
        npcIds: List<String>.from(json['npcIds']! as List),
        questIds: List<String>.from(json['questIds']! as List),
        minigameIds: List<String>.from(json['minigameIds']! as List),
        evidenceTags: List<String>.from(json['evidenceTags']! as List),
        progressTrackers: List<String>.from(json['progressTrackers']! as List),
        zoneIds: List<String>.from(json['zoneIds']! as List),
      );
}

class WorldZoneContent {
  const WorldZoneContent({
    required this.id,
    required this.regionId,
    required this.name,
    required this.description,
    required this.initialExplorationState,
    required this.questIds,
    required this.minigameIds,
    required this.npcIds,
    required this.evidenceTags,
    required this.progressTrackers,
  });

  final String id;
  final String regionId;
  final String name;
  final String description;
  final String initialExplorationState;
  final List<String> questIds;
  final List<String> minigameIds;
  final List<String> npcIds;
  final List<String> evidenceTags;
  final List<String> progressTrackers;

  factory WorldZoneContent.fromJson(JsonMap json) => WorldZoneContent(
        id: json['id']! as String,
        regionId: json['regionId']! as String,
        name: json['name']! as String,
        description: json['description']! as String,
        initialExplorationState: json['initialExplorationState']! as String,
        questIds: List<String>.from(json['questIds']! as List),
        minigameIds: List<String>.from(json['minigameIds']! as List),
        npcIds: List<String>.from(json['npcIds']! as List),
        evidenceTags: List<String>.from(json['evidenceTags']! as List),
        progressTrackers: List<String>.from(json['progressTrackers']! as List),
      );
}

class RegionMapContent {
  const RegionMapContent({
    required this.x,
    required this.y,
    required this.size,
    required this.visualKind,
    required this.routeTo,
  });

  final double x;
  final double y;
  final double size;
  final String visualKind;
  final List<String> routeTo;

  factory RegionMapContent.fromJson(JsonMap json) => RegionMapContent(
        x: (json['x']! as num).toDouble(),
        y: (json['y']! as num).toDouble(),
        size: (json['size']! as num).toDouble(),
        visualKind: json['visualKind']! as String,
        routeTo: List<String>.from(json['routeTo']! as List),
      );
}

class WorldMapContent {
  const WorldMapContent({
    required this.id,
    required this.name,
    required this.regionIds,
  });

  final String id;
  final String name;
  final List<String> regionIds;

  factory WorldMapContent.fromJson(JsonMap json) => WorldMapContent(
        id: json['id']! as String,
        name: json['name']! as String,
        regionIds: List<String>.from(json['regionIds']! as List),
      );
}

class AsteriaContent {
  const AsteriaContent({
    required this.map,
    required this.regions,
    required this.zones,
  });

  final WorldMapContent map;
  final List<RegionContent> regions;
  final List<WorldZoneContent> zones;

  List<WorldZoneContent> zonesForRegion(String regionId) {
    return zones.where((zone) => zone.regionId == regionId).toList(growable: false);
  }
}

class NpcContent {
  const NpcContent({
    required this.id,
    required this.name,
    required this.regionId,
    required this.dialogue,
  });

  final String id;
  final String name;
  final String regionId;
  final Map<String, String> dialogue;

  factory NpcContent.fromJson(JsonMap json) => NpcContent(
        id: json['id']! as String,
        name: json['name']! as String,
        regionId: json['regionId']! as String,
        dialogue: Map<String, String>.from(json['dialogue']! as Map),
      );
}

class QuestContent {
  const QuestContent({
    required this.id,
    required this.title,
    required this.description,
    required this.regionId,
    required this.giverNpcId,
    required this.minigameId,
  });

  final String id;
  final String title;
  final String description;
  final String regionId;
  final String giverNpcId;
  final String minigameId;

  factory QuestContent.fromJson(JsonMap json) => QuestContent(
        id: json['id']! as String,
        title: json['title']! as String,
        description: json['description']! as String,
        regionId: json['regionId']! as String,
        giverNpcId: json['giverNpcId']! as String,
        minigameId: json['minigameId']! as String,
      );
}

class MinigameContent {
  const MinigameContent({
    required this.id,
    required this.name,
    required this.templateType,
    required this.regionId,
    required this.questId,
    required this.instructions,
  });

  final String id;
  final String name;
  final String templateType;
  final String regionId;
  final String questId;
  final String instructions;

  factory MinigameContent.fromJson(JsonMap json) => MinigameContent(
        id: json['id']! as String,
        name: json['name']! as String,
        templateType: json['templateType']! as String,
        regionId: json['regionId']! as String,
        questId: json['questId']! as String,
        instructions: json['instructions']! as String,
      );
}
