import 'package:material_ui/material_ui.dart';

class ScanFramePainter extends CustomPainter {
  const ScanFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final frameWidth = size.width * 0.72;
    final frameHeight = frameWidth * 0.72;
    final left = (size.width - frameWidth) / 2;
    final top = (size.height - frameHeight) / 2;
    final rect = Rect.fromLTWH(left, top, frameWidth, frameHeight);
    final cornerLength = frameWidth * 0.17;

    final glowPaint = Paint()
      ..color = const Color(0xFF54E4E2).withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final linePaint = Paint()
      ..color = const Color(0xFF72F2E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final corners = <Path>[
      Path()
        ..moveTo(rect.left, rect.top + cornerLength)
        ..lineTo(rect.left, rect.top)
        ..lineTo(rect.left + cornerLength, rect.top),
      Path()
        ..moveTo(rect.right - cornerLength, rect.top)
        ..lineTo(rect.right, rect.top)
        ..lineTo(rect.right, rect.top + cornerLength),
      Path()
        ..moveTo(rect.right, rect.bottom - cornerLength)
        ..lineTo(rect.right, rect.bottom)
        ..lineTo(rect.right - cornerLength, rect.bottom),
      Path()
        ..moveTo(rect.left + cornerLength, rect.bottom)
        ..lineTo(rect.left, rect.bottom)
        ..lineTo(rect.left, rect.bottom - cornerLength),
    ];

    for (final path in corners) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant ScanFramePainter oldDelegate) => false;
}
