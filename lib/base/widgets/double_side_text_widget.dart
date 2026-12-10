import 'package:flutter/material.dart';
import 'package:ibanking/base/utils/basic_import.dart';

class DoubleSideTextWidget extends StatelessWidget {
  const DoubleSideTextWidget({
    super.key,
    this.keys,
    this.value,
    this.rightWidget,
    this.image = '',
    this.keyStyle = TypographyStyle.labelSmall,
    this.valueStyle = TypographyStyle.labelSmall,
    this.fontWeight,
    this.leftWidget,
    this.showVertical = true,
    this.keyTextStyle,
    this.fontColor,
    this.keyColor,
    this.valueColor,
  });
  final String? keys, value;
  final TypographyStyle keyStyle;
  final TextStyle? keyTextStyle;
  final TypographyStyle valueStyle;
  final FontWeight? fontWeight;
  final String image;
  final Widget? rightWidget;
  final Widget? leftWidget;
  final bool showVertical;
  final Color? fontColor;
  final Color? keyColor;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.verticalSize * 0.16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // LEFT SIDE - aligned to start
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: leftWidget ??
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (image != '')
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(
                                  Dimensions.paddingSize * 0.45,
                                ),
                                decoration: BoxDecoration(
                                  color: CustomColor.background,
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: NetworkImage(image),
                                  ),
                                ),
                              ),
                              Sizes.width.v5,
                            ],
                          ),
                        TextWidget(
                          keys!,
                          typographyStyle: keyStyle,
                          style: keyTextStyle,
                          fontWeight: fontWeight,
                          color: keyColor ?? fontColor,
                        ),
                      ],
                    ),
              ),
            ),

            // VERTICAL DIVIDER (centered)
            showVertical
                ? VerticalDivider(
                    color: CustomColor.disableColor,
                    thickness: 0.5,
                  )
                : SizedBox.shrink(),

            // RIGHT SIDE - aligned to end
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: rightWidget ??
                    TextWidget(
                      value!,
                      typographyStyle: valueStyle,
                      fontWeight: fontWeight,
                      textAlign: TextAlign.end,
                      color: valueColor ?? fontColor,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
