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
import '../../ui/widgets/origen_panel.dart';

class CodeCityScreen extends ConsumerStatefulWidget {
  const CodeCityScreen({super.key});

  @override
  ConsumerState<CodeCityScreen> createState() => _CodeCityScreenState();
}

class _CodeCityScreenState extends ConsumerState<CodeCityScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(eventBusProvider).dispatch(
            ref.read(eventFactoryProvider).create(
              GameEventTypes.regionEntered,
              payload: {'regionId': 'code_city'},
            ),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final quests = ref.watch(questControllerProvider);
    final memory = ref.watch(npcMemoryControllerProvider);
    final contentRepository = ref.watch(contentRepositoryProvider);
    final accepted = quests.accepted.contains('restore_disordered_core');
    final completed = quests.completed.contains('restore_disordered_core');

    return Scaffold(
      appBar: AppBar(title: const Text('Ciudad Código')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder(
          future: Future.wait<Object>([
            contentRepository.getNpc('nara'),
            contentRepository.getQuest('restore_disordered_core'),
          ]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final nara = snapshot.data![0] as NpcContent;
            final quest = snapshot.data![1] as QuestContent;
            var naraLine = nara.dialogue['welcome']!;
            if (accepted && !completed) naraLine = nara.dialogue['quest']!;
            if (memory.flags.contains('nara_noticed_compass_route')) {
              naraLine = nara.dialogue['after_compass']!;
            } else if (completed) {
              naraLine = nara.dialogue['after_minigame']!;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OrigenPanel(child: Text('${nara.name}: "$naraLine"')),
                const SizedBox(height: 16),
                if (!accepted)
                  FilledButton(
                    onPressed: () {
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
                    },
                    child: Text('Aceptar misión: ${quest.title}'),
                  ),
                if (accepted && !completed)
                  FilledButton(
                    onPressed: () => context.go('/minigames/disordered-core'),
                    child: const Text('Entrar al Núcleo Desordenado'),
                  ),
                if (completed)
                  FilledButton(
                    onPressed: () => context.go('/map'),
                    child: const Text('Volver al mapa'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
