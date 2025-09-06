import 'package:flutter/material.dart';

enum Rarity {
  common,
  uncommon,
  rare,
  legendary,
}

class Creature {
  final String id;
  final String name;
  final Rarity rarity;
  final Color? transformedColor;

  const Creature({
    required this.id,
    required this.name,
    required this.rarity,
    this.transformedColor,
  });

  Creature copyWith({
    String? id,
    String? name,
    Rarity? rarity,
    Color? transformedColor,
  }) {
    return Creature(
      id: id ?? this.id,
      name: name ?? this.name,
      rarity: rarity ?? this.rarity,
      transformedColor: transformedColor ?? this.transformedColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Creature && runtimeType == other.runtimeType && id == other.id && name == other.name && rarity == other.rarity && transformedColor == other.transformedColor;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ rarity.hashCode ^ transformedColor.hashCode;
}