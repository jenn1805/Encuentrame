import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/content/content_models.dart';
import '../../core/content/content_repository.dart';
import '../../core/events/event_factory.dart';
import '../../core/events/event_providers.dart';
import '../../core/events/game_event.dart';
import '../../systems/npcs/npc_memory.dart';
import '../../systems/quests/quest_state.dart';
import '../../systems/world/world_state.dart';
import '../../systems/minigames/minigame_route_resolver.dart';
import '../../ui/widgets/origen_panel.dart';

class CodeCityScreen extends ConsumerStatefulWidget {
  const CodeCityScreen({super.key});

  @override
  ConsumerState<CodeCityScreen> createState() => _CodeCityScreenState();
}

class _CodeCityScreenState extends ConsumerState<CodeCityScreen> {
  late final Future<_CodeCityContent> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _loadContent();
    Future.microtask(() {
      ref.read(eventBusProvider).dispatch(
            ref.read(eventFactoryProvider).create(
              GameEventTypes.regionEntered,
              payload: {'regionId': 'code_city'},
            ),
          );
    });
  }

  Future<_CodeCityContent> _loadContent() async {
    final repository = ref.read(contentRepositoryProvider);
    final region = await repository.getRegion('code_city');
    final zones = await repository.getRegionZones(region.id);
    final primaryZone = zones.first;
    final nara = await repository.getNpc(primaryZone.npcIds.first);
    final quest = await repository.getQuest(primaryZone.questIds.first);
    return _CodeCityContent(region: region, zones: zones, nara: nara, quest: quest);
  }

  @override
  Widget build(BuildContext context) {
    final quests = ref.watch(questControllerProvider);
    final memory = ref.watch(npcMemoryControllerProvider);
    final world = ref.watch(worldControllerProvider);
    final accepted = quests.accepted.isNotEmpty;
    final completed = quests.completed.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Ciudad Codigo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<_CodeCityContent>(
          future: _contentFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final content = snapshot.data!;
            _registerZones(content.zones);

            var naraLine = content.nara.dialogue['welcome']!;
            if (accepted && !completed) naraLine = content.nara.dialogue['quest']!;
            if (memory.flags.contains('nara_noticed_compass_route')) {
              naraLine = content.nara.dialogue['after_compass']!;
            } else if (completed) {
              naraLine = content.nara.dialogue['after_minigame']!;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OrigenPanel(child: Text('${content.nara.name}: "$naraLine"')),
                const SizedBox(height: 16),
                Text('Lugares de ${content.region.name}', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: content.zones.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final zone = content.zones[index];
                      final progress = world.zone(zone.id);
                      return _ZoneEntry(
                        zone: zone,
                        progress: progress,
                        accepted: accepted,
                        completed: completed,
                        onAcceptQuest: () => _acceptQuest(content.nara, content.quest),
                        onEnterMinigame: () => context.go(
                          const MinigameRouteResolver().routeFor(zone.minigameIds.first),
                        ),
                        onReturnToMap: () => context.go('/map'),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _registerZones(List<WorldZoneContent> zones) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = ref.read(worldControllerProvider.notifier);
      for (final zone in zones) {
        controller.registerZone(
          zoneId: zone.id,
          regionId: zone.regionId,
          explorationState: _explorationStateFromContent(zone.initialExplorationState),
          questIds: zone.questIds,
          minigameIds: zone.minigameIds,
          npcIds: zone.npcIds,
          evidenceTags: zone.evidenceTags,
          progressTrackers: zone.progressTrackers,
        );
      }
    });
  }

  void _acceptQuest(NpcContent nara, QuestContent quest) {
    ref.read(eventBusProvider).dispatch(
          ref.read(eventFactoryProvider).create(
            GameEventTypes.npcConversationStarted,
            payload: {'npcId': nara.id, 'regionId': nara.regionId},
          ),
        );
    ref.read(eventBusProvider).dispatch(
          ref.read(eventFactoryProvider).create(
            GameEventTypes.questAccepted,
            payload: {'questId': quest.id},
          ),
        );
  }

  ExplorationState _explorationStateFromContent(String value) {
    return switch (value) {
      'available' => ExplorationState.available,
      'explored' => ExplorationState.explored,
      'completed' => ExplorationState.completed,
      _ => ExplorationState.locked,
    };
  }
}

class _ZoneEntry extends StatelessWidget {
  const _ZoneEntry({
    required this.zone,
    required this.progress,
    required this.accepted,
    required this.completed,
    required this.onAcceptQuest,
    required this.onEnterMinigame,
    required this.onReturnToMap,
  });

  final WorldZoneContent zone;
  final ZoneProgress progress;
  final bool accepted;
  final bool completed;
  final VoidCallback onAcceptQuest;
  final VoidCallback onEnterMinigame;
  final VoidCallback onReturnToMap;

  @override
  Widget build(BuildContext context) {
    return OrigenPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(zone.name, style: Theme.of(context).textTheme.titleMedium)),
              Text(_labelFor(progress.explorationState), style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(zone.description),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress.progress,
            minHeight: 4,
            backgroundColor: Colors.white10,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final questId in zone.questIds)
                Chip(label: Text('Mision: $questId')),
              for (final minigameId in zone.minigameIds)
                Chip(label: Text('Minijuego: $minigameId')),
            ],
          ),
          const SizedBox(height: 12),
          if (!accepted)
            FilledButton(
              onPressed: progress.explorationState.canEnter ? onAcceptQuest : null,
              child: const Text('Aceptar mision'),
            ),
          if (accepted && !completed)
            FilledButton(
              onPressed: progress.explorationState.canEnter ? onEnterMinigame : null,
              child: const Text('Entrar al Nucleo Desordenado'),
            ),
          if (completed)
            FilledButton(
              onPressed: onReturnToMap,
              child: const Text('Volver al mapa'),
            ),
        ],
      ),
    );
  }

  String _labelFor(ExplorationState state) {
    return switch (state) {
      ExplorationState.locked => 'Bloqueada',
      ExplorationState.available => 'Disponible',
      ExplorationState.explored => 'Explorada',
      ExplorationState.completed => 'Completada',
    };
  }
}

class _CodeCityContent {
  const _CodeCityContent({
    required this.region,
    required this.zones,
    required this.nara,
    required this.quest,
  });

  final RegionContent region;
  final List<WorldZoneContent> zones;
  final NpcContent nara;
  final QuestContent quest;
}
