import 'package:creature_catching/creature_data.dart';
import 'package:creature_catching/models/trait.dart';
import 'package:flutter/foundation.dart';

@immutable
class CaughtCreature {
  final String instanceId;
  final CreatureId creatureId;
  final int mythicPotency; // 0-100
  final Trait? trait;
  final DateTime caughtDate;
  final bool isTransformed;

  const CaughtCreature({
    required this.instanceId,
    required this.creatureId,
    required this.mythicPotency,
    this.trait,
    required this.caughtDate,
    this.isTransformed = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaughtCreature &&
          runtimeType == other.runtimeType &&
          instanceId == other.instanceId;

  @override
  int get hashCode => instanceId.hashCode;
}