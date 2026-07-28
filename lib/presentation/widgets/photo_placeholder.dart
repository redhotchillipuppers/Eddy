import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';

/// Diagonal-striped placeholder standing in for spot photography.
class PhotoPlaceholder extends StatelessWidget {
  final String label;
  final double height;

  const PhotoPlaceholder({super.key, required this.label, this.height = 120});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: _StripePainter(a: c.surfaceRaised, b: c.bg),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label,
              style: EddyText.data(c).copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  final Color a;
  final Color b;

  _StripePainter({required this.a, required this.b});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = a);
    final paint = Paint()
      ..color = b
      ..strokeWidth = 8;
    // 45° stripes, 16px period.
    final span = size.width + size.height;
    for (double d = -size.height; d < span; d += 16) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.a != a || old.b != b;
}
