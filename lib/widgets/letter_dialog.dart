import 'dart:async';

import 'package:flutter/material.dart';

import '../data/categories.dart';
import '../models/learning_item.dart';
import '../screens/trace_page.dart';
import '../services/audio_service.dart';
import '../services/progress.dart';
import '../theme/app_theme.dart';
import 'animated_picture.dart';
import 'app_dialog.dart';
import 'quiz_dialog.dart';
import 'word_picture.dart';

/// The letter a word belongs to.
String letterOf(LearningItem item) {
  if (item.english.isNotEmpty) return item.english[0];
  final words = item.urdu.split(' ');
  // "گھوڑا میں ڑ" ends with its letter, "ا سے اونٹ" starts with it.
  return item.urdu.contains(' میں ') ? words.last : words.first;
}

/// A colored tile for one letter. Tapping it opens the letter's three words.
class LetterTile extends StatefulWidget {
  const LetterTile({super.key, required this.words, required this.color});

  final List<LearningItem> words;
  final Color color;

  @override
  State<LetterTile> createState() => _LetterTileState();
}

class _LetterTileState extends State<LetterTile> {
  Future<void> open() async {
    await showPopDialog<void>(context, (_) => LetterBox(words: widget.words));
    await stopAudio();
    // Shows the star if all three words were seen.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.words.first;
    final letter = letterOf(first);
    final english = first.english.isNotEmpty;
    final finished = LearningProgress.finishedLetters.contains(letter);
    return Material(
      color: widget.color,
      elevation: 4,
      shadowColor: widget.color.withAlpha(120),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FittedBox(
                  child: Text(
                    english ? '$letter ${letter.toLowerCase()}' : letter,
                    textDirection:
                        english ? TextDirection.ltr : TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: AnimatedScale(
                scale: finished ? 1 : 0,
                duration: AppStyle.medium,
                curve: Curves.elasticOut,
                child: const Icon(Icons.star, color: AppColors.star, size: 26),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Each tap shows the next of the three words of a letter.
class LetterBox extends StatefulWidget {
  const LetterBox({super.key, required this.words});

  final List<LearningItem> words;

  @override
  State<LetterBox> createState() => _LetterBoxState();
}

class _LetterBoxState extends State<LetterBox> {
  late final String letter = letterOf(widget.words.first);
  late int index;

  @override
  void initState() {
    super.initState();
    index = ((LearningProgress.lastWord[letter] ?? -1) + 1) %
        widget.words.length;
    show();
  }

  Future<void> show() async {
    final seen = LearningProgress.seenWords.putIfAbsent(letter, () => <int>{});
    LearningProgress.lastWord[letter] = index;
    seen.add(index);
    if (seen.length == widget.words.length) {
      LearningProgress.finishedLetters.add(letter);
    }
    await playSequence(wordParts(widget.words[index]));
  }

  void write() {
    unawaited(stopAudio());
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TracePage(
          letter: letter,
          english: widget.words.first.english.isNotEmpty,
        ),
      ),
    );
  }

  void quiz() {
    // Choices come from the whole alphabet of this page.
    final first = widget.words.first;
    final pool = categories
        .firstWhere(
          (c) => c.items.contains(first),
          orElse: () => LearningCategory(
            badge: '',
            english: '',
            urdu: '',
            color: Colors.white,
            items: widget.words,
          ),
        )
        .items;
    showQuiz(context, widget.words[index], pool);
  }

  void next() {
    setState(() => index = (index + 1) % widget.words.length);
    show();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.words[index];
    return AppDialog(
      children: [
        AnimatedPicture(
          child: GestureDetector(
          onTap: next,
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppStyle.radiusPicture),
              child: AnimatedSwitcher(
                duration: AppStyle.medium,
                layoutBuilder: fillSwitcherLayout,
                child: WordPicture(
                  key: ValueKey(index),
                  item: item,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        ),
        const SizedBox(height: 10),
        if (item.english.isNotEmpty)
          Text(
            item.english,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppColors.word,
            ),
          ),
        Text(
          item.english.isEmpty ? item.urdu : item.urdu.split(' - ').last,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: AppColors.word,
          ),
        ),
        _Dots(count: widget.words.length, active: index),
        const SizedBox(height: 6),
        Row(
          children: [
            IconButton.filledTonal(
              iconSize: 34,
              tooltip: 'Listen',
              onPressed: () => playSequence(wordParts(item)),
              icon: const Icon(Icons.volume_up),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: next,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.success,
                  minimumSize: const Size.fromHeight(56),
                ),
                child: const Text(
                  'Next | اگلی تصویر',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: write,
                icon: const Icon(Icons.edit),
                label: const Text('لکھیں', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: quiz,
                icon: const Icon(Icons.quiz),
                label: const Text('کوئز', style: TextStyle(fontSize: 22)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Small dots showing which of the words is on screen.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: AppStyle.fast,
            margin: const EdgeInsets.all(4),
            width: i == active ? 28 : 16,
            height: 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: i == active ? AppColors.accent : Colors.black12,
            ),
          ),
      ],
    );
  }
}
