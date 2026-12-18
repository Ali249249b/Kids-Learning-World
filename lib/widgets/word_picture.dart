import 'package:flutter/material.dart';

import '../models/learning_item.dart';
import '../theme/app_theme.dart';

/// Every word has up to three pictures: `assets/images/<name>_1.jpg` ...
String picturePath(String name, int number) =>
    'assets/images/${name}_$number.jpg';

/// Numbers are shown by counting pictures of these objects.
const countingPictures = ['apple', 'orange', 'butterfly'];

/// The picture of a word. For numbers it shows the digit with that many
/// small pictures to count.
class WordPicture extends StatelessWidget {
  const WordPicture({
    super.key,
    required this.item,
    this.number = 1,
    this.fit = BoxFit.cover,
  });

  final LearningItem item;

  /// Which of the word's pictures to show (1 to 3).
  final int number;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final count = int.tryParse(item.image);
    if (count != null) return _Counting(count: count, number: number);

    return Image.asset(
      picturePath(item.image, number),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: 500,
      semanticLabel: item.english.isEmpty ? item.urdu : item.english,
      // A missing picture must never crash the screen.
      errorBuilder: (context, error, stack) => const _MissingPicture(),
    );
  }
}

class _Counting extends StatelessWidget {
  const _Counting({required this.count, required this.number});

  final int count;
  final int number;

  @override
  Widget build(BuildContext context) {
    final kind = countingPictures[(number - 1) % countingPictures.length];
    final size = count > 10 ? 26.0 : 36.0;
    return FittedBox(
      child: SizedBox(
        width: 200,
        height: 200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 70,
                height: 1.1,
                fontWeight: FontWeight.w900,
                color: AppColors.word,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 3,
              runSpacing: 3,
              children: List.generate(
                count,
                (_) => ClipOval(
                  child: Image.asset(
                    picturePath(kind, 1),
                    width: size,
                    height: size,
                    cacheWidth: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        SizedBox(width: size, height: size),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingPicture extends StatelessWidget {
  const _MissingPicture();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.tint,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 40,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

/// Layout for an [AnimatedSwitcher] whose pictures must fill the space
/// they are given (a plain switcher would shrink them to their own size).
Widget fillSwitcherLayout(Widget? current, List<Widget> previous) {
  return Stack(
    fit: StackFit.expand,
    children: [...previous, if (current != null) current],
  );
}
