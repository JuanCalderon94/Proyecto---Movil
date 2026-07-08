import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';

// Palette matched to a modern blue-cyan mobile theme
class AppColors {
  static const Color primary = Color(0xFF3366FF);
  static const Color primaryLight = Color(0xFF80B4FF);
  static const Color primaryDark = Color(0xFF1A40C4);
  static const Color secondary = Color(0xFF2DD4BF);
  static const Color accent = Color(0xFF6C63FF);
  static const Color success = Color(0xFF2DD4BF);
  static const Color warning = Color(0xFFF5A623);
  static const Color background = Color(0xFFF4F8FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF7A869A);

  // Additional palette for varied colorful accents
  static const List<Color> palette = [
    Color(0xFF3366FF), // blue
    Color(0xFF6C63FF), // purple
    Color(0xFF2DD4BF), // teal
    Color(0xFFFF6B6B), // coral
    Color(0xFFFFC857), // amber
  ];

  static Color paletteColor(int index) => palette[index % palette.length];

  static Gradient gradientForIndex(int index) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [paletteColor(index), paletteColor(index + 1)],
  );

  static const Gradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.secondary],
  );

  static const Gradient surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF9FBFF), Color(0xFFF4F8FF)],
  );
}

class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final double width;
  final Widget? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.width = 200,
    this.icon,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  void _onTapDown(TapDownDetails _) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = true);
  }

  void _onTapCancel() {
    if (widget.onPressed == null) return;
    setState(() => _pressed = false);
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = false);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: GestureDetector(
        onTapDown: widget.onPressed == null ? null : _onTapDown,
        onTapUp: widget.onPressed == null ? null : _onTapUp,
        onTapCancel: widget.onPressed == null ? null : _onTapCancel,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.02),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.width(context, 18),
                vertical: Responsive.height(context, 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.fontSize(context, 16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.icon != null) ...[
                    SizedBox(width: Responsive.width(context, 8)),
                    widget.icon!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
