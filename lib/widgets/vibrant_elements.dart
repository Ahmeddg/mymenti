import 'package:flutter/material.dart';

class GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;

  const GradientButton({super.key, this.onPressed, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0072FF), // Deep Blue
            Color(0xFF00C6FF), // Bright Blue
            Color(0xFF8B5CF6), // Vibrant Purple
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
            offset: const Offset(0, 10),
            blurRadius: 20,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}

class BorderedGradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;

  const BorderedGradientButton({super.key, this.onPressed, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                colors: [Color(0xFF0072FF), Color(0xFF8B5CF6)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.white,
              borderRadius: BorderRadius.circular(27),
            ),
            child: Center(
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27)),
                  minimumSize: const Size(double.infinity, 60),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF003D7A),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PositionedShape extends StatelessWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final Color color;
  final double size;
  final double rotate;

  const PositionedShape({
    super.key,
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.color,
    required this.size,
    required this.rotate,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: rotate,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * 0.25),
          ),
        ),
      ),
    );
  }
}

class VibrantBackground extends StatelessWidget {
  final Widget child;
  final int seed;

  const VibrantBackground({super.key, required this.child, this.seed = 0});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final layouts = [
      [
        _ShapeData(top: -100, right: -50, size: 300, color: const Color(0xFF00C6FF), rotate: 0.4),
        _ShapeData(bottom: -80, left: -100, size: 400, color: const Color(0xFF8B5CF6), rotate: -0.2),
        _ShapeData(top: 200, left: -40, size: 150, color: const Color(0xFFF59E0B), rotate: 0.1),
      ],
      [
        _ShapeData(top: -50, left: -50, size: 350, color: const Color(0xFF10B981), rotate: -0.3),
        _ShapeData(bottom: -100, right: -100, size: 450, color: const Color(0xFF0072FF), rotate: 0.2),
        _ShapeData(bottom: 250, left: 30, size: 120, color: const Color(0xFFEF4444), rotate: 0.5),
      ],
      [
        _ShapeData(top: 150, right: -80, size: 300, color: const Color(0xFF8B5CF6), rotate: 0.6),
        _ShapeData(bottom: 100, left: -60, size: 280, color: const Color(0xFFF59E0B), rotate: -0.4),
        _ShapeData(top: -120, left: 100, size: 320, color: const Color(0xFF00C6FF), rotate: 0.1),
      ],
    ];

    final activeLayout = layouts[seed % layouts.length];

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
              : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          ...activeLayout.map((shape) => PositionedShape(
                top: shape.top,
                bottom: shape.bottom,
                left: shape.left,
                right: shape.right,
                size: shape.size,
                color: shape.color.withValues(alpha: isDark ? 0.08 : 0.05),
                rotate: shape.rotate,
              )),
          child,
        ],
      ),
    );
  }
}

class _ShapeData {
  final double? top, bottom, left, right;
  final double size;
  final Color color;
  final double rotate;

  _ShapeData({this.top, this.bottom, this.left, this.right, required this.size, required this.color, required this.rotate});
}

