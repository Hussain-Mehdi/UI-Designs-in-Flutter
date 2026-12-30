import 'package:flutter/material.dart';

import 'money_style.dart';

/// Ledger roll: the next page unrolls from the top of the screen like a
/// statement feeding out of a printer, with a lit paper edge at the fold.
/// Going back rolls it up again.
Route<T> moneyLedgerRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 820),
    reverseTransitionDuration: const Duration(milliseconds: 560),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      if (MoneyMotion.reduced(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return LedgerRoll(animation: animation, child: child);
    },
  );
}

class LedgerRoll extends StatelessWidget {
  const LedgerRoll({super.key, required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = RepaintBoundary(child: child);
    final curve = CurvedAnimation(
      parent: animation,
      curve: MoneyMotion.emphasized,
      reverseCurve: Curves.easeInCubic,
    );
    return AnimatedBuilder(
      animation: curve,
      child: page,
      builder: (context, page) {
        final t = curve.value;
        if (animation.isCompleted) return page!;
        final h = MediaQuery.sizeOf(context).height;
        final edge = h * t;
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: ColoredBox(
                color: MoneyPalette.night.withValues(alpha: 0.75 * t),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: edge,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: h,
                  maxHeight: h,
                  // The page slides down slightly as it feeds out.
                  child: Transform.translate(
                    offset: Offset(0, -40 * (1 - t)),
                    child: page,
                  ),
                ),
              ),
            ),
            // The fold: a lit edge with a soft shadow beneath it.
            Positioned(
              left: 0,
              right: 0,
              top: edge - 2,
              height: 26,
              child: IgnorePointer(
                child: Opacity(
                  opacity: (1 - t) * 4 > 1 ? 1 : (1 - t) * 4,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFB9A8FF),
                          Color(0x806C4BFF),
                          Color(0x0007061A),
                        ],
                        stops: [0, 0.12, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Tab switch inside the home shell: the old tab sinks back and fades as the
/// new one rises into place (fade-through on the z-axis).
class MoneyFadeThrough extends StatelessWidget {
  const MoneyFadeThrough({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MoneyMotion.of(context, const Duration(milliseconds: 520)),
      switchInCurve: const Interval(0.35, 1, curve: MoneyMotion.emphasized),
      switchOutCurve: const Interval(0.55, 1, curve: Curves.easeIn),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(a),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
