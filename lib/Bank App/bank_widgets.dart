import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Authoritative fintech color tokens for the Bank App.
class BankPalette {
  const BankPalette._();

  // Neutrals (Slate scale — crisp contrast, zero muddy grays).
  static const Color canvas = Color(0xFFF6F8FA);
  static const Color canvasAlt = Color(0xFFEEF2F6);
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color ink = Color(0xFF0F172A); // Slate 900
  static const Color inkSoft = Color(0xFF1E293B); // Slate 800
  static const Color textSecondary = Color(0xFF475569); // Slate 600
  static const Color textMuted = Color(0xFF64748B); // Slate 500
  static const Color textSubtle = Color(0xFF94A3B8); // Slate 400

  // Brand Accent (Institutional Teal-Emerald).
  static const Color brand = Color(0xFF0F766E); // Teal 700
  static const Color brandBright = Color(0xFF14B8A6); // Teal 500
  static const Color brandDark = Color(0xFF115E59); // Teal 800
  static const Color brandSurface = Color(0xFFF0FDFA); // Teal 50
  static const Color brandTint = Color(0xFFCCFBF1); // Teal 100
  static const Color brandBorder = Color(0xFF99F6E4); // Teal 200

  // Semantic accents.
  static const Color success = Color(0xFF059669); // Emerald 600
  static const Color successSurface = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFB45309); // Amber 700
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color danger = Color(0xFFBE123C); // Rose 700

  static List<BoxShadow> cardShadow({
    double blur = 20,
    double offsetY = 6,
    double alpha = 0.045,
  }) => [
    BoxShadow(
      color: ink.withValues(alpha: alpha),
      blurRadius: blur,
      offset: Offset(0, offsetY),
      spreadRadius: -2,
    ),
    BoxShadow(
      color: ink.withValues(alpha: alpha * 0.45),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> elevatedShadow({
    Color color = ink,
    double alpha = 0.16,
    double blur = 22,
    double offsetY = 10,
  }) => [
    BoxShadow(
      color: color.withValues(alpha: alpha),
      blurRadius: blur,
      offset: Offset(0, offsetY),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: color.withValues(alpha: alpha * 0.35),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
}

/// Disciplined enterprise typography scale with tabular numerals.
class BankTypography {
  const BankTypography._();

  static const TextStyle displayBalance = TextStyle(
    fontSize: 30,
    height: 1.12,
    fontWeight: FontWeight.w700,
    color: BankPalette.ink,
    letterSpacing: -1.0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle sheetTitle = TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: BankPalette.ink,
    letterSpacing: -0.4,
  );

  static const TextStyle receiptTitle = TextStyle(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: BankPalette.ink,
    letterSpacing: -0.7,
  );

  static const TextStyle metricValue = TextStyle(
    fontSize: 24,
    height: 1.18,
    fontWeight: FontWeight.w700,
    color: BankPalette.ink,
    letterSpacing: -0.6,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: BankPalette.ink,
    letterSpacing: -0.15,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: BankPalette.textSecondary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 13.5,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: BankPalette.ink,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: BankPalette.textMuted,
  );

  static const TextStyle microLabel = TextStyle(
    fontSize: 10.5,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: BankPalette.textMuted,
    letterSpacing: 0.75,
  );

  static const TextStyle button = TextStyle(
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );
}

/// Shared motion curves and durations calibrated for crisp fintech feel.
class BankMotion {
  const BankMotion._();

  /// Confident expo-out deceleration used by modern financial interfaces.
  static const Curve decelerate = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Clean settle with subtle physical precision (minimal overshoot).
  static const Curve emphasized = Cubic(0.2, 0.9, 0.25, 1.0);

  /// Crisp exit curve for collapsing overlays and dismissing sheets.
  static const Curve accelerate = Cubic(0.4, 0.0, 1.0, 1.0);

  static const Duration quick = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 300);
  static const Duration sheet = Duration(milliseconds: 360);
  static const Duration menuOpen = Duration(milliseconds: 480);
  static const Duration menuClose = Duration(milliseconds: 280);
  static const Duration pageEnter = Duration(milliseconds: 420);
  static const Duration pageExit = Duration(milliseconds: 280);
}

/// Formats a balance as `38,704.25$` matching the Bank App's signature format.
String formatBankCurrency(double value, {bool includeSign = false}) {
  final isNegative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final remaining = whole.length - i;
    buffer.write(whole[i]);
    if (remaining > 1 && (remaining - 1) % 3 == 0) {
      buffer.write(',');
    }
  }
  final prefix = isNegative ? '-' : (includeSign && value > 0 ? '+' : '');
  return '$prefix$buffer.${parts[1]}\$';
}

/// Tactile press-scale wrapper for precision buttons and interactive rows.
class BankPressScale extends StatefulWidget {
  const BankPressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.scaleDown = 0.94,
    this.enableHaptics = true,
    this.tooltip,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;
  final bool enableHaptics;
  final String? tooltip;

  @override
  State<BankPressScale> createState() => _BankPressScaleState();
}

class _BankPressScaleState extends State<BankPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    Widget content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
      onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.enableHaptics) {
                HapticFeedback.selectionClick();
              }
              widget.onTap?.call();
            },
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: Duration(milliseconds: _pressed ? 80 : 160),
        curve: _pressed ? Curves.easeOut : BankMotion.decelerate,
        child: widget.child,
      ),
    );

    if (widget.tooltip != null) {
      content = Tooltip(message: widget.tooltip!, child: content);
    }
    return content;
  }
}

/// Smoothly animates currency updates with tabular numerals and privacy fade.
class AnimatedBalanceText extends StatelessWidget {
  const AnimatedBalanceText({
    super.key,
    required this.value,
    required this.hidden,
    this.beginValue,
    this.duration = const Duration(milliseconds: 820),
    this.style,
  });

  final double value;
  final double? beginValue;
  final bool hidden;
  final Duration duration;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? BankTypography.displayBalance).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: BankMotion.decelerate,
      switchOutCurve: BankMotion.accelerate,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.14),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: hidden
          ? Text(
              '••,•••.••\$',
              key: const ValueKey('hidden-balance'),
              style: effectiveStyle.copyWith(letterSpacing: 1.4),
            )
          : TweenAnimationBuilder<double>(
              key: ValueKey('balance-${value.toStringAsFixed(2)}'),
              tween: Tween<double>(begin: beginValue ?? value, end: value),
              duration: duration,
              curve: BankMotion.decelerate,
              builder: (context, animatedValue, _) {
                return Text(
                  formatBankCurrency(animatedValue),
                  style: effectiveStyle,
                );
              },
            ),
    );
  }
}

/// Architectural balance gauge with graduated dial ticks & progress arc.
class WalletOrbPainter extends CustomPainter {
  WalletOrbPainter({required this.introProgress, required this.goalProgress});

  final double introProgress;
  final double goalProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = BankMotion.decelerate.transform(introProgress);
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.shortestSide / 2;

    // Outer whisper ring framing the instrument gauge.
    final outerRingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = BankPalette.border.withValues(alpha: 0.9 * eased);
    canvas.drawCircle(center, baseRadius + 24, outerRingPaint);

    // Subtle graduated dial ticks along the top arc.
    const startAngle = -math.pi * 0.88;
    const sweepTotal = math.pi * 0.76;
    const tickCount = 24;
    for (var i = 0; i <= tickCount; i++) {
      final t = i / tickCount;
      if (t > eased) break;
      final angle = startAngle + sweepTotal * t;
      final isMajor = i % 6 == 0;
      final innerR = baseRadius + (isMajor ? 15 : 17);
      final outerR = baseRadius + (isMajor ? 22 : 20);
      final tickPaint = Paint()
        ..strokeWidth = isMajor ? 1.5 : 1.0
        ..strokeCap = StrokeCap.round
        ..color =
            (t <= goalProgress ? BankPalette.brand : BankPalette.borderStrong)
                .withValues(alpha: (isMajor ? 0.55 : 0.35) * eased);
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * innerR,
          center.dy + math.sin(angle) * innerR,
        ),
        Offset(
          center.dx + math.cos(angle) * outerR,
          center.dy + math.sin(angle) * outerR,
        ),
        tickPaint,
      );
    }

    // Track arc hugging the orb perimeter.
    final arcRect = Rect.fromCircle(center: center, radius: baseRadius + 8);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..color = BankPalette.border.withValues(alpha: 0.85 * eased);
    canvas.drawArc(arcRect, startAngle, sweepTotal, false, trackPaint);

    // Filled institutional teal progress arc with endpoint dot.
    final fillProgress = (goalProgress * eased).clamp(0.0, 1.0);
    if (fillProgress > 0.01) {
      final sweep = sweepTotal * fillProgress;
      final progressPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [BankPalette.brandBright, BankPalette.brand],
        ).createShader(arcRect);
      canvas.drawArc(arcRect, startAngle, sweep, false, progressPaint);

      final endAngle = startAngle + sweep;
      final knobPos = Offset(
        center.dx + math.cos(endAngle) * (baseRadius + 8),
        center.dy + math.sin(endAngle) * (baseRadius + 8),
      );
      canvas.drawCircle(knobPos, 5.0, Paint()..color = BankPalette.white);
      canvas.drawCircle(knobPos, 3.2, Paint()..color = BankPalette.brand);
    }
  }

  @override
  bool shouldRepaint(covariant WalletOrbPainter oldDelegate) {
    return oldDelegate.introProgress != introProgress ||
        oldDelegate.goalProgress != goalProgress;
  }
}

/// Crisp semicircular guide rail displayed behind expanded radial actions.
class RadialTrackPainter extends CustomPainter {
  RadialTrackPainter({
    required this.progress,
    required this.radius,
    required this.centerOffsetY,
  });

  final double progress;
  final double radius;
  final double centerOffsetY;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final eased = BankMotion.decelerate.transform(progress.clamp(0.0, 1.0));
    final center = Offset(size.width / 2, centerOffsetY);
    final activeRadius = radius * (0.55 + 0.45 * eased);

    // Subtle elevated glass halo separating actions from content behind.
    final haloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              BankPalette.brand.withValues(alpha: 0.09 * eased),
              BankPalette.white.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: activeRadius + 48),
          );
    canvas.drawCircle(center, activeRadius + 48, haloPaint);

    // Precision hairline solid arc + faint secondary dashed inner arc.
    final outerRect = Rect.fromCircle(center: center, radius: activeRadius);
    final solidPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..color = BankPalette.borderStrong.withValues(alpha: 0.72 * eased);
    canvas.drawArc(outerRect, -math.pi, math.pi * eased, false, solidPaint);

    final innerRect = Rect.fromCircle(
      center: center,
      radius: activeRadius - 20,
    );
    final dashPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..color = BankPalette.brand.withValues(alpha: 0.22 * eased);
    const totalSegments = 20;
    final sweepTotal = math.pi * eased;
    final step = sweepTotal / totalSegments;
    for (var i = 0; i < totalSegments; i++) {
      canvas.drawArc(
        innerRect,
        -math.pi + i * step + step * 0.2,
        step * 0.5,
        false,
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RadialTrackPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.centerOffsetY != centerOffsetY;
  }
}

/// Stroke-drawn vector checkmark painter for confirmation states.
class AnimatedCheckmarkPainter extends CustomPainter {
  AnimatedCheckmarkPainter({
    required this.progress,
    this.color = BankPalette.brand,
    this.strokeWidth = 3.4,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.53)
      ..lineTo(size.width * 0.41, size.height * 0.76)
      ..lineTo(size.width * 0.84, size.height * 0.26);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    for (final metric in path.computeMetrics()) {
      final length = metric.length * progress.clamp(0.0, 1.0);
      canvas.drawPath(metric.extractPath(0, length), paint);
    }
  }

  @override
  bool shouldRepaint(covariant AnimatedCheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Restrained institutional sonar ring expansion behind the status badge.
class ConfirmationPulsePainter extends CustomPainter {
  ConfirmationPulsePainter({
    required this.progress,
    required this.orbRadius,
    this.color = BankPalette.brand,
  });

  final double progress;
  final double orbRadius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final center = Offset(size.width / 2, size.height / 2);

    for (var i = 0; i < 2; i++) {
      final local = ((progress - i * 0.2) / 0.8).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final eased = BankMotion.decelerate.transform(local);
      final radius = orbRadius + eased * (32 + i * 24);
      final alpha = (1.0 - eased) * (i == 0 ? 0.34 : 0.18);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 - (0.6 * eased)
        ..color = color.withValues(alpha: alpha);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ConfirmationPulsePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.orbRadius != orbRadius ||
        oldDelegate.color != color;
  }
}

/// Crisp custom-painted dashed divider for the transaction receipt.
class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    this.color = BankPalette.borderStrong,
    this.dashWidth = 6,
    this.dashSpace = 6,
    this.strokeWidth = 1.25,
  });

  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: strokeWidth + 2,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedLinePainter(
          color: color,
          dashWidth: dashWidth,
          dashSpace: dashSpace,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({
    required this.color,
    required this.dashWidth,
    required this.dashSpace,
    required this.strokeWidth,
  });

  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    var startX = 0.0;
    final y = size.height / 2;
    while (startX < size.width) {
      final endX = math.min(startX + dashWidth, size.width);
      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Clips crisp side semicircular notches into the receipt ticket card.
class TicketNotchClipper extends CustomClipper<Path> {
  TicketNotchClipper({
    this.notchY = 148,
    this.notchRadius = 10,
    this.topRadius = 32,
  });

  final double notchY;
  final double notchRadius;
  final double topRadius;

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, topRadius);
    path.quadraticBezierTo(0, 0, topRadius, 0);
    path.lineTo(size.width - topRadius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, topRadius);

    final safeNotchY = notchY.clamp(
      topRadius + notchRadius + 4,
      size.height - notchRadius - 4,
    );
    path.lineTo(size.width, safeNotchY - notchRadius);
    path.arcToPoint(
      Offset(size.width, safeNotchY + notchRadius),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.lineTo(0, safeNotchY + notchRadius);
    path.arcToPoint(
      Offset(0, safeNotchY - notchRadius),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant TicketNotchClipper oldClipper) {
    return oldClipper.notchY != notchY ||
        oldClipper.notchRadius != notchRadius ||
        oldClipper.topRadius != topRadius;
  }
}

/// Shared-axis elevation transition with subtle parallax slide + fade.
Route<T> createBankPageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: BankMotion.pageEnter,
    reverseTransitionDuration: BankMotion.pageExit,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final primary = CurvedAnimation(
        parent: animation,
        curve: BankMotion.decelerate,
        reverseCurve: BankMotion.accelerate,
      );
      final secondary = CurvedAnimation(
        parent: secondaryAnimation,
        curve: BankMotion.decelerate,
        reverseCurve: BankMotion.accelerate,
      );

      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(primary),
        child: FadeTransition(
          opacity: primary,
          child: ScaleTransition(
            scale: Tween<double>(begin: 1.0, end: 0.96).animate(secondary),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Displays a crisp floating toast notification in the enterprise Bank palette.
void showBankToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        backgroundColor: BankPalette.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: BankPalette.white.withValues(alpha: 0.08)),
        ),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: BankPalette.brandBright,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: BankTypography.bodyMedium.copyWith(
                  color: BankPalette.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
