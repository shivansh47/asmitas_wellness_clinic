import 'package:diet_cure/core/services/diet_plan_services.dart';
import 'package:diet_cure/shared/global.dart';
import 'package:diet_cure/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MealSlotField extends StatefulWidget {
  final String label;
  final String mealType;
  final String dietType;
  final TextEditingController controller;
  final bool enabled;

  const MealSlotField({
    super.key,
    required this.label,
    required this.mealType,
    required this.dietType,
    required this.controller,
    this.enabled = true
  });

  @override 
  State<MealSlotField> createState() => _MealSlotFieldState();
}

class _MealSlotFieldState extends State<MealSlotField> {
  bool _showOptions = false;
  bool _isLoading = false;
  List<String> _foodItems = [];
  final Map<String, Color> _foodColors = {};

  final List<Color> _colorPool = [
    const Color(0xFFFFD6A5), 
    const Color(0xFFB5EAD7), 
    const Color(0xFFC7CEEA), 
    const Color(0xFFFFDFBA), 
    const Color(0xFFD0F0C0), 
    const Color(0xFFFFC8DD), 
    const Color(0xFFB3E5FC), 
    const Color(0xFFE1BEE7), 
    const Color(0xFFFFCCBC), 
    const Color(0xFFC5E1A5),
  ];

  Color _getColor(String food) {
    if(_foodColors.containsKey(food)) return _foodColors[food]!;
    final index = food.hashCode.abs() % _colorPool.length;
    final color = _colorPool[index];
    _foodColors[food] = color;
    return color;
  }

  Future<void> _loadOptions() async {
    if(!widget.enabled) return;
    setState(() {
      _isLoading = true;
      _showOptions = true;
    });

    try {
      final items = await DietPlanServices().fetchFoodItems(
        mealType: widget.mealType,
        dietType: widget.dietType
      );
      setState(() {
        _foodItems = items;
        _isLoading = false;
      });
    } catch (e) {
      logger.d('FOOD ERROR: $e');
      setState(() {
        _isLoading = false;
        _foodItems = [];
      });
    }
  }

  void selectedItem(String item) {
    widget.controller.text = item;
    setState(() => _showOptions = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          enabled: widget.enabled,
          onTap: _loadOptions,
          style: GoogleFonts.roboto(
            fontSize: 15,
            color: widget.enabled ? AppTheme.onSurface : AppTheme.onSurface.withValues(alpha: 0.4)
          ),
          decoration: InputDecoration(
            hintText: 'Type or select ${widget.label.toLowerCase()}...',
            hintStyle: GoogleFonts.roboto(color: AppTheme.darkAzure.withValues(alpha: 0.4)),
            filled: true,
            fillColor: widget.enabled 
              ? AppTheme.surfaceContainer.withValues(alpha: 0.5)
              : AppTheme.surfaceContainer.withValues(alpha: 0.2),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.1))
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.15))
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.primary, width: 2)
            ),
            suffixIcon: widget.enabled 
              ? Icon(Icons.keyboard_arrow_down, color: AppTheme.darkAzure.withValues(alpha: 0.6), size: 20)
              : null
          ),
        ),
        if (_showOptions) ...[
          const SizedBox(height: 8),
          if(_isLoading) const Center(child: CircularProgressIndicator(strokeWidth: 2))
          else if (_foodItems.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No options available',
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  color: AppTheme.darkAzure.withValues(alpha: 0.5)
                ),
              ),
            )
          else 
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _foodItems.map((item) {
                return ChoiceChip(
                  label: Text(
                    item,
                    style: GoogleFonts.roboto(fontSize: 12, color: Colors.black87),
                  ),
                  backgroundColor: _getColor(item),
                  showCheckmark: false,
                  selected: false,
                  onSelected: (_) => selectedItem(item), 
                );
              }).toList(),
            )
        ]
      ],
    );
  }
}