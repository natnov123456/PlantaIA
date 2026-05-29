import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class ConfidenceBar extends StatelessWidget {
  final double value; // 0.0 a 1.0
  final String label;
  final Color? color;

  const ConfidenceBar({
    super.key,
    required this.value,
    required this.label,
    this.color,
  });

  Color get _barColor {
    if (color != null) return color!;
    if (value >= 0.75) return AppTheme.success;
    if (value >= 0.5) return AppTheme.warning;
    return AppTheme.danger;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: _barColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            backgroundColor: _barColor.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(_barColor),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}