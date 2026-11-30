import 'package:diet_cure/utils/app_styles.dart';
import 'package:diet_cure/widgets/field_label.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EditableStatTile extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;

  const EditableStatTile({
    super.key,
    required this.label,
    required this.controller,
    this.hint
  });

  @override
  Widget build(BuildContext context){
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.darkAzure.withValues(alpha: 0.15))
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(text: label),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: GoogleFonts.robotoMono(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface 
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: GoogleFonts.robotoMono(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: AppTheme.darkAzure.withValues(alpha: 0.3), 
              )
            ),
          )
        ],
      ),
    );
  }
}