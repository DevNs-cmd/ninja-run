import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';

class NeonButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color? color;
  final bool primary;
  final bool outlined;

  const NeonButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.color,
    this.primary = false,
    this.outlined = false,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _buttonColor =>
      widget.color ?? (widget.primary ? AppColors.neonCyan : AppColors.neonCyan);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        _ctrl.forward();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        _ctrl.reverse();
        widget.onPressed();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        _ctrl.reverse();
      },
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            color: widget.outlined
                ? Colors.transparent
                : widget.primary
                    ? _buttonColor
                    : _buttonColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _buttonColor.withOpacity(_pressed ? 1.0 : 0.7),
              width: widget.primary ? 0 : 1.5,
            ),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: _buttonColor.withOpacity(widget.primary ? 0.5 : 0.25),
                      blurRadius: widget.primary ? 20 : 12,
                      spreadRadius: widget.primary ? 2 : 0,
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color: widget.primary ? AppColors.bgDark : _buttonColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
              ],
              Text(
                widget.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: widget.primary ? AppColors.bgDark : _buttonColor,
                      fontSize: 15,
                      letterSpacing: 2,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
