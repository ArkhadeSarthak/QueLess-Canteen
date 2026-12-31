import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/theme/app_colors.dart';

class PickupTokenBadge extends StatelessWidget {
  final String token;
  final String? subtitle;
  final bool isLarge;

  const PickupTokenBadge({
    super.key,
    required this.token,
    this.subtitle,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 28 : 16,
        vertical: isLarge ? 20 : 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isLarge ? 24 : 16),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.4), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.12),
            blurRadius: isLarge ? 20 : 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.deepGreen.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "PICKUP TOKEN",
                style: GoogleFonts.outfit(
                  fontSize: isLarge ? 13 : 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: isLarge ? 8 : 4),
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [AppColors.darkGreen, AppColors.deepGreen, AppColors.emerald],
              ).createShader(bounds);
            },
            child: Text(
              token,
              style: GoogleFonts.outfit(
                fontSize: isLarge ? 44 : 26,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                color: AppColors.white,
              ),
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: isLarge ? 8 : 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                subtitle!,
                style: GoogleFonts.outfit(
                  fontSize: isLarge ? 13 : 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.orangeDark,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
