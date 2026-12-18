import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Makes a picture feel alive: it floats gently all the time and jumps
/// with a little wiggle when the child touches it.
///
/// It only listens to touches, so it never blocks taps on its child.
class AnimatedPicture extends StatefulWidget {
  const AnimatedPicture({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedPicture> createState() => _AnimatedPictureState();
}

class _AnimatedPictureState extends State<AnimatedPicture>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void dispose() {
    _float.dispose();
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _jump.forward(from: 0),
      child: AnimatedBuilder(
        animation: Listenable.merge([_float, _jump]),
        child: widget.child,
        builder: (context, child) {
          final f = Curves.easeInOut.transform(_float.value);
          final j = _jump.value;
          final hop = math.sin(math.pi * j);
          final wiggle = math.sin(math.pi * 4 * j) * (1 - j);
          return Transform.translate(
            offset: Offset(0, -5 * f - 22 * hop),
            child: Transform.rotate(
              angle: 0.018 * (f - 0.5) + 0.05 * wiggle,
              child: Transform.scale(
                scale: 1 + 0.015 * f + 0.07 * hop,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
