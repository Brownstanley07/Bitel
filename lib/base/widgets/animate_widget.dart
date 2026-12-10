import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedSection extends StatelessWidget {
  final int delay;
  final Widget child;
  final Curve? fadeEffect;
  final Curve? moveEffect;

  const AnimatedSection({
    super.key,
    required this.delay,
    required this.child,
    this.fadeEffect,
    this.moveEffect,
  });

  @override
  Widget build(BuildContext context) {
    return Animate(
      delay: Duration(milliseconds: delay),
      effects: [
        FadeEffect(
            duration: Duration(milliseconds: 400),
            curve: fadeEffect ?? Curves.easeIn),
        MoveEffect(
          begin: Offset(20, 0),
          end: Offset(0, 0),
          duration: Duration(milliseconds: 400),
          curve: moveEffect ?? Curves.easeOut,
        ),
      ],
      child: child,
    );
  }
}
