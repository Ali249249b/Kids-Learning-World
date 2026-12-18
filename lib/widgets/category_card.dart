import 'package:flutter/material.dart';

import '../models/learning_item.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';
import 'word_picture.dart';

/// A topic card on the home screen.
class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final LearningCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppStyle.radiusCard),
          border: Border.all(color: AppColors.border),
          boxShadow: AppStyle.softShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: category.color.withAlpha(122),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: _Cover(category: category),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              category.english,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                height: 1.15,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              category.urdu,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.label,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.category});

  final LearningCategory category;

  @override
  Widget build(BuildContext context) {
    final cover = category.cover;
    if (cover == null) {
      return Center(
        child: FittedBox(
          child: Text(
            category.badge,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppColors.word,
            ),
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        picturePath(cover, 1),
        width: 70,
        height: 70,
        cacheWidth: 220,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => Center(
          child: Text(category.badge, style: const TextStyle(fontSize: 30)),
        ),
      ),
    );
  }
}
