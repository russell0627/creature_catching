import 'package:creature_catching/creature.dart';
import 'package:flutter/foundation.dart';

enum TidePhase {
  rising,
  creatureSpawned,
}

@immutable
class TideState {
  final TidePhase phase;
  final double tideLevel; // 0.0 to 1.0
  final Creature? spawnedCreature;
  final bool isSpawnedCreatureTransformed;

  const TideState({
    this.phase = TidePhase.rising,
    this.tideLevel = 0.0,
    this.spawnedCreature,
    this.isSpawnedCreatureTransformed = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TideState &&
          runtimeType == other.runtimeType &&
          phase == other.phase &&
          tideLevel == other.tideLevel &&
          spawnedCreature == other.spawnedCreature &&
          isSpawnedCreatureTransformed == other.isSpawnedCreatureTransformed;

  @override
  int get hashCode => phase.hashCode ^ tideLevel.hashCode ^ spawnedCreature.hashCode ^ isSpawnedCreatureTransformed.hashCode;
}