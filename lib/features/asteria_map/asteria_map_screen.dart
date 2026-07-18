import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/content/content_models.dart';
import '../../core/content/content_repository.dart';
import '../../systems/compass/compass_controller.dart';
import '../../systems/world/world_state.dart';
import '../../ui/widgets/origen_panel.dart';

class AsteriaMapScreen extends ConsumerStatefulWidget {
  const AsteriaMapScreen({super.key});

  @override
  ConsumerState<AsteriaMapScreen> createState() => _AsteriaMapScreenState();
}

class _AsteriaMapScreenState extends ConsumerState<AsteriaMapScreen> {
  late final Future<AsteriaContent> _asteriaFuture;

  @override
  void initState() {
    super.initState();
    _asteriaFuture = ref.read(contentRepositoryProvider).getAsteriaContent();
  }

  @override
  Widget build(BuildContext context) {
    final compass = ref.watch(compassControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de Asteria')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OrigenPanel(child: Text(compass.message)),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder(
                future: _asteriaFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final asteria = snapshot.data!;
                  _registerWorld(ref, asteria);

                  return AsteriaWorldCanvas(
                    regions: asteria.regions,
                    onEnterRegion: (region) => context.go('/code-city'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _registerWorld(WidgetRef ref, AsteriaContent asteria) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = ref.read(worldControllerProvider.notifier);
      for (final region in asteria.regions) {
        controller.registerRegion(
          regionId: region.id,
          explorationState: _explorationStateFromContent(region.initialExplorationState),
          questIds: region.questIds,
          npcIds: region.npcIds,
          evidenceTags: region.evidenceTags,
        );
      }
      for (final zone in asteria.zones) {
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

  ExplorationState _explorationStateFromContent(String value) {
    return switch (value) {
      'available' => ExplorationState.available,
      'explored' => ExplorationState.explored,
      'completed' => ExplorationState.completed,
      _ => ExplorationState.locked,
    };
  }
}

class AsteriaWorldCanvas extends ConsumerWidget {
  const AsteriaWorldCanvas({
    required this.regions,
    required this.onEnterRegion,
    super.key,
  });

  final List<RegionContent> regions;
  final ValueChanged<RegionContent> onEnterRegion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final world = ref.watch(worldControllerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF101A2D),
            border: Border.all(color: const Color(0xFF41D6C3).withOpacity(0.25)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _AsteriaRoutePainter(
                    regions: regions,
                    world: world,
                  ),
                ),
              ),
              for (final region in regions)
                _RegionNode(
                  region: region,
                  progress: world.region(region.id),
                  canvasSize: constraints.biggest,
                  onTap: () => onEnterRegion(region),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RegionNode extends StatelessWidget {
  const _RegionNode({
    required this.region,
    required this.progress,
    required this.canvasSize,
    required this.onTap,
  });

  final RegionContent region;
  final RegionProgress progress;
  final Size canvasSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const baseSize = 128.0;
    final nodeSize = baseSize * region.map.size;
    final left = (canvasSize.width * region.map.x) - (nodeSize / 2);
    final top = (canvasSize.height * region.map.y) - (nodeSize / 2);
    final colors = _colorsFor(progress.explorationState);

    return Positioned(
      left: left.clamp(8, canvasSize.width - nodeSize - 8).toDouble(),
      top: top.clamp(8, canvasSize.height - nodeSize - 8).toDouble(),
      width: nodeSize,
      child: IgnorePointer(
        ignoring: !progress.explorationState.canEnter,
        child: Opacity(
          opacity: progress.explorationState == ExplorationState.locked ? 0.45 : 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.$1,
                border: Border.all(color: colors.$2, width: 1.5),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: colors.$2.withOpacity(0.24),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_iconFor(region.map.visualKind), color: colors.$2),
                  const SizedBox(height: 8),
                  Text(region.name, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Text(
                    _labelFor(progress.explorationState),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.$2),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress.progress,
                    minHeight: 4,
                    backgroundColor: Colors.white10,
                    color: colors.$2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color) _colorsFor(ExplorationState state) {
    return switch (state) {
      ExplorationState.locked => (const Color(0xFF151923), const Color(0xFF6C7280)),
      ExplorationState.available => (const Color(0xFF16243A), const Color(0xFF41D6C3)),
      ExplorationState.explored => (const Color(0xFF1F2E43), const Color(0xFFFFB84D)),
      ExplorationState.completed => (const Color(0xFF19352D), const Color(0xFF76E39D)),
    };
  }

  IconData _iconFor(String visualKind) {
    return switch (visualKind) {
      'digital_city' => Icons.hub_outlined,
      _ => Icons.travel_explore,
    };
  }

  String _labelFor(ExplorationState state) {
    return switch (state) {
      ExplorationState.locked => 'Bloqueado',
      ExplorationState.available => 'Disponible',
      ExplorationState.explored => 'Explorado',
      ExplorationState.completed => 'Completado',
    };
  }
}

class _AsteriaRoutePainter extends CustomPainter {
  const _AsteriaRoutePainter({
    required this.regions,
    required this.world,
  });

  final List<RegionContent> regions;
  final WorldState world;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF41D6C3).withOpacity(0.18);

    for (final region in regions) {
      final origin = Offset(size.width * region.map.x, size.height * region.map.y);
      for (final routeId in region.map.routeTo) {
        final isIlluminated = world.illuminatedRoutes.contains(routeId);
        final routePaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isIlluminated ? 4 : 2
          ..color = isIlluminated
              ? const Color(0xFFFFB84D).withOpacity(0.85)
              : paint.color;

        final destination = origin + const Offset(120, -96);
        canvas.drawLine(origin, destination, routePaint);
        canvas.drawCircle(destination, isIlluminated ? 8 : 5, routePaint..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AsteriaRoutePainter oldDelegate) {
    return oldDelegate.regions != regions || oldDelegate.world != world;
  }
}
