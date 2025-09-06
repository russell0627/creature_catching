import 'package:creature_catching/catch_screen.dart';
import 'package:creature_catching/creature.dart';
import 'package:creature_catching/tide_controller.dart';
import 'package:creature_catching/tide_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainTideScreen extends ConsumerWidget {
  const MainTideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tideState = ref.watch(tideControllerProvider);
    final tideController = ref.read(tideControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unpredictable Tide'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('The Unpredictable Tide', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: tideState.tideLevel,
                  minHeight: 20,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50, // Give the button area a fixed height to prevent layout shifts
                  child: tideState.phase == TidePhase.creatureSpawned &&
                          tideState.spawnedCreature != null
                      ? ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                          onPressed: () {
                            final creatureToCatch = tideState.spawnedCreature;
                            if (creatureToCatch == null) return;

                            tideController.beginCatch();

                            Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => CatchScreen(
                                              targetCreature: creatureToCatch,
                                              isTransformed: tideState.isSpawnedCreatureTransformed,
                                            )))
                                .then((_) => tideController.resetTide());
                          },
                          child: Text('Catch ${tideState.spawnedCreature!.name}!',
                              style: Theme.of(context).textTheme.titleLarge),
                        )
                      : const Text('The tide is rising...'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildMainContent(context, tideState),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    TideState tideState,
  ) {
    if (tideState.phase == TidePhase.creatureSpawned && tideState.spawnedCreature != null) {
      return _buildSpawnedCreatureDisplay(context, tideState.spawnedCreature!, tideState.isSpawnedCreatureTransformed);
    } else {
      // When no creature is spawned, show a placeholder or instructions.
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Waiting for a creature to appear...',
            style: TextStyle(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
  }

  Widget _buildSpawnedCreatureDisplay(BuildContext context, Creature creature, bool isTransformed) {
    final transformedColor = creature.transformedColor;
    return Container(
      decoration: isTransformed && transformedColor != null
          ? BoxDecoration(
              color: _getColorForRarity(creature.rarity).withOpacity(0.5),
              boxShadow: [
                BoxShadow(
                  color: transformedColor.withOpacity(0.8),
                  blurRadius: 15.0,
                  spreadRadius: 5.0,
                ),
              ],
            )
          : BoxDecoration(
              color: _getColorForRarity(creature.rarity).withOpacity(0.5),
            ),
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            creature.name,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Rarity: ${creature.rarity.name[0].toUpperCase()}${creature.rarity.name.substring(1)}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Color _getColorForRarity(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return Colors.grey.shade700;
      case Rarity.uncommon:
        return Colors.green;
      case Rarity.rare:
        return Colors.blue;
      case Rarity.legendary:
        return Colors.purple;
    }
  }
}