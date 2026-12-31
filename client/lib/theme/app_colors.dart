import 'package:flutter/material.dart';

/// Centralized brand colors for QueueLess – Smart Campus Dining.
/// Strict adherence to the brand identity specifications:
/// - Deep Green: #087A50
/// - Dark Green: #075B3D
/// - Emerald: #119B69
/// - Light Mint: #E8F6EF
/// - Orange: #FF9B36
/// - Background: #F7FAF8
/// - Primary Text: #172B22
/// - Secondary Text: #78877F
/// - White: #FFFFFF
class AppColors {
  // Brand Primary & Accents
  static const Color deepGreen = Color(0xFF087A50);
  static const Color darkGreen = Color(0xFF075B3D);
  static const Color emerald = Color(0xFF119B69);
  static const Color lightMint = Color(0xFFE8F6EF);
  static const Color orange = Color(0xFFFF9B36);
  static const Color orangeLight = Color(0xFFFFF3E6);
  static const Color orangeDark = Color(0xFFE07D1C);

  // Backgrounds & Surfaces
  static const Color background = Color(0xFFF7FAF8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F5F2);
  static const Color border = Color(0xFFE2EBE5);
  static const Color divider = Color(0xFFEDF3EE);

  // Typography
  static const Color textPrimary = Color(0xFF172B22);
  static const Color textSecondary = Color(0xFF78877F);
  static const Color textMuted = Color(0xFFA0AEA6);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status & Feedback
  static const Color success = Color(0xFF087A50);
  static const Color warning = Color(0xFFFF9B36);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF1976D2);

  // Backward compatibility aliases for existing references
  static const Color greenAcent = emerald;
  static const Color lightGreen = deepGreen;
  static const Color white = surface;
  static const Color secondaryGreen = emerald;
  static const Color acentOrange = orange;
  static const Color redOrange = orangeDark;
  static const Color secondaryText = textSecondary;
  static const Color subtitle = emerald;
  static const Color badgeBack = emerald;
  static const Color loadingTrack = lightMint;
  static const Color green = emerald;
  static const Color black = textPrimary;
  static const Color secondaryBackground = background;
  static const Color red = error;
}
