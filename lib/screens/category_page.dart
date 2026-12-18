import 'package:flutter/material.dart';

import '../models/learning_item.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/letter_dialog.dart';
import '../widgets/word_tile.dart';

/// The words of one topic in a grid.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.category});

  final LearningCategory category;

  @override
  Widget build(BuildContext context) {
    final isAlphabet = category.isAlphabet;
    return Scaffold(
      appBar: AppBar(title: Text(category.english)),
      // The Urdu alphabet starts from the right.
      body: Directionality(
        textDirection: category.isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
                child: Text(
                  category.urdu,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                10,
                10,
                10,
                16 + MediaQuery.of(context).padding.bottom,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isAlphabet ? 3 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: isAlphabet ? 1 : 0.74,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => FadeSlideIn(
                    index: index,
                    child: isAlphabet
                        // Three words belong to each letter.
                        ? LetterTile(
                            words: category.items
                                .sublist(index * 3, index * 3 + 3),
                            color: AppColors
                                .letterTiles[index % AppColors.letterTiles.length],
                          )
                        : WordTile(
                            item: category.items[index],
                            color: category.color,
                            pool: category.items,
                          ),
                  ),
                  childCount: isAlphabet
                      ? category.items.length ~/ 3
                      : category.items.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
