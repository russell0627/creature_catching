enum Trait {
  swiftCaster,
  fragmentHoarder,
  convergenceSeeker,
}

extension TraitExtension on Trait {
  String get displayName {
    switch (this) {
      case Trait.swiftCaster:
        return 'Swift Caster';
      case Trait.fragmentHoarder:
        return 'Fragment Hoarder';
      case Trait.convergenceSeeker:
        return 'Convergence Seeker';
    }
  }

  String get description {
    switch (this) {
      case Trait.swiftCaster:
        return 'Slightly increases the catch window for future attempts.';
      case Trait.fragmentHoarder:
        return 'Doubles Mythic Fragment drops.';
      case Trait.convergenceSeeker:
        return 'Slightly increases the chance of a rare convergence.';
    }
  }
}