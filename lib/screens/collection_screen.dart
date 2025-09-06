import 'package:creature_catching/creature.dart';
import 'package:creature_catching/creature_data.dart';
import 'package:creature_catching/providers/collection_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caughtCreatures = ref.watch(collectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Creature Collection'),
      ),
      body: caughtCreatures.isEmpty
          ? const Center(
              child: Text(
                'No creatures caught yet!',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: caughtCreatures.length,
              itemBuilder: (context, index) {
                final caughtCreature = caughtCreatures[index];
                final creatureInfo = creatures[caughtCreature.creatureId]!;
                final isTransformed = caughtCreature.isTransformed;
                final transformedColor = creatureInfo.transformedColor;

                final card = Card(
                    clipBehavior: Clip.antiAlias,
                    color: _getColorForRarity(creatureInfo.rarity),
                    child: Tooltip(
                      message:
                          '${creatureInfo.name}\nMP: ${caughtCreature.mythicPotency}',
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              creatureInfo.name.substring(0, 2),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${caughtCreature.mythicPotency}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _buildStarRating(
                                  caughtCreature.mythicPotency),
                            ),
                          ],
                        ),
                      ),
                    ));

                if (isTransformed && transformedColor != null) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: transformedColor.withOpacity(0.9),
                          blurRadius: 8.0,
                          spreadRadius: 1.0,
                        ),
                      ],
                    ),
                    child: card,
                  );
                }
                return card;
              },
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
        size: 16,
      );
    });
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