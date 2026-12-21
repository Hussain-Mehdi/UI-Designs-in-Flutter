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

  // Hero surface: deep midnight bleeding into institutional teal. Used once
  // per screen (the wallet orb, the primary toggle) so it always reads as
  // "the" focal point on camera.
  static const Color midnight = Color(0xFF0A1220);
  static const Color midnightSoft = Color(0xFF14233A);
  static const RadialGradient heroOrbGradient = RadialGradient(
    center: Alignment(-0.35, -0.55),
    radius: 1.15,
    colors: [Color(0xFF1D4450), Color(0xFF10203A), Color(0xFF0A1220)],
    stops: [0.0, 0.55, 1.0],
  );
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14233A), Color(0xFF0A1220), Color(0xFF0F4C4A)],
    stops: [0.0, 0.6, 1.0],
  );

  // Category accents — muted, enterprise-safe hues for transaction types.
  static const Color amber = Color(0xFFD97706);
  static const Color amberSurface = Color(0xFFFFF7ED);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoSurface = Color(0xFFEEF2FF);
  static const Color rose = Color(0xFFE11D48);
  static const Color roseSurface = Color(0xFFFFF1F2);
  static const Color violet = Color(0xFF7C3AED);
  static const Color violetSurface = Color(0xFFF5F3FF);
  static const Color sky = Color(0xFF0284C7);
  static const Color skySurface = Color(0xFFF0F9FF);

  /// Celebration palette for confetti bursts.
  static const List<Color> celebration = [
    brandBright,
    Color(0xFF38BDF8),
    Color(0xFFFBBF24),
    Color(0xFFA78BFA),
    Color(0xFFF472B6),
    success,
  ];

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

  /// Cinematic in-out used for full-screen reveals (slow start, slow land).
  static const Curve reveal = Cubic(0.72, 0.0, 0.18, 1.0);

  /// Playful spring-like settle with a gentle overshoot for celebratory pops.
  static const Curve pop = Cubic(0.34, 1.56, 0.64, 1.0);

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
    this.duration = const Duration(milliseconds: 1400),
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
///
/// [bottomOffset] lifts the toast so it never covers a bottom CTA.
void showBankToast(
  BuildContext context,
  String message, {
  double bottomOffset = 18,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        margin: EdgeInsets.fromLTRB(20, 0, 20, bottomOffset),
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

// ---------------------------------------------------------------------------
// Signature motion primitives
// ---------------------------------------------------------------------------

/// Clips a child to a circle — drives the circular reveal page transition.
class CircleRevealClipper extends CustomClipper<Path> {
  CircleRevealClipper({required this.center, required this.radius});

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(covariant CircleRevealClipper oldClipper) =>
      oldClipper.center != center || oldClipper.radius != radius;
}

/// Full-screen circular reveal that blooms out of [origin] (a global point,
/// typically the centre of the button that was just tapped).
///
/// The incoming page also settles from a slight zoom, and the page below
/// recedes, which together read as the new screen "growing out of" the tap.
Route<T> createBankRevealRoute<T>(Widget page, {required Offset origin}) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 680),
    reverseTransitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: BankMotion.reveal,
        reverseCurve: BankMotion.accelerate.flipped,
      );
      return AnimatedBuilder(
        animation: curved,
        child: child,
        builder: (context, child) {
          final t = curved.value;
          final size = MediaQuery.sizeOf(context);
          final maxRadius = [
            Offset.zero,
            Offset(size.width, 0),
            Offset(0, size.height),
            Offset(size.width, size.height),
          ].map((corner) => (corner - origin).distance).reduce(math.max);
          final done = t >= 1.0;

          // Keep the same widget structure for every frame so the page's own
          // state (and its entrance animation) is never rebuilt mid-flight.
          return ClipPath(
            clipBehavior: done ? Clip.none : Clip.antiAlias,
            clipper: CircleRevealClipper(
              center: origin,
              radius: done ? maxRadius * 2 : maxRadius * t,
            ),
            child: Transform.scale(
              scale: 1.06 - 0.06 * t,
              alignment: Alignment(
                (origin.dx / size.width) * 2 - 1,
                (origin.dy / size.height) * 2 - 1,
              ),
              child: child,
            ),
          );
        },
      );
    },
  );
}

/// Primary CTA that morphs into a circular progress ring, then a checkmark,
/// before handing off — the "payment is processing" beat of the showcase.
///
/// [onCompleted] receives the button's global centre so the next screen can
/// reveal out of exactly that point.
class BankMorphButton extends StatefulWidget {
  const BankMorphButton({
    super.key,
    required this.label,
    required this.onCompleted,
    this.color = BankPalette.ink,
    this.gradient,
    this.height = 54,
    this.leadingIcon,
  });

  final String label;
  final ValueChanged<Offset> onCompleted;
  final Color color;
  final Gradient? gradient;
  final double height;
  final IconData? leadingIcon;

  @override
  State<BankMorphButton> createState() => _BankMorphButtonState();
}

class _BankMorphButtonState extends State<BankMorphButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );
  bool _started = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    if (_started) return;
    setState(() => _started = true);
    HapticFeedback.mediumImpact();
    _controller.forward().whenComplete(() {
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null || !box.hasSize
          ? Offset.zero
          : box.localToGlobal(box.size.center(Offset.zero));
      HapticFeedback.lightImpact();
      widget.onCompleted(origin);
    });
  }

  @override
  Widget build(BuildContext context) {
    final morph = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: BankMotion.emphasized),
    );
    final labelFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.14, curve: Curves.easeOut),
    );
    final spin = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.8, curve: Curves.easeInOut),
    );
    final check = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.76, 0.98, curve: BankMotion.decelerate),
    );

    return BankPressScale(
      onTap: _started ? null : _start,
      scaleDown: 0.97,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fullWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 280.0;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final m = morph.value;
              final width = fullWidth + (widget.height - fullWidth) * m;
              final radius = 16 + (widget.height / 2 - 16) * m;
              final checkScale =
                  0.6 + 0.4 * BankMotion.pop.transform(check.value);

              return SizedBox(
                width: fullWidth,
                height: widget.height,
                child: Center(
                  child: Container(
                    width: width,
                    height: widget.height,
                    decoration: BoxDecoration(
                      color: widget.gradient == null ? widget.color : null,
                      gradient: widget.gradient,
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: BankPalette.elevatedShadow(
                        color: widget.color,
                        alpha: 0.24 + 0.12 * m,
                        blur: 22 + 10 * m,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (labelFade.value < 1)
                          Opacity(
                            opacity: 1 - labelFade.value,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.leadingIcon != null) ...[
                                      Icon(
                                        widget.leadingIcon,
                                        color: BankPalette.white,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Text(
                                      widget.label,
                                      maxLines: 1,
                                      style: BankTypography.button.copyWith(
                                        color: BankPalette.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (_started && check.value < 1)
                          Opacity(
                            opacity: (1 - check.value).clamp(0.0, 1.0),
                            child: CustomPaint(
                              size: Size.square(widget.height * 0.56),
                              painter: _SpinnerArcPainter(
                                progress: spin.value,
                                appear: m,
                              ),
                            ),
                          ),
                        if (check.value > 0)
                          Transform.scale(
                            scale: checkScale,
                            child: SizedBox.square(
                              dimension: widget.height * 0.46,
                              child: CustomPaint(
                                painter: AnimatedCheckmarkPainter(
                                  progress: check.value,
                                  color: BankPalette.white,
                                  strokeWidth: 3,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SpinnerArcPainter extends CustomPainter {
  _SpinnerArcPainter({required this.progress, required this.appear});

  final double progress;
  final double appear;

  @override
  void paint(Canvas canvas, Size size) {
    if (appear <= 0.05) return;
    final rect = Offset.zero & size;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = BankPalette.white.withValues(alpha: 0.16 * appear);
    canvas.drawCircle(rect.center, size.width / 2, track);

    // Two full turns with a breathing sweep, like a native activity ring.
    final start = -math.pi / 2 + progress * math.pi * 4;
    final sweep = math.pi * (0.35 + 0.9 * math.sin(progress * math.pi).abs());
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = BankPalette.white.withValues(alpha: appear);
    canvas.drawArc(rect, start, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _SpinnerArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.appear != appear;
}

/// One-shot confetti burst. Physics is deterministic (seeded) so every take of
/// the reel looks identical.
class BankConfettiPainter extends CustomPainter {
  BankConfettiPainter({
    required this.progress,
    this.origin = const Alignment(0, 0),
    this.colors = BankPalette.celebration,
    this.count = 46,
    this.seed = 11,
  });

  final double progress;
  final Alignment origin;
  final List<Color> colors;
  final int count;
  final int seed;

  static const double _seconds = 1.7;
  static const double _gravity = 520;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final rng = math.Random(seed);
    final start = origin.alongSize(size);
    final time = progress * _seconds;
    final fade = 1 - ((progress - 0.62) / 0.38).clamp(0.0, 1.0);

    for (var i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * math.pi * 1.35;
      final speed = 380 + rng.nextDouble() * 460;
      final pieceSize = 4.0 + rng.nextDouble() * 5;
      final spin = (rng.nextDouble() - 0.5) * 14;
      final isDot = rng.nextDouble() < 0.35;
      final color = colors[i % colors.length];

      // Air drag: velocity decays exponentially, gravity pulls down.
      const drag = 2.6;
      final travel = (1 - math.exp(-drag * time)) / drag;
      final position =
          start +
          Offset(
            math.cos(angle) * speed * travel,
            math.sin(angle) * speed * travel + 0.5 * _gravity * time * time,
          );

      final paint = Paint()..color = color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(spin * time);
      if (isDot) {
        canvas.drawCircle(Offset.zero, pieceSize * 0.45, paint);
      } else {
        // Flip on one axis to fake a 3D tumbling ribbon.
        final flip = math.cos(spin * time * 1.7).abs().clamp(0.25, 1.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: pieceSize * 1.6,
              height: pieceSize * 0.7 * flip,
            ),
            const Radius.circular(1.2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BankConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Diagonal light sweep that glides across a circular surface once.
class OrbSheenPainter extends CustomPainter {
  OrbSheenPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    final travel = -1.4 + 2.8 * progress;
    final shader = LinearGradient(
      begin: Alignment(travel - 0.6, -1),
      end: Alignment(travel + 0.6, 1),
      colors: [
        BankPalette.white.withValues(alpha: 0.0),
        BankPalette.white.withValues(alpha: 0.13),
        BankPalette.white.withValues(alpha: 0.0),
      ],
      stops: const [0.3, 0.5, 0.7],
    ).createShader(rect);
    canvas.drawRect(rect, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant OrbSheenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Fades and lifts its child into place once, after an optional [delay].
class BankEntrance extends StatelessWidget {
  const BankEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offsetY = 18,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    final total = delay + duration;
    final startFraction = total.inMicroseconds == 0
        ? 0.0
        : delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      child: child,
      builder: (context, raw, child) {
        final local = startFraction >= 1
            ? raw
            : ((raw - startFraction) / (1 - startFraction)).clamp(0.0, 1.0);
        final t = BankMotion.decelerate.transform(local);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Floating "+120.00$" chip that rises off the balance and dissolves.
/// Give it a new key for every event to replay it.
class BankDeltaChip extends StatelessWidget {
  const BankDeltaChip({super.key, required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final incoming = amount >= 0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 2000),
      builder: (context, t, _) {
        final appear = BankMotion.pop.transform((t / 0.22).clamp(0.0, 1.0));
        final rise = BankMotion.decelerate.transform(t);
        final fade = 1 - ((t - 0.7) / 0.3).clamp(0.0, 1.0);
        if (fade <= 0) return const SizedBox.shrink();
        return Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -46 * rise),
            child: Transform.scale(
              scale: 0.6 + 0.4 * appear,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: incoming ? BankPalette.brandBright : BankPalette.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: BankPalette.elevatedShadow(
                    color: incoming ? BankPalette.brand : BankPalette.ink,
                    alpha: 0.3,
                    blur: 16,
                    offsetY: 6,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      incoming
                          ? Icons.south_west_rounded
                          : Icons.north_east_rounded,
                      size: 12,
                      color: incoming ? BankPalette.midnight : BankPalette.ink,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatBankCurrency(amount, includeSign: true),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: incoming
                            ? BankPalette.midnight
                            : BankPalette.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
