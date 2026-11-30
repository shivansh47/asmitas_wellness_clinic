import 'package:diet_cure/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DropdownField<T> extends StatelessWidget {
  final T? value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String Function(T)? label;
  final bool enabled;

  const DropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down, 
        color: enabled ? AppTheme.darkAzure : AppTheme.darkAzure.withValues(alpha: 0.4)
      ),
      style: GoogleFonts.roboto(
        fontSize: 15, 
        color: enabled ? AppTheme.onSurface : AppTheme.onSurface.withValues(alpha: 0.4)
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: enabled ? AppTheme.surfaceContainer.withValues(alpha: 0.5) : AppTheme.surfaceContainer.withValues(alpha: 0.2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
      items: items
          .map((e) => DropdownMenuItem<T>(
                value: e,
                enabled: enabled,
                child: Text(label?.call(e) ?? e.toString(),
                    style: GoogleFonts.roboto(color: AppTheme.onSurface)),
              ))
          .toList(),
      onChanged: enabled ? onChanged : null,
    );
  }
}