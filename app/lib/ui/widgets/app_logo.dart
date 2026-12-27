import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The app mark and wordmark shown in the Home app bar.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size.square(32),
          painter: _EyePainter(
            background: theme.colorScheme.primary,
            foreground: theme.colorScheme.onPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'ViewTracker',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 23,
              color: AppColors.of(context).accent,
            ),
          ),
        ),
      ],
    );
  }
}

/// The launcher icon's eye with a play-button pupil, on a coloured disc.
///
/// The path is the one in `ic_launcher_foreground.xml`, which is drawn on a
/// 108 x 108 canvas and stays inside a 66-wide circle at its centre.
class _EyePainter extends CustomPainter {
  const _EyePainter({required this.background, required this.foreground});

  final Color background;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      size.shortestSide / 2,
      Paint()..color = background,
    );

    final paint = Paint()..color = foreground;
    final eye = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(26, 54)
      ..cubicTo(34, 39, 44, 33, 54, 33)
      ..cubicTo(64, 33, 74, 39, 82, 54)
      ..cubicTo(74, 69, 64, 75, 54, 75)
      ..cubicTo(44, 75, 34, 69, 26, 54)
      ..close()
      ..addOval(Rect.fromCircle(center: const Offset(54, 54), radius: 14));
    final play = Path()
      ..moveTo(50, 47)
      ..lineTo(50, 61)
      ..lineTo(61, 54)
      ..close();

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(size.shortestSide / 76)
      ..translate(-54, -54)
      ..drawPath(eye, paint)
      ..drawPath(play, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_EyePainter oldDelegate) =>
      background != oldDelegate.background ||
      foreground != oldDelegate.foreground;
}
