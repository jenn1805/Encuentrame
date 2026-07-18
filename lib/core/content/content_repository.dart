import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'content_models.dart';

abstract interface class ContentRepository {
  Future<WorldMapContent> getWorldMap();
  Future<AsteriaContent> getAsteriaContent();
  Future<List<RegionContent>> getWorldRegions();
  Future<RegionContent> getRegion(String id);
  Future<WorldZoneContent> getZone(String id);
  Future<List<WorldZoneContent>> getRegionZones(String regionId);
  Future<NpcContent> getNpc(String id);
  Future<QuestContent> getQuest(String id);
  Future<MinigameContent> getMinigame(String id);
}

class AssetContentRepository implements ContentRepository {
  const AssetContentRepository();

  Future<Map<String, Object?>> _loadJson(String path) async {
    final raw = await rootBundle.loadString(path);
    return Map<String, Object?>.from(jsonDecode(raw) as Map);
  }

  @override
  Future<WorldMapContent> getWorldMap() async {
    return WorldMapContent.fromJson(await _loadJson('assets/content/world_map.json'));
  }

  @override
  Future<AsteriaContent> getAsteriaContent() async {
    final map = await getWorldMap();
    final regions = await Future.wait(map.regionIds.map(getRegion));
    final zones = await Future.wait(
      regions.expand((region) => region.zoneIds).map(getZone),
    );
    return AsteriaContent(map: map, regions: regions, zones: zones);
  }

  @override
  Future<List<RegionContent>> getWorldRegions() async {
    final map = await getWorldMap();
    return Future.wait(map.regionIds.map(getRegion));
  }

  @override
  Future<RegionContent> getRegion(String id) async {
    return RegionContent.fromJson(await _loadJson('assets/content/regions/$id.json'));
  }

  @override
  Future<WorldZoneContent> getZone(String id) async {
    return WorldZoneContent.fromJson(await _loadJson('assets/content/zones/$id.json'));
  }

  @override
  Future<List<WorldZoneContent>> getRegionZones(String regionId) async {
    final region = await getRegion(regionId);
    return Future.wait(region.zoneIds.map(getZone));
  }

  @override
  Future<NpcContent> getNpc(String id) async {
    return NpcContent.fromJson(await _loadJson('assets/content/npcs/$id.json'));
  }

  @override
  Future<QuestContent> getQuest(String id) async {
    return QuestContent.fromJson(await _loadJson('assets/content/quests/$id.json'));
  }

  @override
  Future<MinigameContent> getMinigame(String id) async {
    return MinigameContent.fromJson(await _loadJson('assets/content/minigames/$id.json'));
  }
}

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return const AssetContentRepository();
});
