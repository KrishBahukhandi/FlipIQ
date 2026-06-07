import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography for FlipIQ — based on the Nunito font (via Google Fonts).
class AppTextStyles {
  AppTextStyles._();

  static TextStyle h1({Color? color}) =>
      GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.bold, color: color);

  static TextStyle h2({Color? color}) =>
      GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w600, color: color);

  static TextStyle body({Color? color, FontWeight? weight}) => GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: weight ?? FontWeight.normal,
        color: color,
      );

  static TextStyle caption({Color? color}) =>
      GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.normal, color: color);

  static TextStyle button({Color? color}) =>
      GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.bold, color: color);

  /// Builds a full Nunito text theme used by [ThemeData].
  static TextTheme textTheme(Color textColor) {
    return GoogleFonts.nunitoTextTheme().apply(
      bodyColor: textColor,
      displayColor: textColor,
    );
  }
}
