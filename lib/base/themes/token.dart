import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'model.dart';

part 'custom_colors.dart';
part 'themes.dart';

// LIGHT THEME DATA - - - - - - - - - - - - - - - - -

final ThemeData lightThemeData = ThemeData.light().copyWith(
  primaryColor: CustomColor.primary,
  dividerColor: Colors.transparent,
  colorScheme: ColorScheme.light(tertiary: CustomColor.tertiary),
  scaffoldBackgroundColor: CustomColor.background,
  textTheme: ThemeData.light().textTheme.apply(
        fontFamily: 'MonaSans',
      ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      backgroundColor: CustomColor.primary,
      side: BorderSide(color: CustomColor.primary),
    ),
  ),
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
);

// DARK THEME DATA - - - - - - - - - - - - - - - - -
final ThemeData darkThemeData = ThemeData.dark().copyWith(
  primaryColor: CustomColor.primaryDark,
  colorScheme: ColorScheme.dark(surface: CustomColor.tertiaryDark),
  scaffoldBackgroundColor: CustomColor.backgroundDark,
  brightness: Brightness.dark,
  textTheme: ThemeData.dark().textTheme.apply(
        fontFamily: 'MonaSans',
      ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      backgroundColor: CustomColor.primary,
      side: BorderSide(color: CustomColor.primary),
    ),
  ),
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
);
