import 'package:flutter/material.dart';

class AnimatedButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isEnabled;
  final bool isSelected;
  final Color? backgroundColor;
  final Color? selectedColor;

  const AnimatedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isEnabled = true,
    this.isSelected = false,
    this.backgroundColor,
    this.selectedColor,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPressed() {
    if (widget.isEnabled) {
      _controller.forward();
      _controller.reverse();
      widget.onPressed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ScaleTransition(
      scale: _scaleAnimation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? widget.selectedColor ?? Colors.blue.shade600
              : widget.backgroundColor ?? (isDark ? Colors.grey.shade800 : Colors.blue.shade100),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isSelected
                ? Colors.blue.shade600
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: widget.isSelected
              ? [
                  BoxShadow(
                    color: Colors.blue.shade300,
                    blurRadius: 8,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _onPressed,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                widget.label,
                style: TextStyle(
                  color: widget.isSelected ? Colors.white : (isDark ? Colors.grey.shade300 : Colors.black87),
                  fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
