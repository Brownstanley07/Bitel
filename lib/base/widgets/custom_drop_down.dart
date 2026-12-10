// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/basic_import.dart';

abstract class DropdownModel {
  String get title;
}

class CustomDropDown<T> extends StatefulWidget {
  final RxString selectMethod;
  final List<T> itemsList;
  final void Function(T?)? onChanged;
  final bool showSearchField; // Control visibility of the search field
  final String subtitle;
  final String secondarySubtitle;
  final TypographyStyle? subtitleStyle;
  final Decoration? decoration;
  final Color? labelColor;
  final double? inputBoxHeight;
  final Color? dropdownIconColor;
  final Widget? leading;
  final EdgeInsets? fieldPadding;
  final String label;
  final TypographyStyle? methodTypo;
  final double? iconSize;
  final bool isBottomSheet;
  const CustomDropDown({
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
    this.showSearchField = false, // Default is false (no search field)
    this.subtitle = '',
    this.isBottomSheet = false,
    super.key,
    this.methodTypo,
    this.iconSize,
    this.subtitleStyle,
    this.secondarySubtitle = '',
  });

  @override
  _CustomDropDownState<T> createState() => _CustomDropDownState<T>();
}

class _CustomDropDownState<T> extends State<CustomDropDown<T>>
    with SingleTickerProviderStateMixin {
  bool isDropdownOpened = false;
  final LayerLink _layerLink = LayerLink();
  TextEditingController searchController = TextEditingController();
  List<T> filteredItems = [];
  OverlayEntry? _overlayEntry;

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

  void _toggleDropdown() {
    if (widget.isBottomSheet) {
      _showBottomSheet();
    } else {
      if (isDropdownOpened) {
        _closeDropdown();
      } else {
        _openDropdown();
      }
    }
  }

  void _showBottomSheet() {
    setState(() {
      isDropdownOpened = true;
    });
    Get.bottomSheet(
      StatefulBuilder(builder: (context, setBottomSheetState) {
        return Container(
          decoration: BoxDecoration(
            color: CustomColor.whiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(Dimensions.radius * 2),
              topRight: Radius.circular(Dimensions.radius * 2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                height: 5,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                ),
              ),
              if (widget.showSearchField)
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.horizontalSize * 0.5),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setBottomSheetState(() {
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
                    ),
                  ),
                ),
              Sizes.height.v10,
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.defaultHorizontalSize,
                      vertical: Dimensions.verticalSize * 0.8),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final value = filteredItems[index];
                    final itemTitle = _getItemTitle(value);
                    return GestureDetector(
                      onTap: () {
                        widget.onChanged?.call(value);
                        widget.selectMethod.value = itemTitle;
                        Get.back();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: widget.selectMethod.value == itemTitle
                              ? CustomColor.primary.withValues(alpha: 0.1)
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(Dimensions.radius),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: TextWidget(
                            itemTitle,
                            style: CustomStyle.titleMedium.copyWith(
                              color: widget.selectMethod.value == itemTitle
                                  ? CustomColor.primary
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
      isScrollControlled: true,
    ).then((value) {
      setState(() {
        isDropdownOpened = false;
        searchController.clear();
        filteredItems = widget.itemsList;
      });
    });
  }

  void _openDropdown() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;
    var screenHeight = MediaQuery.of(context).size.height;
    var spaceBelow =
        screenHeight - renderBox.localToGlobal(Offset.zero).dy - size.height;
    var spaceAbove = renderBox.localToGlobal(Offset.zero).dy;

    double itemHeight = 48.0;
    int maxVisibleItems = 6;
    double dropdownHeight =
        _calculateDropdownHeight(itemHeight, maxVisibleItems);

    double spaceThresholdAbove = dropdownHeight - 20.0;
    bool openUpwards =
        spaceBelow < dropdownHeight && spaceAbove > spaceThresholdAbove;

    if (openUpwards && spaceAbove < dropdownHeight) {
      dropdownHeight = spaceAbove - 10.0;
    }

    _overlayEntry = _createOverlayEntry(
        openUpwards: openUpwards, dropdownHeight: dropdownHeight);
    Overlay.of(context).insert(_overlayEntry!);

    setState(() {
      isDropdownOpened = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    setState(() {
      isDropdownOpened = false;
      searchController.clear();
      filteredItems = widget.itemsList;
    });
  }

  OverlayEntry _createOverlayEntry(
      {bool openUpwards = false, double dropdownHeight = 200.0}) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeDropdown,
        child: Stack(
          children: [
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(
                  0.0,
                  openUpwards
                      ? -dropdownHeight - size.height * 0.08
                      : size.height,
                ),
                child: _buildDropdownList(dropdownHeight),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateDropdownHeight(double itemHeight, int maxVisibleItems) {
    return filteredItems.length <= maxVisibleItems
        ? filteredItems.length * itemHeight
        : maxVisibleItems * itemHeight;
  }

  Widget _buildDropdownList(double dropdownHeight) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        elevation: 2,
        color: CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius),
        child: Container(
          margin: EdgeInsets.symmetric(
            vertical: Dimensions.verticalSize * 0.5,
          ),
          decoration: BoxDecoration(
            color: CustomColor.whiteColor,
            borderRadius: BorderRadius.circular(Dimensions.radius),
          ),
          child: Column(
            children: [
              if (widget.showSearchField) _buildSearchField(),
              if (filteredItems.isNotEmpty)
                _buildFilteredItemsList(dropdownHeight)
              else
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextWidget(
                    Strings.noDataFound,
                    style: CustomStyle.titleMedium,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: Dimensions.horizontalSize * 0.5),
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
        ),
      ),
    );
  }

  Widget _buildFilteredItemsList(double dropdownHeight) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: dropdownHeight),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final value = filteredItems[index];
          return _buildDropdownItem(value);
        },
      ),
    );
  }

  Widget _buildDropdownItem(T value) {
    final itemTitle = _getItemTitle(value);

    return GestureDetector(
      onTap: () {
        widget.onChanged?.call(value);
        widget.selectMethod.value = itemTitle;
        _closeDropdown();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: widget.selectMethod.value == itemTitle
              ? CustomColor.primary.withValues(alpha: 0.6)
              : Colors.transparent,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: TextWidget(
            itemTitle,
            style: CustomStyle.titleMedium.copyWith(),
            color: widget.selectMethod.value == itemTitle ? Colors.white : null,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownButton(BuildContext context) {
    return GestureDetector(
      onTap: _toggleDropdown,
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          if (widget.label != '')
            Column(
              children: [
                Sizes.height.btnInputTitleAndBox,
                TextWidget(
                  widget.label,
                  typographyStyle: TypographyStyle.labelSmall,
                ),
                Sizes.height.btnInputTitleAndBox,
              ],
            ),
          Container(
            height: widget.inputBoxHeight ?? Dimensions.inputBoxHeight * 0.75,
            decoration: widget.decoration ??
                BoxDecoration(
                  border: Border.all(
                    color: isDropdownOpened ? CustomColor.primary : Colors.grey,
                    width: isDropdownOpened ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                ),
            child: Padding(
              padding: widget.fieldPadding ??
                  const EdgeInsets.only(left: 5, right: 20),
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          if (widget.leading != null)
                            Container(
                              child: widget.leading,
                            ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: widget.leading == null
                                    ? Dimensions.paddingSize * 0.4
                                    : Dimensions.paddingSize * 0.4,
                              ),
                              child: Column(
                                crossAxisAlignment: crossStart,
                                mainAxisSize: mainMin,
                                children: [
                                  TextWidget(
                                    widget.selectMethod.value,
                                    typographyStyle: widget.methodTypo ??
                                        TypographyStyle.titleMedium,
                                    color: widget.labelColor ??
                                        (isDropdownOpened
                                            ? CustomColor.primary
                                            : null),
                                  ),
                                  if (widget.subtitle != '')
                                    TextWidget(
                                      widget.subtitle,
                                      typographyStyle: widget.subtitleStyle ??
                                          TypographyStyle.labelMedium,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  if (widget.secondarySubtitle != '')
                                    TextWidget(
                                      widget.secondarySubtitle,
                                      typographyStyle:
                                          TypographyStyle.labelSmall,
                                      fontWeight: FontWeight.w400,
                                      color: CustomColor.currencyColor,
                                    )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isDropdownOpened
                          ? Icons.arrow_drop_up
                          : Icons.arrow_drop_down,
                      color: widget.dropdownIconColor ??
                          (isDropdownOpened
                              ? CustomColor.primary
                              : CustomColor.disableColor),
                      size: widget.iconSize,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getItemTitle(T item) {
    if (item is DropdownModel) {
      return item.title;
    } else if (item is String) {
      return item;
    } else {
      throw ArgumentError('Unsupported item type: ${item.runtimeType}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: _buildDropdownButton(context),
    );
  }
}
