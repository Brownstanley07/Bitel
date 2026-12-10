import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../base/utils/basic_import.dart'; // For Dimensions, Sizes, TextWidget, etc.

class CountdownWidget extends StatefulWidget {
  /// The target date and time for the countdown to reach.
  final DateTime targetDate;

  const CountdownWidget({
    Key? key,
    required this.targetDate,
  }) : super(key: key);

  @override
  State<CountdownWidget> createState() => _CountdownWidgetState();
}

class _CountdownWidgetState extends State<CountdownWidget> {
  Timer? _timer;
  late Duration _remainingDuration;

  // --- State Management ---

  @override
  void initState() {
    super.initState();
    // Initialize the duration and start the timer.
    _updateCountdown();
    _timer =
        Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void dispose() {
    // It is absolutely crucial to cancel the timer in dispose()
    // to prevent memory leaks when the widget is removed.
    _timer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    // This is the core logic to calculate the remaining time.
    final now = DateTime.now();
    final difference = widget.targetDate.difference(now);

    // Use setState() to trigger a rebuild of the widget with the new duration.
    setState(() {
      if (difference.isNegative) {
        _remainingDuration = Duration.zero;
        _timer?.cancel(); // Stop the timer if the countdown is over.
      } else {
        _remainingDuration = difference;
      }
    });
  }

  // --- UI Build Method ---

  @override
  Widget build(BuildContext context) {
    // Helper function to format the duration components into two-digit strings.
    String formatComponent(int value) => value.toString().padLeft(2, '0');

    final days = formatComponent(_remainingDuration.inDays);
    final hours = formatComponent(_remainingDuration.inHours % 24);
    final minutes = formatComponent(_remainingDuration.inMinutes % 60);
    final seconds = formatComponent(_remainingDuration.inSeconds % 60);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTimeCard(label: 'Days', value: days),
        _buildSeparator(),
        _buildTimeCard(label: 'Hours', value: hours),
        _buildSeparator(),
        _buildTimeCard(label: 'Minutes', value: minutes),
        _buildSeparator(),
        _buildTimeCard(label: 'Seconds', value: seconds),
      ],
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildTimeCard({required String label, required String value}) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.widthSize,
            vertical: Dimensions.heightSize,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Dimensions.radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextWidget(
            value,
            fontSize: Dimensions.titleLarge * 0.9,
            fontWeight: FontWeight.w400,
            color: CustomColor.primary,
          ),
        ),
        Sizes.height.v10,
        TextWidget(
          label,
          typographyStyle: TypographyStyle.labelSmall,
          color: Colors.grey.shade600,
        ),
      ],
    );
  }

  Widget _buildSeparator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.widthSize * 0.8)
          .copyWith(bottom: 25.h),
      child: TextWidget(
        ':',
        typographyStyle: TypographyStyle.headlineMedium,
        fontWeight: FontWeight.w500,
        color: CustomColor.primary,
      ),
    );
  }
}
