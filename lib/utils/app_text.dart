import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Color? hoverFillColor;
  final Color? hoverTextColor;
  final FontWeight? fontWeight;
  final VoidCallback? onTap;
  final Duration duration;

  const AppText({
    super.key,
    required this.text,
    this.style,
    this.hoverFillColor,
    this.hoverTextColor,
    this.fontWeight,
    this.onTap,
    this.duration = const Duration(milliseconds: 150)
  });

  @override
  State<AppText> createState() => _AppTextState();
}

class _AppTextState extends State<AppText> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context){
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: widget.duration,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: widget.hoverFillColor != null && _isHovered ? widget.hoverFillColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6)
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(6),
          child: AnimatedDefaultTextStyle(
            duration: widget.duration,
            style: (widget.style ?? GoogleFonts.roboto(fontSize: 14)).copyWith(
              color: widget.hoverTextColor != null && _isHovered ? widget.hoverTextColor : null,
              fontWeight: widget.fontWeight != null && _isHovered ? widget.fontWeight : null
            ),
            child: Text(widget.text),
          ),
        ),
      ),
    );
  }
}