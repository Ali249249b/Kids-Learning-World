import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The common frame of every pop-up: white, rounded, scrollable on small
/// screens, with a close button at the bottom.
class AppDialog extends StatelessWidget {
  const AppDialog({super.key, required this.children, this.showClose = true});

  final List<Widget> children;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusDialog),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...children,
              if (showClose)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close | بند کریں'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens [builder] with a soft "pop" instead of the plain fade.
Future<T?> showPopDialog<T>(BuildContext context, WidgetBuilder builder) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black54,
    transitionDuration: AppStyle.medium,
    pageBuilder: (context, _, __) => builder(context),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}
