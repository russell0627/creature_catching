import 'package:creature_catching/creature.dart';
import 'package:creature_catching/models/caught_creature.dart';
import 'package:creature_catching/models/swipe_direction.dart';
import 'package:flutter/foundation.dart';

enum GamePhase {
  idle,
  ready,
  result,
}

@immutable
class GameState {
  final GamePhase gamePhase;
  final double? speed;
  final double? accuracy;
  final Creature? targetCreature;
  final CaughtCreature? appraisedCreature;
  final bool isTargetTransformed;

  // Multi-swipe state
  final List<SwipeDirection> requiredSwipes;
  final int currentSwipeIndex;
  final List<double> individualAccuracies;

  const GameState({
    this.gamePhase = GamePhase.idle,
    this.speed,
    this.accuracy,
    this.targetCreature,
    this.appraisedCreature,
    this.isTargetTransformed = false,
    this.requiredSwipes = const [],
    this.currentSwipeIndex = 0,
    this.individualAccuracies = const [],
  });

  GameState copyWith({
    GamePhase? gamePhase,
    double? speed,
    double? accuracy,
    Creature? targetCreature,
    CaughtCreature? appraisedCreature,
    bool? isTargetTransformed,
    List<SwipeDirection>? requiredSwipes,
    int? currentSwipeIndex,
    List<double>? individualAccuracies,
  }) {
    return GameState(
      gamePhase: gamePhase ?? this.gamePhase,
      speed: speed ?? this.speed,
      accuracy: accuracy ?? this.accuracy,
      targetCreature: targetCreature ?? this.targetCreature,
      appraisedCreature: appraisedCreature ?? this.appraisedCreature,
      isTargetTransformed: isTargetTransformed ?? this.isTargetTransformed,
      requiredSwipes: requiredSwipes ?? this.requiredSwipes,
      currentSwipeIndex: currentSwipeIndex ?? this.currentSwipeIndex,
      individualAccuracies: individualAccuracies ?? this.individualAccuracies,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameState &&
          runtimeType == other.runtimeType &&
          gamePhase == other.gamePhase &&
          speed == other.speed &&
          accuracy == other.accuracy &&
          targetCreature == other.targetCreature &&
          appraisedCreature == other.appraisedCreature &&
          isTargetTransformed == other.isTargetTransformed &&
          listEquals(requiredSwipes, other.requiredSwipes) &&
          currentSwipeIndex == other.currentSwipeIndex &&
          listEquals(individualAccuracies, other.individualAccuracies);

  @override
  int get hashCode => Object.hash(
        gamePhase,
        speed,
        accuracy,
        targetCreature,
        appraisedCreature,
        isTargetTransformed,
        requiredSwipes,
        currentSwipeIndex,
        individualAccuracies,
      );
}