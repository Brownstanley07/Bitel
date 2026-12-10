import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

typedef ShimmerChildBuilder = Widget Function(BuildContext context);

class ShimmerWidget extends StatelessWidget {
  final ShimmerChildBuilder builder;
  final bool isLoading;
  final double height;
  final double? width;
  final double borderRadius;

  const ShimmerWidget({
    Key? key,
    required this.builder,
    required this.isLoading,
    this.height = 50.0,
    this.width,
    this.borderRadius = 8.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[600]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      );
    } else {
      return builder(context);
    }
  }
}
