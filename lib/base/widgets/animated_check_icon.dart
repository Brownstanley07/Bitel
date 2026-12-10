import 'package:flutter/material.dart';

import '../utils/dimensions.dart';

class AnimatedCheckIcon extends StatefulWidget {
  const AnimatedCheckIcon({super.key});

  @override
  State<AnimatedCheckIcon> createState() => _AnimatedCheckIconState();
}

class _AnimatedCheckIconState extends State<AnimatedCheckIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.all(
          Dimensions.paddingSize * 0.06,
        ),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.green,
        ),
        child: Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: Dimensions.iconSizeDefault * 0.8,
        ),
      ),
    );
  }
}
