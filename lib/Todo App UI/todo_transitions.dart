import 'dart:async';

import 'package:flutter/material.dart';

/// The Todo app's own transition, the "curtain lift": the home screen's
/// gradient Progress panel rises up the screen and becomes the planner's
/// header. Its rounded shoulders roll from the top edge to the bottom edge,
/// and the day pills ride along inside it. Closing lowers the curtain back
/// into the panel.
///
/// The route is opaque and paints nothing itself; the planner choreographs
/// every layer from `ModalRoute.of(context).animation`.
PageRoute<T> tdCurtainRoute<T>(BuildContext context, Widget page) {
  final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return PageRouteBuilder<T>(
    opaque: true,
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 920),
    reverseTransitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 680),
    pageBuilder: (context, animation, secondary) => page,
    transitionsBuilder: (context, animation, secondary, child) => child,
  );
}

/// Pushes [route] and completes once it has been popped *and* its closing
/// animation has finished, so the screen beneath can stay hidden while the
/// curtain is still coming down.
Future<void> pushUntilGone(NavigatorState navigator, ModalRoute<void> route) {
  final done = Completer<void>();
  navigator.push(route);
  route.popped.then((_) {
    final animation = route.animation;
    if (animation == null || animation.status == AnimationStatus.dismissed) {
      if (!done.isCompleted) done.complete();
      return;
    }
    void listener(AnimationStatus status) {
      if (status != AnimationStatus.dismissed) return;
      animation.removeStatusListener(listener);
      if (!done.isCompleted) done.complete();
    }

    animation.addStatusListener(listener);
  });
  return done.future;
}

/// Where the curtain starts: the panel and its pills on the home screen.
class CurtainOrigin {
  const CurtainOrigin({required this.panel, required this.pillsTop});

  /// The panel's global rect.
  final Rect panel;

  /// The pills' top edge, measured from the panel's top.
  final double pillsTop;
}

Rect? globalRect(GlobalKey key) {
  final box = key.currentContext?.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// The phases of the curtain, each in 0..1, from the route's raw value.
class CurtainPhases {
  CurtainPhases(double t)
    : lift = _seg(t, 0, 0.72, const Cubic(0.36, 0, 0.1, 1)),
      ghost = 1 - _seg(t, 0, 0.26, Curves.easeOut),
      veil = _seg(t, 0.1, 0.5, Curves.easeInOut),
      chrome = _seg(t, 0.46, 0.88, const Cubic(0.2, 0, 0, 1)),
      body = _seg(t, 0.5, 1, const Cubic(0.16, 1, 0.3, 1));

  /// The panel's travel from origin to header.
  final double lift;

  /// The home panel's own text, fading as the curtain starts to move.
  final double ghost;

  /// The white page behind, covering the home screen.
  final double veil;

  /// Back, settings, the date and the add button.
  final double chrome;

  /// The task list rising in under the header.
  final double body;

  static const CurtainPhases done = _Done();

  static double _seg(double t, double a, double b, Curve c) =>
      c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
}

class _Done implements CurtainPhases {
  const _Done();

  @override
  double get lift => 1;
  @override
  double get ghost => 0;
  @override
  double get veil => 1;
  @override
  double get chrome => 1;
  @override
  double get body => 1;
}

/// The original elliptical shoulders, rolled from the top edge (as the home
/// panel) to the bottom edge (as the planner header) by [t].
BorderRadius curtainRadius(double t) {
  const r = Radius.elliptical(30, 40);
  final top = Radius.lerp(r, Radius.zero, t)!;
  final bottom = Radius.lerp(Radius.zero, r, t)!;
  return BorderRadius.only(
    topLeft: top,
    topRight: top,
    bottomLeft: bottom,
    bottomRight: bottom,
  );
}
