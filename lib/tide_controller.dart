import 'dart:async';
import 'dart:math';

import 'package:creature_catching/creature.dart';
import 'package:creature_catching/creature_data.dart';
import 'package:creature_catching/tide_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tide_controller.g.dart';

@Riverpod(keepAlive: true)
class TideController extends _$TideController {
  Timer? _tideTimer;
  Timer? _catchWindowTimer;

  // --- Configuration ---
  // The full cycle duration.
  static const _tideCycleDuration = Duration(seconds: 30);
  // How often the tide level updates.
  static const _tickInterval = Duration(seconds: 1);
  // The duration the player has to start a catch.
  static const _catchWindowDuration = Duration(seconds: 10);
  // Tide levels (0.0 to 1.0) where a spawn roll will occur.
  static const _markers = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0];
  // --- End Configuration ---

  static final _totalTicks = _tideCycleDuration.inSeconds / _tickInterval.inSeconds;
  static final _tideIncrementPerTick = 1.0 / _totalTicks;

  @override
  TideState build() {
    // When the provider is first created, start the tide.
    _startTideCycle();

    // Ensure timers are cancelled when the provider is disposed.
    ref.onDispose(() {
      _tideTimer?.cancel();
      _catchWindowTimer?.cancel();
    });

    return const TideState();
  }

  void _startTideCycle() {
    _tideTimer?.cancel();
    state = const TideState(); // Reset to initial state

    _tideTimer = Timer.periodic(_tickInterval, (_) {
      final newTideLevel = state.tideLevel + _tideIncrementPerTick;

      if (newTideLevel >= 1.0) {
        _performRoll(1.0);
        // If the roll failed, the phase is still 'rising', so we reset.
        if (state.phase == TidePhase.rising) {
          _startTideCycle();
        }
      } else {
        final previousTide = state.tideLevel;
        state = TideState(tideLevel: newTideLevel, phase: TidePhase.rising);

        for (final marker in _markers) {
          if (previousTide < marker && newTideLevel >= marker) {
            _performRoll(newTideLevel);
            // If roll is successful, it will change state and cancel the timer.
            if (state.phase == TidePhase.creatureSpawned) break;
          }
        }
      }
    });
  }

  void _performRoll(double currentTide) {
    // The chance of a spawn is proportional to the tide level.
    // High base chance to encourage frequent spawns, up to 75% at max tide.
    final chance = 0.25 + (currentTide * 0.5);
    if (Random().nextDouble() < chance) {
      _spawnCreature(currentTide);
    }
  }

  void _spawnCreature(double tideLevel) {
    _tideTimer?.cancel(); // Stop the tide from rising

    // Determine rarity based on tide level
    // Heavily biased towards common, with tide level giving a CHANCE at higher rarities.
    final Rarity rarity;
    final roll = Random().nextDouble();

    if (tideLevel > 0.95 && roll > 0.9) { // 10% chance at legendary if tide > 95%
      rarity = Rarity.legendary;
    } else if (tideLevel > 0.8 && roll > 0.7) { // 30% chance at rare if tide > 80%
      rarity = Rarity.rare;
    } else if (tideLevel > 0.6 && roll > 0.5) { // 50% chance at uncommon if tide > 60%
      rarity = Rarity.uncommon;
    } else {
      rarity = Rarity.common; // Default to common
    }

    final potentialSpawns = creatures.values.where((c) => c.rarity == rarity).toList();
    if (potentialSpawns.isEmpty) {
      _startTideCycle(); // Failsafe
      return;
    }
    final spawnedCreature = potentialSpawns[Random().nextInt(potentialSpawns.length)];

    // Determine if the creature is Transformed (e.g., 2% chance)
    final isTransformed = Random().nextDouble() < 0.02;

    state = TideState(
        tideLevel: state.tideLevel,
        phase: TidePhase.creatureSpawned,
        spawnedCreature: spawnedCreature,
        isSpawnedCreatureTransformed: isTransformed);

    // Start the catch window timer
    _catchWindowTimer = Timer(_catchWindowDuration, creatureEscaped);
  }

  void creatureEscaped() {
    _catchWindowTimer?.cancel();
    _startTideCycle();
  }

  void beginCatch() {
    _catchWindowTimer?.cancel();
  }

  void resetTide() {
    _startTideCycle();
  }
}