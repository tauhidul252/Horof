import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------------------------------------------------------------------------
// Brand Palette, Gradients & Dynamic Copyright Helpers
// ---------------------------------------------------------------------------

/// Centralized visual tokens aligned with the Horof mint-to-sky brand logo.
class HorofTheme {
  static const Color primaryBlue = Color(0xFF0E6BA8);
  static const Color skyBlue = Color(0xFF1D8FE1);
  static const Color mintTeal = Color(0xFF2BB5A7);
  static const Color sunnyGold = Color(0xFFF9B233);
  static const Color coralPink = Color(0xFFF25F75);
  static const Color bottomBarBg = Color(0xFFE4F6FA);
  static const Color softSurfaceTint = Color(0xFFE1F4FD);

  static const LinearGradient scaffoldGradient = LinearGradient(
    colors: [Color(0xFFE4FAF6), Color(0xFFE2F3FC), Color(0xFFECF8FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [mintTeal, skyBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFCA4B), Color(0xFFF59F00)],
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

  /// Formats the localized copyright line using the active device year by default.
  static String copyrightNotice({required bool isBangla, int? year}) {
    final activeYear = year ?? DateTime.now().year;
    return isBangla
        ? '© $activeYear Horof. সর্বস্বত্ব সংরক্ষিত।'
        : '© $activeYear Horof. All Rights Reserved.';
  }
}

/// Shared bottom copyright footer reused by the drawer, about, and policy views.
class HorofCopyrightFooter extends StatelessWidget {
  final bool isBangla;
  final int? year;
  final EdgeInsetsGeometry padding;

  const HorofCopyrightFooter({
    super.key,
    required this.isBangla,
    this.year,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        HorofTheme.copyrightNotice(isBangla: isBangla, year: year),
        style: TextStyle(color: Colors.grey[700], fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3D Glossy Alphabet Card Palette
// ---------------------------------------------------------------------------

/// Color trio (highlight, body, 3D shadow lip) for letter tiles.
class CardColorSet {
  final Color base;
  final Color highlight;
  final Color shadow;
  const CardColorSet(this.base, this.highlight, this.shadow);
}

/// Repeating playful palette applied across the 30 Arabic letter tiles.
const List<CardColorSet> horofCardColors = [
  CardColorSet(Color(0xFFF25F75), Color(0xFFFF8698), Color(0xFFC2324B)),
  CardColorSet(Color(0xFF2C9EE2), Color(0xFF5EC0FA), Color(0xFF0E6AA6)),
  CardColorSet(Color(0xFFFFBE3D), Color(0xFFFFD873), Color(0xFFD17E00)),
  CardColorSet(Color(0xFF26C2B0), Color(0xFF58DFD0), Color(0xFF0C8074)),
  CardColorSet(Color(0xFF2CC98B), Color(0xFF5CE0AC), Color(0xFF0E8757)),
  CardColorSet(Color(0xFFFF9233), Color(0xFFFFB266), Color(0xFFCA5900)),
  CardColorSet(Color(0xFF5B7AE8), Color(0xFF869FFA), Color(0xFF324CB0)),
  CardColorSet(Color(0xFFE8609B), Color(0xFFF88AB9), Color(0xFFB02C66)),
];
