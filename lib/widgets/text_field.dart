import 'package:diet_cure/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final TextInputType? type;
  final VoidCallback? onTap;
  final int? maxLines;
  final bool enabled;

  const AppTextField({
    super.key,
    required this.controller,
    this.hint,
    this.type,
    this.onTap,
    this.maxLines,
    this.enabled = true
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: type,
      maxLines: maxLines,
      onTap: onTap,
      style: GoogleFonts.roboto(
        fontSize: 15, 
        color: enabled ? AppTheme.onSurface : AppTheme.onSurface.withValues(alpha: 0.4)
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.roboto(color: AppTheme.darkAzure.withValues(alpha: 0.4)),
        filled: true,
        fillColor: enabled ? AppTheme.surfaceContainer.withValues(alpha: 0.5) : AppTheme.surfaceContainer.withValues(alpha: 0.2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
      ),
    );
  }
}