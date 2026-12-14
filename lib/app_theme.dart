import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HorofTheme {
  static const Color primaryBlue = Color(0xFF0E6BA8);
  static const Color skyBlue = Color(0xFF1D8FE1);
  static const Color mintTeal = Color(0xFF2BB5A7);
  static const Color sunnyGold = Color(0xFFF9B233);
  static const Color coralPink = Color(0xFFF25F75);
  static const Color bottomBarBg = Color(0xFFE4F6FA);
  static const Color softSurfaceTint = Color(0xFFE1F4FD);

  static const LinearGradient scaffoldGradient = LinearGradient(
    colors: [Color(0xFFE4FAF6), Color(0xFFE2F3FC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [mintTeal, skyBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const SystemUiOverlayStyle systemUiStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  );
}
