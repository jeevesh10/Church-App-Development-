import 'package:flutter/material.dart';

LightCodeColors get appTheme => ThemeHelper().themeColor();
ThemeData get theme => ThemeHelper().themeData();

/// Helper class for managing themes and colors.

// ignore_for_file: must_be_immutable
class ThemeHelper {
  // The current app theme
  var _appTheme = "lightCode";

  // A map of custom color themes supported by the app
  Map<String, LightCodeColors> _supportedCustomColor = {
    'lightCode': LightCodeColors(),
  };

  // A map of color schemes supported by the app
  Map<String, ColorScheme> _supportedColorScheme = {
    'lightCode': ColorSchemes.lightCodeColorScheme,
  };

  /// Returns the lightCode colors for the current theme.
  LightCodeColors _getThemeColors() {
    return _supportedCustomColor[_appTheme] ?? LightCodeColors();
  }

  /// Returns the current theme data.
  ThemeData _getThemeData() {
    var colorScheme =
        _supportedColorScheme[_appTheme] ?? ColorSchemes.lightCodeColorScheme;
    return ThemeData(
      visualDensity: VisualDensity.standard,
      colorScheme: colorScheme,
    );
  }

  /// Returns the lightCode colors for the current theme.
  LightCodeColors themeColor() => _getThemeColors();

  /// Returns the current theme data.
  ThemeData themeData() => _getThemeData();
}

class ColorSchemes {
  static final lightCodeColorScheme = ColorScheme.light();
}

class LightCodeColors {
  // App Colors
  Color get black_900 => Color(0xFF000000);
  Color get white_A700 => Color(0xFFFFFFFF);
  Color get blue_gray_200 => Color(0xFFAAADBC);
  Color get gray_300 => Color(0xFFDFDCEC);
  Color get blue_A700 => Color(0xFF2E6AFE);
  Color get gray_900 => Color(0xFF1C1B1F);
  Color get red_400 => Color(0xFFF35F55);
  Color get black_900_01 => Color(0xFF0B0401);
  Color get blue_A700_01 => Color(0xFF0C57FA);
  Color get blue_gray_800 => Color(0xFF353E4A);
  Color get blue_gray_300 => Color(0xFFA0AAB6);

  // Additional Colors
  Color get whiteCustom => Colors.white;
  Color get transparentCustom => Colors.transparent;
  Color get blackCustom => Colors.black;
  Color get greyCustom => Colors.grey;
  Color get redCustom => Colors.red;
  Color get color660000 => Color(0x66000000);
  Color get colorCC0000 => Color(0xCC000000);
  Color get color330000 => Color(0x33000000);
  Color get color660B04 => Color(0x660B0401);

  // Color Shades - Each shade has its own dedicated constant
  Color get grey200 => Colors.grey.shade200;
  Color get grey100 => Colors.grey.shade100;
}
