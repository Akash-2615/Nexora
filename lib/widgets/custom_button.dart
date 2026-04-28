import 'package:flutter/material.dart';
import '../core/theme.dart';

class NexButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final LinearGradient? gradient;
  final bool outlined;
  final bool small;
  final IconData? icon;

  const NexButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.gradient,
    this.outlined = false,
    this.small = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final height = small ? 38.0 : 52.0;
    final fontSize = small ? 13.0 : 15.0;

    return GestureDetector(
      onTap: loading ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: height,
        decoration: BoxDecoration(
          gradient: outlined || loading ? null : gradient,
          color: outlined
              ? Colors.transparent
              : (gradient == null ? AppColors.violet : null),
          borderRadius: BorderRadius.circular(small ? 10 : 14),
          border: outlined
              ? Border.all(color: AppColors.violet, width: 1.5)
              : null,
          boxShadow: outlined || loading || gradient == null
              ? null
              : [
                  BoxShadow(
                    color: AppColors.violet.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.violet),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        color: outlined
                            ? AppColors.violetLight
                            : Colors.white,
                        size: fontSize + 4,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        color: outlined
                            ? AppColors.violetLight
                            : Colors.white,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
