import 'package:flutter/material.dart';
import '../utils/basic_import.dart';
import 'shimmer_widget.dart';

class ShimmerListWidget extends StatelessWidget {
  const ShimmerListWidget({
    Key? key,
    required this.isLoading,
  }) : super(key: key);
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: ListView.builder(
          padding: EdgeInsets.symmetric(
              horizontal: Dimensions.defaultHorizontalSize,
              vertical: Dimensions.verticalSize * 0.7),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.only(bottom: Dimensions.heightSize),
              child: ShimmerWidget(
                builder: (context) => Container(),
                isLoading: isLoading,
                height: Dimensions.heightSize * 7,
                width: double.infinity,
              ),
            );
          }),
    );
  }
}
