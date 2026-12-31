import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/theme/app_colors.dart';

class CustomInput extends StatelessWidget {
  final TextEditingController? controller;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onSubmit;
  final double? fontsize;
  final Color? color;
  final bool? enabled;
  final Color? backColor;
  final IconData? prefixIcon;
  final String? hintText;
  final double? borderRadius;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final bool? obsecure;
  final ValueChanged<String>? onChanged;
  final int? maxLength;
  final int? maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatter;
  final FocusNode? focusNode;

  const CustomInput({
    super.key,
    this.controller,
    this.autovalidateMode,
    this.onSubmit,
    this.fontsize,
    this.color,
    this.enabled,
    this.backColor,
    this.prefixIcon,
    this.hintText,
    this.validator,
    this.borderRadius,
    this.suffixIcon,
    this.obsecure,
    this.onChanged,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.formatter,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? 14);

    return TextFormField(
      controller: controller,
      autovalidateMode: autovalidateMode ?? AutovalidateMode.onUserInteraction,
      focusNode: focusNode,
      onFieldSubmitted: onSubmit,
      onChanged: onChanged,
      obscureText: obsecure ?? false,
      style: GoogleFonts.outfit(
        fontSize: fontsize ?? 14,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textPrimary,
      ),
      keyboardType: keyboardType,
      inputFormatters: formatter,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(
        enabled: enabled ?? true,
        filled: true,
        fillColor: backColor ?? AppColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.border, width: 1),
          borderRadius: radius,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.border, width: 1),
          borderRadius: radius,
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.error, width: 1),
          borderRadius: radius,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.deepGreen, width: 1.5),
          borderRadius: radius,
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5), width: 1),
          borderRadius: radius,
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
          borderRadius: radius,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.deepGreen, size: 20)
            : null,
        suffixIcon: suffixIcon,
        hintText: hintText ?? "",
        hintStyle: GoogleFonts.outfit(
          fontSize: fontsize ?? 14,
          color: AppColors.textMuted,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
