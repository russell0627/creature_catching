import 'package:creature_catching/models/caught_creature.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'collection_provider.g.dart';

@Riverpod(keepAlive: true)
class Collection extends _$Collection {
  @override
  List<CaughtCreature> build() {
    return []; // Start with an empty collection
  }

  void addCreature(CaughtCreature creature) {
    state = [...state, creature];
  }
}