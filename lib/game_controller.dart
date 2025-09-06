import 'dart:math';

import 'package:creature_catching/creature.dart';
import 'package:creature_catching/creature_data.dart';
import 'package:creature_catching/game_state.dart';
import 'package:creature_catching/models/caught_creature.dart';
import 'package:creature_catching/models/swipe_direction.dart';
import 'package:creature_catching/models/trait.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'game_controller.g.dart';

@riverpod
class GameController extends _$GameController {
  @override
  GameState build() {
    // This is where you would initialize your state,
    return const GameState();
  }

  void startCatchAttempt({Creature? creature, bool isTransformed = false}) {
    // If a specific creature is provided, use it. Otherwise, select a random one for testing/other modes.
    final target = creature ?? _selectRandomTarget();
    final requiredSwipes = _generateSwipeSequence(target.rarity);
    state = GameState(
      gamePhase: GamePhase.ready,
      targetCreature: target,
      isTargetTransformed: isTransformed,
      requiredSwipes: requiredSwipes,
      currentSwipeIndex: 0,
      individualAccuracies: [],
    );
  }

  void processSwipe({
    required SwipeDirection direction,
    required Offset startPosition,
    required Offset endPosition,
    required Duration duration,
    required double screenWidth,
  }) {
    // 1. Check for correct swipe direction against the required sequence.
    final requiredDirection = state.requiredSwipes[state.currentSwipeIndex];
    if (direction != requiredDirection) {
      // Wrong direction, fail the attempt.
      state = state.copyWith(
        gamePhase: GamePhase.result,
        appraisedCreature: null,
        speed: 0,
        accuracy: 0,
      );
      return;
    }

    // 2. Calculate Speed (in pixels per second)
    final distance = (endPosition - startPosition).distance;
    final speed = distance / (duration.inMilliseconds / 1000.0);

    // 3. Calculate Accuracy (based on vertical straightness and speed)
    // A perfectly vertical swipe has a horizontal deviation (dx) of 0.
    final horizontalDeviation = (endPosition.dx - startPosition.dx).abs();

    // Harsher accuracy: The penalty for horizontal movement is now greater.
    // Accuracy will be 0 if the swipe deviates by just one-third of the screen width.
    var accuracy = max(0.0, 1.0 - (horizontalDeviation / (screenWidth / 3)));

    // Speed check: If the swipe is too slow, it's a failure regardless of how straight it was.
    const double minSpeedThreshold = 750.0;
    if (speed < minSpeedThreshold) {
      accuracy = 0;
    }

    // 4. Check if accuracy is sufficient for this swipe
    final requiredAccuracy = _getRequiredAccuracy(state.targetCreature!.rarity);
    if (accuracy < requiredAccuracy) {
      // Not accurate enough, fail the attempt.
      state = state.copyWith(
        gamePhase: GamePhase.result,
        appraisedCreature: null,
        accuracy: accuracy, // show the failing accuracy
        speed: speed,
      );
      return;
    }

    // 5. Current swipe is good. Record it and advance.
    final newAccuracies = [...state.individualAccuracies, accuracy];
    final nextIndex = state.currentSwipeIndex + 1;

    if (nextIndex >= state.requiredSwipes.length) {
      // 6a. All swipes complete! Success!
      final avgAccuracy = newAccuracies.isNotEmpty ? newAccuracies.reduce((a, b) => a + b) / newAccuracies.length : 0.0;
      final appraisedCreature = _appraiseCreature(state.targetCreature!, state.isTargetTransformed);
      state = state.copyWith(
        gamePhase: GamePhase.result,
        appraisedCreature: appraisedCreature,
        accuracy: avgAccuracy,
        speed: speed, // last speed is fine
        currentSwipeIndex: nextIndex,
        individualAccuracies: newAccuracies,
      );
    } else {
      // 6b. More swipes to go. Update state for next swipe.
      state = state.copyWith(
        currentSwipeIndex: nextIndex,
        individualAccuracies: newAccuracies,
      );
    }
  }

  double _getRequiredAccuracy(Rarity rarity) {
    // Define accuracy thresholds based on rarity
    final double requiredAccuracy;
    switch (rarity) {
      case Rarity.common:
        requiredAccuracy = 0.50;
        break;
      case Rarity.uncommon:
        requiredAccuracy = 0.70;
        break;
      case Rarity.rare:
        requiredAccuracy = 0.85;
        break;
      case Rarity.legendary:
        requiredAccuracy = 0.95;
        break;
    }
    return requiredAccuracy;
  }

  Creature _selectRandomTarget() {
    final allCreatures = creatures.values.toList();
    return allCreatures[Random().nextInt(allCreatures.length)];
  }

  CaughtCreature _appraiseCreature(Creature creature, bool isTransformed) {
    final random = Random();
    // Generate Mythic Potency (0-100)
    final mythicPotency = random.nextInt(101);

    // Generate Trait (e.g., 5% chance of getting any trait)
    Trait? trait;
    if (random.nextDouble() < 0.05) {
      final allTraits = Trait.values;
      trait = allTraits[random.nextInt(allTraits.length)];
    }

    return CaughtCreature(
      instanceId: const Uuid().v4(),
      creatureId: creature.id,
      mythicPotency: mythicPotency,
      trait: trait,
      caughtDate: DateTime.now(),
      isTransformed: isTransformed,
    );
  }

  List<SwipeDirection> _generateSwipeSequence(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return [SwipeDirection.up];
      case Rarity.uncommon:
        return [SwipeDirection.up, SwipeDirection.down];
      case Rarity.rare:
        return [SwipeDirection.up, SwipeDirection.down, SwipeDirection.left];
      case Rarity.legendary:
        return [SwipeDirection.up, SwipeDirection.down, SwipeDirection.left, SwipeDirection.right];
    }
  }
}