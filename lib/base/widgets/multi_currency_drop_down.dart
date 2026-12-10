// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ibanking/views/dashboard/controller/dashboard_controller.dart';

import '../utils/basic_import.dart';

abstract class MultiCurrencyDropdownModel {
  String get title;
  String? get imageUrl;
}

class MultiCurrencyDropDown<T> extends StatefulWidget {
  final RxString selectMethod;
  final List<T> itemsList;
  final void Function(T?)? onChanged;
  final bool showSearchField;
  final String subtitle;
  final Decoration? decoration;
  final Color? labelColor;
  final double? inputBoxHeight;
  final Color? dropdownIconColor;
  final Widget? leading;
  final EdgeInsets? fieldPadding;
  final String label;
  const MultiCurrencyDropDown({
    required this.itemsList,
    required this.selectMethod,
    this.onChanged,
    this.inputBoxHeight,
    this.decoration,
    this.labelColor,
    this.label = '',
    this.dropdownIconColor,
    this.leading,
    this.fieldPadding,
    this.showSearchField = false,
    this.subtitle = '',
    super.key,
  });

  @override
  _MultiCurrencyDropDownState<T> createState() =>
      _MultiCurrencyDropDownState<T>();
}

class _MultiCurrencyDropDownState<T> extends State<MultiCurrencyDropDown<T>> {
  final controller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return _buildDropdownButton(context);
  }

  Widget _buildDropdownButton(BuildContext context) {
    var data = controller.dashboardInfoModel.data.currencyImagePaths;

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          isDismissible: true,
          backgroundColor: Colors.transparent,
          builder: (context) => _MultiCurrencyBottomSheet<T>(
            itemsList: widget.itemsList,
            onChanged: widget.onChanged,
            selectMethod: widget.selectMethod,
            showSearchField: widget.showSearchField,
            dashboardController: controller,
          ),
        );
      },
      child: Container(
        decoration: widget.decoration ??
            BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 0.7,
              ),
              color: CustomColor.whiteColor.withValues(alpha: 0.1),
            ),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.horizontalSize * 0.25,
          vertical: Dimensions.verticalSize * 0.14,
        ),
        child: Obx(
          () => Row(
            mainAxisSize: mainMin,
            children: [
              if (widget.leading != null)
                widget.leading!
              else
                CircleAvatar(
                  radius: Dimensions.radius * 1.1,
                  backgroundColor: Colors.transparent,
                  backgroundImage: NetworkImage(
                    controller.selectWallet.value!.currency.flag != ''
                        ? "${data.baseUrl}${data.pathLocation}/${controller.selectWallet.value!.currency.flag}"
                        : "${data.baseUrl}${data.defaultImage}",
                  ),
                ),
              Sizes.width.add(Dimensions.widthSize * 0.7),
              Expanded(
                child: TextWidget(
                  widget.selectMethod.value.isEmpty
                      ? 'Select Currency'
                      : widget.selectMethod.value,
                  typographyStyle: TypographyStyle.titleSmall,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Sizes.width.add(Dimensions.widthSize * 0.12),
              Icon(
                Icons.keyboard_arrow_down_outlined,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MultiCurrencyBottomSheet<T> extends StatefulWidget {
  final List<T> itemsList;
  final void Function(T?)? onChanged;
  final RxString selectMethod;
  final bool showSearchField;
  final DashboardController dashboardController;

  const _MultiCurrencyBottomSheet({
    required this.itemsList,
    required this.onChanged,
    required this.selectMethod,
    required this.showSearchField,
    required this.dashboardController,
    super.key,
  });

  @override
  State<_MultiCurrencyBottomSheet<T>> createState() =>
      _MultiCurrencyBottomSheetState<T>();
}

class _MultiCurrencyBottomSheetState<T>
    extends State<_MultiCurrencyBottomSheet<T>> {
  TextEditingController searchController = TextEditingController();
  List<T> filteredItems = [];

  @override
  void initState() {
    super.initState();
    filteredItems = widget.itemsList;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String _getItemTitle(T item) {
    if (item is MultiCurrencyDropdownModel) {
      return item.title;
    } else if (item is String) {
      return item;
    } else {
      throw ArgumentError('Unsupported item type: ${item.runtimeType}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.3,
      maxChildSize: 0.75,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: CustomColor.whiteColor,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Dimensions.radius * 2),
            ),
          ),
          padding: EdgeInsets.symmetric(
            vertical: Dimensions.verticalSize,
          ),
          child: Column(
            children: [
              Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: Dimensions.heightSize),
              if (widget.showSearchField) ...[
                SizedBox(height: Dimensions.heightSize),
                _buildSearchField(),
              ],
              SizedBox(height: Dimensions.heightSize),
              Expanded(
                child: filteredItems.isNotEmpty
                    ? ListView.separated(
                        controller: scrollController,
                        padding: EdgeInsets.symmetric(
                            horizontal: Dimensions.horizontalSize),
                        itemCount: filteredItems.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: Dimensions.heightSize * 0.5),
                        itemBuilder: (context, index) {
                          final value = filteredItems[index];
                          return _buildDropdownItem(value);
                        },
                      )
                    : Center(
                        child: Text(
                          'No data found',
                          style: CustomStyle.titleMedium,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.horizontalSize),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() {
            filteredItems = widget.itemsList
                .where((item) => _getItemTitle(item)
                    .toLowerCase()
                    .contains(value.toLowerCase()))
                .toList();
          });
        },
        cursorColor: CustomColor.primary,
        decoration: InputDecoration(
          hintText: 'Search',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: CustomColor.primary),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDropdownItem(T value) {
    final itemTitle = _getItemTitle(value);
    final imageUrl =
        (value is MultiCurrencyDropdownModel) ? value.imageUrl : null;
    var data =
        widget.dashboardController.dashboardInfoModel.data.currencyImagePaths;

    return GestureDetector(
      onTap: () {
        widget.onChanged?.call(value);
        widget.selectMethod.value = itemTitle;
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: widget.selectMethod.value == itemTitle
                ? CustomColor.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(Dimensions.radius),
            border: widget.selectMethod.value == itemTitle
                ? Border.all(color: CustomColor.primary.withValues(alpha: 0.2))
                : null),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Row(
            mainAxisSize: mainMin,
            children: [
              if (imageUrl != null)
                CircleAvatar(
                  radius: Dimensions.radius * 1.1,
                  backgroundColor: Colors.transparent,
                  backgroundImage: NetworkImage(imageUrl != ''
                      ? "${data.baseUrl}${data.pathLocation}/${imageUrl}"
                      : "${data.baseUrl}${data.defaultImage}"),
                ),
              if (imageUrl != null) Sizes.width.v5,
              Expanded(
                child: Text(
                  itemTitle,
                  style: CustomStyle.titleMedium.copyWith(
                      color: widget.selectMethod.value == itemTitle
                          ? CustomColor.primary
                          : null,
                      fontWeight: widget.selectMethod.value == itemTitle
                          ? FontWeight.w600
                          : FontWeight.normal),
                ),
              ),
              if (widget.selectMethod.value == itemTitle)
                Icon(
                  Icons.check_circle,
                  color: CustomColor.primary,
                  size: 20,
                )
            ],
          ),
        ),
      ),
    );
  }
}
