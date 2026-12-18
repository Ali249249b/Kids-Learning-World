import 'package:flutter/material.dart';

/// One word the child can learn: a picture, its English name and its Urdu
/// name.
class LearningItem {
  const LearningItem(this.image, this.english, this.urdu, [this.photos = 3]);

  /// Picture name in `assets/images`, or the number to count for numbers.
  final String image;

  /// English name. Empty in the Urdu alphabet.
  final String english;

  /// Urdu name.
  final String urdu;

  /// How many pictures exist for this word (`<image>_1.jpg` ...).
  final int photos;

  /// True when the item is a number that is shown by counting pictures.
  bool get isNumber => int.tryParse(image) != null;
}

/// A topic on the home screen, such as "Pet Animals".
class LearningCategory {
  const LearningCategory({
    required this.badge,
    required this.english,
    required this.urdu,
    required this.color,
    required this.items,
    this.cover,
  });

  /// Short text shown on the card when there is no [cover] picture.
  final String badge;
  final String english;
  final String urdu;
  final Color color;
  final List<LearningItem> items;

  /// Picture name (in `assets/images`) shown on the home card.
  final String? cover;

  /// Alphabet topics show three words per letter on one tile.
  bool get isAlphabet => english.endsWith('Alphabet');

  /// The Urdu alphabet is laid out from right to left.
  bool get isUrdu => english == 'Urdu Alphabet';
}
