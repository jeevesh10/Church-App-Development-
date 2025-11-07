import 'package:flutter/material.dart';
import '../core/app_export.dart';

/// A helper class for managing text styles in the application
class TextStyleHelper {
  static TextStyleHelper? _instance;

  TextStyleHelper._();

  static TextStyleHelper get instance {
    _instance ??= TextStyleHelper._();
    return _instance!;
  }

  // Headline Styles
  // Medium-large text styles for section headers

  TextStyle get headline32BoldAlmarai => TextStyle(
        fontSize: 32.fSize,
        fontWeight: FontWeight.w700,
        fontFamily: 'Almarai',
        color: appTheme.black_900,
      );

  TextStyle get headline24MediumAlimamaFangYuanTiVF => TextStyle(
        fontSize: 24.fSize,
        fontWeight: FontWeight.w500,
        fontFamily: 'Alimama FangYuanTi VF',
        color: appTheme.black_900,
      );

  // Title Styles
  // Medium text styles for titles and subtitles

  TextStyle get title20RegularRoboto => TextStyle(
        fontSize: 20.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'Roboto',
      );

  TextStyle get title18RegularSFUIText => TextStyle(
        fontSize: 18.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'SF UI Text',
      );

  TextStyle get title16BoldAlmarai => TextStyle(
        fontSize: 16.fSize,
        fontWeight: FontWeight.w700,
        fontFamily: 'Almarai',
        color: appTheme.black_900,
      );

  // Body Styles
  // Standard text styles for body content

  TextStyle get body14RegularActor => TextStyle(
        fontSize: 14.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'Actor',
        color: appTheme.black_900,
      );

  TextStyle get body14ExtraBoldAvenir => TextStyle(
        fontSize: 14.fSize,
        fontWeight: FontWeight.w800,
        fontFamily: 'Avenir',
        color: appTheme.black_900_01,
      );

  TextStyle get body12BoldAlmarai => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w700,
        fontFamily: 'Almarai',
      );

  TextStyle get body12RegularActor => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'Actor',
        color: appTheme.color660000,
      );

  TextStyle get body12SemiBoldAlimamaFangYuanTiVF => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w600,
        fontFamily: 'Alimama FangYuanTi VF',
        color: appTheme.black_900,
      );

  TextStyle get body12MediumAlimamaFangYuanTiVF => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w500,
        fontFamily: 'Alimama FangYuanTi VF',
        color: appTheme.black_900,
      );

  TextStyle get body12ExtraBoldAvenir => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w800,
        fontFamily: 'Avenir',
        color: appTheme.color660B04,
      );

  TextStyle get body12BoldInter => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w700,
        fontFamily: 'Inter',
        color: appTheme.black_900,
      );

  TextStyle get body12RegularInter => TextStyle(
        fontSize: 12.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'Inter',
        color: appTheme.black_900,
      );

  // Label Styles
  // Small text styles for labels, captions, and hints

  TextStyle get label10MediumAlimamaFangYuanTiVF => TextStyle(
        fontSize: 10.fSize,
        fontWeight: FontWeight.w500,
        fontFamily: 'Alimama FangYuanTi VF',
        color: appTheme.colorCC0000,
      );

  TextStyle get label10RegularAlimamaFangYuanTiVF => TextStyle(
        fontSize: 10.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'Alimama FangYuanTi VF',
        color: appTheme.colorCC0000,
      );

  TextStyle get label9RegularSourceSansPro => TextStyle(
        fontSize: 9.fSize,
        fontWeight: FontWeight.w400,
        fontFamily: 'Source Sans Pro',
      );

  get body12RegularAlmarai => null;
}
