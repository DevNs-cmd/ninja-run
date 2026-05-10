import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';

class CyberCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final Color? backgroundColor;
  final EdgeInsets? padding;
  final double borderRadius;
  final bool glowing;
  final VoidCallback? onTap;

  const CyberCard({
    super.key,
    required this.child,
    this.borderColor,
    this.backgroundColor,
    this.padding,
    this.borderRadius = 12,
    this.glowing = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = borderColor ?? AppColors.neonCyan;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.bgCard,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: color.withOpacity(0.4), width: 1),
          boxShadow: glowing
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: child,
      ),
    );
  }
}

class CyberDivider extends StatelessWidget {
  final Color? color;
  const CyberDivider({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            (color ?? AppColors.neonCyan).withOpacity(0.5),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class GlowText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color? glowColor;
  final double glowRadius;

  const GlowText(
    this.text, {
    super.key,
    this.style,
    this.glowColor,
    this.glowRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final color = glowColor ?? AppColors.neonCyan;
    return Stack(
      children: [
        Text(
          text,
          style: (style ?? Theme.of(context).textTheme.bodyLarge)?.copyWith(
            foreground: Paint()
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius)
              ..color = color,
          ),
        ),
        Text(text, style: style ?? Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
