import '../models/learning_item.dart';

/// What the child has done so far in this session.
///
/// Kept in memory only; it starts fresh each time the app opens.
abstract final class LearningProgress {
  /// Different words opened since the last quiz.
  static final Set<LearningItem> openedWords = {};

  /// Letter -> index (0..2) of the last word shown for it.
  static final Map<String, int> lastWord = {};

  /// Letter -> indexes of the words seen in this round.
  static final Map<String, Set<int>> seenWords = {};

  /// Letters whose three words were all seen (they get a star).
  static final Set<String> finishedLetters = {};
}
