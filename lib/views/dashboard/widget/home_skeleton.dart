import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton(
      {super.key, required this.width, required this.height, this.radius = 5});

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return block;
    return Shimmer.fromColors(
      baseColor: const Color(0xFF373737),
      highlightColor: const Color(0xFF515151),
      period: const Duration(milliseconds: 1550),
      child: block,
    );
  }
}

class HomeReveal extends StatefulWidget {
  const HomeReveal(
      {super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<HomeReveal> createState() => _HomeRevealState();
}

class _HomeRevealState extends State<HomeReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320));
  late final Animation<double> _opacity = _controller.drive(
      Tween<double>(begin: .78, end: 1)
          .chain(CurveTween(curve: Curves.easeOutCubic)));
  late final Animation<Offset> _position = _controller.drive(
      Tween<Offset>(begin: const Offset(0, .018), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic)));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
        _controller.value = 1;
        return;
      }
      if (widget.delay > Duration.zero)
        await Future<void>.delayed(widget.delay);
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _opacity,
        child: SlideTransition(
          position: _position,
          child: widget.child,
        ),
      );
}
