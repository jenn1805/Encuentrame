import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_repository.dart';
import '../../../systems/compass/compass_controller.dart';
import '../../../systems/minigames/minigame_result.dart';
import '../../../systems/minigames/minigame_runner.dart';
import '../../../systems/save/save_coordinator.dart';
import '../../../ui/widgets/origen_panel.dart';

class DisorderedCoreScreen extends ConsumerStatefulWidget {
  const DisorderedCoreScreen({super.key});

  @override
  ConsumerState<DisorderedCoreScreen> createState() => _DisorderedCoreScreenState();
}

class _DisorderedCoreScreenState extends ConsumerState<DisorderedCoreScreen> {
  final List<String> _program = [
    'Enviar energía al Archivo',
    'ERROR: repetir ruta',
    'Validar destino',
    'Abrir compuerta',
  ];
  var _attempts = 1;
  var _moves = 0;
  var _usedHint = false;
  var _explored = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(minigameRunnerProvider).start('disordered_core'));
  }

  bool get _isSolved {
    return _program.length == 3 &&
        _program[0] == 'Validar destino' &&
        _program[1] == 'Abrir compuerta' &&
        _program[2] == 'Enviar energía al Archivo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('El Núcleo Desordenado')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder(
              future: ref.read(contentRepositoryProvider).getMinigame('disordered_core'),
              builder: (context, snapshot) {
                return OrigenPanel(
                  child: Text(
                    snapshot.data?.instructions ??
                        'Ordena las instrucciones, elimina el error y activa el núcleo.',
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: _program.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final item = _program.removeAt(oldIndex);
                    _program.insert(newIndex, item);
                    _moves += 1;
                    _explored = true;
                  });
                },
                itemBuilder: (context, index) {
                  final item = _program[index];
                  return Card(
                    key: ValueKey(item),
                    child: ListTile(
                      leading: Text('${index + 1}'),
                      title: Text(item),
                      trailing: item.startsWith('ERROR')
                          ? IconButton(
                              tooltip: 'Eliminar error',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                setState(() {
                                  _program.removeAt(index);
                                  _moves += 1;
                                });
                              },
                            )
                          : const Icon(Icons.drag_handle),
                    ),
                  );
                },
              ),
            ),
            if (_feedback != null) OrigenPanel(child: Text(_feedback!)),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () async {
                    setState(() {
                      _usedHint = true;
                      _feedback = 'Nara susurra: "Un sistema respira mejor cuando valida antes de abrir caminos."';
                    });
                  },
                  child: const Text('Pedir pista'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _attempts += 1;
                      _program
                        ..clear()
                        ..addAll([
                          'Enviar energía al Archivo',
                          'ERROR: repetir ruta',
                          'Validar destino',
                          'Abrir compuerta',
                        ]);
                      _feedback = 'El núcleo vuelve a su estado inicial. Esta vez conoces mejor su patrón.';
                    });
                  },
                  child: const Text('Reintentar'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () async {
                    if (!_isSolved) {
                      setState(() {
                        _attempts += 1;
                        _feedback = 'El flujo aún rebota. El núcleo no castiga el error: lo convierte en pista.';
                      });
                      return;
                    }

                    ref.read(minigameRunnerProvider).complete(
                          MinigameResult(
                            minigameId: 'disordered_core',
                            questId: 'restore_disordered_core',
                            completed: true,
                            attempts: _attempts,
                            moves: _moves,
                            usedHint: _usedHint,
                            optimized: _moves <= 4,
                            exploredMultiplePaths: _explored,
                          ),
                        );
                    ref.read(compassControllerProvider.notifier).refreshFromInterpretation();
                    await ref.read(saveCoordinatorProvider).persist();
                    if (!context.mounted) return;
                    context.go('/code-city');
                  },
                  child: const Text('Activar núcleo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
