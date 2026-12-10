import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../utils/basic_import.dart';

extension SupperRoute on String {
  get toNamed => Get.toNamed(this);
  get offAllNamed => Get.offAllNamed(this);
  get offNamed => Get.offNamed(this);
}

extension SupperEdgeInsets on dynamic {
  // EdgeInsets
  get edgeHorizontal => EdgeInsets.symmetric(horizontal: this);
  get edgeVertical => EdgeInsets.symmetric(vertical: this);
  get edgeTop => EdgeInsets.only(top: this);
  get edgeBottom => EdgeInsets.only(bottom: this);
  get edgeLeft => EdgeInsets.only(left: this);
  get edgeRight => EdgeInsets.only(right: this);

  /// Radius
  get radiusEx => BorderRadius.circular(this);
  get radiusTopEx => BorderRadius.only(
        topLeft: Radius.circular(this),
        topRight: Radius.circular(this),
      );
}

String maskString(String input, int numCharsToMask) {
  if (input.length <= numCharsToMask) {
    return '*' * input.length;
  }

  String maskedPart = '';
  int count = 0;

  for (int i = 0; i < input.length; i++) {
    if (input[i] == ' ' || input[i] == '/') {
      maskedPart += input[i];
    } else if (count < numCharsToMask) {
      maskedPart += '*';
      count++;
    } else {
      maskedPart += input[i];
    }
  }

  return maskedPart;
}

String addSpacesEveryFourChars(String input) {
  StringBuffer buffer = StringBuffer();
  for (int i = 0; i < input.length - 4; i++) {
    if (i > 0 && i % 4 == 0) {
      buffer.write(' ');
    }
    buffer.write(input[i]);
  }
  return buffer.toString();
}

extension StringMultilineExtension on String {
  /// Inserts a line break between words (by default splits on space).
  /// Example: 'Expire Date'.toMultiline() → 'Expire\nDate'
  String toMultiline({String delimiter = ' '}) {
    return trim().split(delimiter).join('\n');
  }
}

extension DynamicToDouble on dynamic {
  double asDouble() {
    if (this == null) return 0.0;

    if (this is double) return this as double;
    if (this is int) return (this as int).toDouble();

    if (this is String) {
      return double.tryParse((this as String).trim()) ?? 0.0;
    }

    // Fallback for unknown or unsupported types
    return 0.0;
  }
}

extension WidgetSkeletonizer on Widget {
  Widget skeletonizer({required RxBool enabled}) {
    return Skeletonizer(
      enabled: enabled.value,
      justifyMultiLineText: true,
      enableSwitchAnimation: true,
      effect: ShimmerEffect(
        baseColor: CustomColor.disableColor.withValues(alpha: 0.5),
        highlightColor: CustomColor.whiteColor,
        duration: const Duration(seconds: 1),
      ),
      child: this,
    );
  }
}
