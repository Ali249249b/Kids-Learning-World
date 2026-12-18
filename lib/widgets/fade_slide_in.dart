import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fades a child in while it slides up a little.
///
/// Give each item a growing [index] and they appear one after another.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    // Long lists should not wait for a late item.
    final delay = Duration(milliseconds: 45 * (index > 8 ? 8 : index));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppStyle.slow + delay,
      curve: Interval(
        delay.inMilliseconds / (AppStyle.slow + delay).inMilliseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 18),
          child: child,
        ),
      ),
    );
  }
}
