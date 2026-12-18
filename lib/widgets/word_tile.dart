import 'package:flutter/material.dart';

import '../models/learning_item.dart';
import 'pressable.dart';
import 'word_dialog.dart';
import 'word_picture.dart';

/// A picture card with the word under it. Tapping speaks the word.
class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.item,
    required this.color,
    required this.pool,
  });

  final LearningItem item;
  final Color color;
  final List<LearningItem> pool;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => showWordBox(context, item, pool),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black12, width: 1.5),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: WordPicture(item: item),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 58,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    if (item.english.isNotEmpty)
                      Text(
                        item.english,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    Text(
                      item.urdu,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: item.english.isEmpty ? 24 : 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
