import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';


final ThemeData appThemeData = ThemeData(
  primaryColor: AppColors.primaryColor,
  primarySwatch: Colors.blue,
  visualDensity: VisualDensity.adaptivePlatformDensity,
  brightness: Brightness.light,
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.black),
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: Colors.black,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),
  colorScheme:  ColorScheme.light(
    primary: AppColors.primaryColor,
    secondary: Color(0xFFFFD580),
    surface: Colors.white,
    error: Colors.red,
    onPrimary: Colors.black,
    onSecondary: Colors.black,
    onSurface: Colors.black,
    onError: Colors.white,
    brightness: Brightness.light,
  ),
  fontFamily: "Helvetica",
  // textTheme: TextTheme(
  //   displayLarge: displayLarge,
  //   displayMedium: displayMedium,
  //   displaySmall: displaySmall,
  //   bodyLarge: bodyLarge,
  //   bodyMedium: bodyMedium,
  //   bodySmall: bodySmall,
  //   headlineLarge: headingLarge,
  //   headlineMedium: headingMedium,
  //   headlineSmall: headingSmall,
  //   labelLarge: labelLarge,
  //   labelMedium: labelMedium,
  //   labelSmall: labelSmall,
  //   // titleLarge:
  // ),
  dialogTheme: DialogThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: AppColors.primaryColor,
    selectedItemColor: Colors.black,
    unselectedItemColor: Colors.black.withOpacity(.4),
    type: BottomNavigationBarType.fixed,
    elevation: 8,
  ),
  buttonTheme: ButtonThemeData(
    buttonColor: AppColors.primaryColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.primaryColor),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
);
