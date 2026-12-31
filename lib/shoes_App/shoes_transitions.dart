import 'package:flutter/material.dart';

import 'shoes_style.dart';

/// Opens [page] by growing the tapped row's white card, from [origin] (the
/// row's global rect), into the full screen. The corners straighten as it
/// grows, the list dims behind it, and the page's content fades in once the
/// card is large enough to hold it. [preview], the row's own content, rides
/// in the card's corner and fades out as the page fades in, so the tapped
/// shoe never blinks away. Back shrinks the page into the same row.
Route<T> shoeExpandRoute<T>(Widget page, Rect origin, {Widget? preview}) =>
    PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 620),
      reverseTransitionDuration: const Duration(milliseconds: 520),
      // An opaque route still shows the list during the transition; it only
      // hides it once the card has filled the screen.
      pageBuilder: (context, _, _) => page,
      transitionsBuilder: (context, animation, _, child) {
        if (ShoeMotion.reduced(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        return ExpandReveal(
          animation: animation,
          origin: origin,
          preview: preview,
          child: child,
        );
      },
    );

class ExpandReveal extends StatelessWidget {
  const ExpandReveal({
    super.key,
    required this.animation,
    required this.origin,
    this.preview,
    required this.child,
  });

  final Animation<double> animation;
  final Rect origin;
  final Widget? preview;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: const Cubic(0.3, 0, 0, 1),
      reverseCurve: const Cubic(0.3, 0, 0, 1).flipped,
    );
    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        final t = curved.value;
        final size = MediaQuery.sizeOf(context);
        final rect = Rect.lerp(origin, Offset.zero & size, t)!;
        final radius = 16 * (1 - t);
        // The row's content hands over to the page's while the card grows.
        // Both follow the card's size, so opening and closing mirror.
        final rowFade = Curves.easeOut.transform((t / 0.4).clamp(0.0, 1.0));
        final content = Curves.easeIn.transform(
          ((t - 0.3) / 0.5).clamp(0.0, 1.0),
        );
        return Stack(
          children: [
            // The list behind dims as the card takes over.
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: ShoePalette.cartPanel.withValues(alpha: 0.28 * t),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: rect,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ShoePalette.page,
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: [
                    BoxShadow(
                      color: ShoePalette.navy.withValues(alpha: 0.18 * (1 - t)),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  // The page keeps its full-screen layout and is uncovered
                  // through the growing card, so nothing reflows mid-flight.
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      OverflowBox(
                        alignment: Alignment.topLeft,
                        minWidth: size.width,
                        maxWidth: size.width,
                        minHeight: size.height,
                        maxHeight: size.height,
                        child: Transform.translate(
                          offset: -rect.topLeft,
                          child: Opacity(opacity: content, child: child),
                        ),
                      ),
                      if (preview != null && rowFade < 1)
                        Positioned(
                          left: 0,
                          top: 0,
                          width: origin.width,
                          height: origin.height,
                          child: IgnorePointer(
                            child: Opacity(
                              opacity: 1 - rowFade,
                              child: Material(
                                type: MaterialType.transparency,
                                child: preview,
                              ),
                            ),
                          ),
                        ),
                    ],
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
