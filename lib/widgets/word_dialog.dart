import 'package:flutter/material.dart';

import '../models/learning_item.dart';
import '../services/audio_service.dart';
import '../services/progress.dart';
import '../theme/app_theme.dart';
import 'animated_picture.dart';
import 'app_dialog.dart';
import 'quiz_dialog.dart';
import 'word_picture.dart';

/// Speaks the word and opens a large box with its pictures.
///
/// The quiz starts when the box of the third word is closed.
Future<void> showWordBox(
  BuildContext context,
  LearningItem item,
  List<LearningItem> pool,
) async {
  LearningProgress.openedWords.add(item);
  playSequence(wordParts(item));
  await showPopDialog<void>(context, (_) => WordBox(item: item));
  // Only words of this page are asked.
  final opened = LearningProgress.openedWords.where(pool.contains).toList();
  if (opened.length >= 3 && context.mounted) {
    LearningProgress.openedWords.clear();
    opened.shuffle();
    await showQuiz(context, opened.first, pool);
  }
}

class WordBox extends StatefulWidget {
  const WordBox({super.key, required this.item});

  final LearningItem item;

  @override
  State<WordBox> createState() => _WordBoxState();
}

class _WordBoxState extends State<WordBox> {
  int selected = 1;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return AppDialog(
      children: [
        AnimatedPicture(
          child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppStyle.radiusPicture),
            child: AnimatedSwitcher(
              duration: AppStyle.medium,
              layoutBuilder: fillSwitcherLayout,
              child: WordPicture(
                key: ValueKey(selected),
                item: item,
                number: selected,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        ),
        const SizedBox(height: 10),
        if (item.photos > 1)
          Row(
            children: [
              for (var n = 1; n <= item.photos; n++)
                Expanded(child: _thumbnail(n)),
            ],
          ),
        const SizedBox(height: 10),
        if (item.english.isNotEmpty)
          _SpeakButton(word: item.english, language: kEnglish),
        _SpeakButton(word: item.urdu, language: kUrdu),
      ],
    );
  }

  Widget _thumbnail(int n) {
    final isSelected = n == selected;
    return GestureDetector(
      onTap: () => setState(() => selected = n),
      child: AnimatedContainer(
        duration: AppStyle.fast,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: 80,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            width: 3,
            color: isSelected ? AppColors.selected : Colors.black12,
          ),
        ),
        child: WordPicture(item: widget.item, number: n),
      ),
    );
  }
}

/// A big button that reads its word aloud when tapped.
class _SpeakButton extends StatelessWidget {
  const _SpeakButton({required this.word, required this.language});

  final String word;
  final String language;

  @override
  Widget build(BuildContext context) {
    final isUrdu = language == kUrdu;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: AppColors.wordButton,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => speakWord(word, language),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.volume_up, size: 30, color: AppColors.word),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    word,
                    textAlign: TextAlign.center,
                    textDirection:
                        isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    style: TextStyle(
                      fontSize: isUrdu ? 34 : 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.word,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
