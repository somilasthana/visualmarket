import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 36,
    this.showWordmark = true,
    this.wordmarkColor = AppColors.ink,
    this.light = false,
  });

  final double size;
  final bool showWordmark;
  final Color wordmarkColor;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _BrandMarkPainter(light: light),
          ),
          if (showWordmark) ...[
            SizedBox(width: size * 0.28),
            Text(
              'VisualMarket',
              style: GoogleFonts.manrope(
                color: wordmarkColor,
                fontSize: size * 0.58,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.light});

  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final plate = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.28),
    );
    canvas.drawRRect(
      plate,
      Paint()..color = light ? Colors.white.withValues(alpha: 0.12) : AppColors.navy,
    );

    final gold = Paint()..color = AppColors.gold;
    final base = size.height * 0.74;
    final barWidth = size.width * 0.12;
    final bars = <(double, double)>[
      (0.26, 0.20),
      (0.44, 0.32),
      (0.62, 0.46),
    ];
    for (final bar in bars) {
      final left = size.width * bar.$1;
      final top = base - size.height * bar.$2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, top, left + barWidth, base),
          Radius.circular(size.width * 0.03),
        ),
        gold,
      );
    }

    final line = Paint()
      ..color = light ? AppColors.goldSoft : AppColors.cream
      ..strokeWidth = size.width * 0.055
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.24, size.height * 0.58)
      ..lineTo(size.width * 0.40, size.height * 0.50)
      ..lineTo(size.width * 0.54, size.height * 0.40)
      ..lineTo(size.width * 0.76, size.height * 0.28);
    canvas.drawPath(path, line);
    canvas.drawCircle(
      Offset(size.width * 0.76, size.height * 0.28),
      size.width * 0.045,
      Paint()..color = light ? AppColors.goldSoft : AppColors.cream,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) =>
      oldDelegate.light != light;
}
