import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/theme/app_colors.dart';

class ProfileImageViewer extends StatelessWidget {
  final String? imageUrl;
  final String initial;
  final double size;

  const ProfileImageViewer({
    super.key,
    this.imageUrl,
    required this.initial,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lightMint,
        border: Border.all(color: AppColors.emerald, width: 2),
      ),
      child: ClipOval(
        child: (imageUrl != null && imageUrl!.trim().isNotEmpty)
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Text(
                    initial,
                    style: GoogleFonts.outfit(
                      color: AppColors.deepGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: size * 0.4,
                    ),
                  ),
                ),
              )
            : Center(
                child: Text(
                  initial,
                  style: GoogleFonts.outfit(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: size * 0.4,
                  ),
                ),
              ),
      ),
    );
  }
}
