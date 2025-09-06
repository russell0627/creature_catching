import 'package:creature_catching/creature.dart';
import 'package:creature_catching/creature_data.dart';
import 'package:creature_catching/game_controller.dart';
import 'package:creature_catching/game_state.dart';
import 'package:creature_catching/models/swipe_direction.dart';
import 'package:creature_catching/models/trait.dart';
import 'package:creature_catching/widgets/swipe_area.dart';
import 'package:creature_catching/providers/collection_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CatchScreen extends ConsumerStatefulWidget {
  const CatchScreen({
    super.key,
    required this.targetCreature,
    this.isTransformed = false,
  });

  final Creature targetCreature;
  final bool isTransformed;

  @override
  ConsumerState<CatchScreen> createState() => _CatchScreenState();
}

class _CatchScreenState extends ConsumerState<CatchScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame, tell the controller to get ready with the specific creature.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameControllerProvider.notifier).startCatchAttempt(
            creature: widget.targetCreature,
            isTransformed: widget.isTransformed,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameControllerProvider);
    final gameController = ref.read(gameControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catch a Creature'),
      ),
      body: _buildContent(gameState, gameController),
    );
  }

  Widget _buildResultContent(BuildContext context, GameState gameState) {
    final appraisedCreature = gameState.appraisedCreature;

    if (appraisedCreature == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Failed to catch!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          const SizedBox(height: 20),
          Text(
            'Accuracy: ${((gameState.accuracy ?? 0) * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      );
    }

    final creature = creatures[appraisedCreature.creatureId]!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Caught a ${creature.name}!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: _getColorForRarity(creature.rarity),
              ),
          textAlign: TextAlign.center,
        ),
        if (appraisedCreature.isTransformed) ...[
          const SizedBox(height: 8),
          Text(
            'TRANSFORMED!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: creature.transformedColor ?? Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 8.0,
                      color: (creature.transformedColor ?? Colors.cyanAccent).withOpacity(0.8),
                    ),
                  ],
                ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          // Capitalize the first letter for display
          'Rarity: ${creature.rarity.name[0].toUpperCase()}${creature.rarity.name.substring(1)}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _getColorForRarity(creature.rarity),
              ),
        ),
        const SizedBox(height: 20),
        Text(
          'Speed: ${gameState.speed?.toStringAsFixed(0) ?? 'N/A'} px/s',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 10),
        Text(
          'Accuracy: ${((gameState.accuracy ?? 0) * 100).toStringAsFixed(1)}%',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 20),
        Text(
          'Mythic Potency: ${appraisedCreature.mythicPotency}',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.amber),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _buildStarRating(appraisedCreature.mythicPotency),
        ),
        if (appraisedCreature.trait != null) ...[
          const SizedBox(height: 20),
          Card(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Text(
                    appraisedCreature.trait!.displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appraisedCreature.trait!.description,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildContent(GameState gameState, GameController gameController) {
    switch (gameState.gamePhase) {
      case GamePhase.idle:
        return const Center(child: CircularProgressIndicator());
      case GamePhase.ready:
        return Column(
          children: [
            Expanded(
              flex: 1,
              child: _buildTargetDisplay(gameState),
            ),
            Expanded(
              flex: 1,
              child: _buildSwipeArea(gameState),
            ),
          ],
        );
      case GamePhase.result:
        return _buildResultScreen(gameState, gameController);
    }
  }

  Widget _buildTargetDisplay(
    GameState gameState,
  ) {
    final creature = gameState.targetCreature;
    final requiredSwipes = gameState.requiredSwipes;
    final currentSwipeIndex = gameState.currentSwipeIndex;

    if (creature == null || requiredSwipes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final Color iconColor;
    if (gameState.isTargetTransformed && creature.transformedColor != null) {
      iconColor = creature.transformedColor!;
    } else {
      iconColor = Theme.of(context).colorScheme.primary;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'A wild ${creature.name} appears!',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            // Capitalize the first letter for display
            'Rarity: ${creature.rarity.name[0].toUpperCase()}${creature.rarity.name.substring(1)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: _getColorForRarity(creature.rarity),
                ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(requiredSwipes.length, (index) {
              final direction = requiredSwipes[index];
              final isCurrent = index == currentSwipeIndex;
              final isDone = index < currentSwipeIndex;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Icon(
                  _getIconForDirection(direction),
                  size: isCurrent ? 32 : 24,
                  color: isDone ? Colors.green : (isCurrent ? iconColor : Colors.grey),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeArea(GameState gameState) {
    final requiredDirection = gameState.requiredSwipes.isNotEmpty && gameState.currentSwipeIndex < gameState.requiredSwipes.length
        ? gameState.requiredSwipes[gameState.currentSwipeIndex]
        : SwipeDirection.invalid;

    return SwipeArea(
      displayIcon: _getIconForDirection(requiredDirection),
      displayText: _getTextForDirection(requiredDirection),
      onSwipe: ({
        required SwipeDirection direction,
        required Offset startPosition,
        required Offset endPosition,
        required Duration duration,
      }) {
        // Only process swipe if the game is ready
        final currentPhase = ref.read(gameControllerProvider).gamePhase;
        if (currentPhase != GamePhase.ready) return;

        final screenWidth = MediaQuery.of(context).size.width;
        ref.read(gameControllerProvider.notifier).processSwipe(
              direction: direction,
              startPosition: startPosition,
              endPosition: endPosition,
              duration: duration,
              screenWidth: screenWidth,
            );
      },
    );
  }

  Widget _buildResultScreen(GameState gameState, GameController gameController) {
    final didCatch = gameState.appraisedCreature != null;

    // The result screen can have a lot of content (traits, stats, etc.),
    // which can cause a layout overflow on smaller screens. Wrapping the
    // content in a SingleChildScrollView makes it scrollable and prevents errors.
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: _buildResultContent(context, gameState),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (didCatch) {
                  // Add the caught creature to the collection
                  ref.read(collectionProvider.notifier).addCreature(gameState.appraisedCreature!);
                  // On success, pop the screen to return to the main tide loop.
                  Navigator.of(context).pop();
                } else {
                  // On failure, allow the player to try catching the same creature again.
                  gameController.startCatchAttempt(creature: widget.targetCreature, isTransformed: widget.isTransformed);
                }
              },
              child: Text(didCatch ? 'Continue' : 'Try Again'),
            ),
            const SizedBox(height: 24), // Add padding at the bottom
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStarRating(int potency) {
    int stars = 0;
    if (potency >= 90) {
      stars = 3;
    } else if (potency >= 50) {
      stars = 2;
    } else if (potency > 0) {
      stars = 1;
    }

    return List.generate(3, (index) {
      return Icon(
        index < stars ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 30,
      );
    });
  }

  IconData _getIconForDirection(SwipeDirection direction) {
    switch (direction) {
      case SwipeDirection.up:
        return Icons.arrow_upward;
      case SwipeDirection.down:
        return Icons.arrow_downward;
      case SwipeDirection.left:
        return Icons.arrow_back;
      case SwipeDirection.right:
        return Icons.arrow_forward;
      case SwipeDirection.invalid:
        return Icons.help_outline;
    }
  }

  String _getTextForDirection(SwipeDirection direction) {
    if (direction == SwipeDirection.invalid) return '...';
    // Capitalize the first letter of the direction name (e.g., "up" -> "Up")
    final directionText = direction.name[0].toUpperCase() + direction.name.substring(1);
    return 'Swipe $directionText!';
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