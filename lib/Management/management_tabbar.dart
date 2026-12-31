import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'management_style.dart';

/// A floating tab bar in the style of iOS Liquid Glass, light variant: a
/// frosted white slab over the page with navy symbols.
///
/// The bar blurs and saturates whatever scrolls beneath it and catches light
/// along its rim. The selection is a glass lens that springs between tabs,
/// stretching with its speed. Dragging along the bar slides the lens, which
/// swells while held, and releasing snaps it to the nearest tab.
class MgmtGlassTabBar extends StatefulWidget {
  const MgmtGlassTabBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onPick,
    this.height = 64,
  });

  final List<(String, IconData)> items;
  final int selected;
  final ValueChanged<int> onPick;
  final double height;

  @override
  State<MgmtGlassTabBar> createState() => _MgmtGlassTabBarState();
}

class _MgmtGlassTabBarState extends State<MgmtGlassTabBar>
    with SingleTickerProviderStateMixin {
  /// Lens position in tab units: 0 is the first tab, 1 the second, ...
  late final AnimationController _pos = AnimationController.unbounded(
    vsync: this,
    value: widget.selected.toDouble(),
  );
  bool _held = false;

  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 27,
  );

  @override
  void didUpdateWidget(MgmtGlassTabBar old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected && !_held) {
      _settle(widget.selected, 0);
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  void _settle(int target, double velocity) {
    if (MgmtMotion.reduced(context)) {
      _pos.value = target.toDouble();
      return;
    }
    _pos.animateWith(
      SpringSimulation(_spring, _pos.value, target.toDouble(), velocity),
    );
  }

  void _pick(int i) {
    if (i != widget.selected) HapticFeedback.selectionClick();
    widget.onPick(i);
    _settle(i, _pos.velocity);
  }

  int get _last => widget.items.length - 1;

  void _dragStart(DragStartDetails _) {
    _pos.stop();
    setState(() => _held = true);
  }

  void _dragUpdate(DragUpdateDetails d, double itemW) {
    // Rubber-band a little past either end, like a native slider.
    final next = _pos.value + d.delta.dx / itemW;
    final over = next < 0 ? next : (next > _last ? next - _last : 0.0);
    _pos.value = next - over * 0.6;
    final nearest = _pos.value.round().clamp(0, _last);
    if (nearest != widget.selected) {
      HapticFeedback.selectionClick();
      widget.onPick(nearest);
    }
  }

  void _dragEnd(DragEndDetails d, double itemW) {
    setState(() => _held = false);
    final v = d.primaryVelocity ?? 0;
    final projected = _pos.value + v / itemW * 0.12;
    final target = projected.round().clamp(0, _last);
    widget.onPick(target);
    _settle(target, v / itemW);
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final r = BorderRadius.circular(h / 2);
    return LayoutBuilder(
      builder: (context, box) {
        final itemW = box.maxWidth / widget.items.length;
        return GestureDetector(
          onHorizontalDragStart: _dragStart,
          onHorizontalDragUpdate: (d) => _dragUpdate(d, itemW),
          onHorizontalDragEnd: (d) => _dragEnd(d, itemW),
          child: SizedBox(
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Soft contact shadow under the glass.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: r,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x2E0A3E7B),
                          blurRadius: 30,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                  ),
                ),
                // The glass slab: saturate, blur, tint, then light the rim.
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: r,
                    child: BackdropFilter(
                      filter: ui.ImageFilter.compose(
                        outer: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                        inner: const ColorFilter.matrix(_saturate),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: r,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.72),
                              Colors.white.withValues(alpha: 0.56),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _RimPainter(radius: h / 2)),
                  ),
                ),
                // The lens.
                AnimatedBuilder(
                  animation: _pos,
                  builder: (context, _) {
                    final speed = _held ? 0.0 : _pos.velocity.abs();
                    final stretch = 1 + math.min(speed * 0.045, 0.38);
                    final swell = _held ? 1.14 : 1.0;
                    final w = (itemW - 10) * stretch * swell;
                    final lh = (h - 10) * swell / math.sqrt(stretch);
                    final cx = (_pos.value + 0.5) * itemW;
                    return Positioned(
                      left: cx - w / 2,
                      top: (h - lh) / 2,
                      width: w,
                      height: lh,
                      child: IgnorePointer(child: _Lens(lifted: _held)),
                    );
                  },
                ),
                Row(
                  children: [
                    for (final (i, (label, icon)) in widget.items.indexed)
                      Expanded(
                        child: GestureDetector(
                          key: ValueKey('mgmt-tab-$i'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _pick(i),
                          child: AnimatedBuilder(
                            animation: _pos,
                            builder: (context, _) {
                              // Items under the lens take the tint.
                              final near = (1 - (_pos.value - i).abs()).clamp(
                                0.0,
                                1.0,
                              );
                              return _TabItem(
                                label: label,
                                icon: icon,
                                focus: near,
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Boosts saturation so colors behind the glass glow through, as on iOS.
const List<double> _saturate = [
  1.55, -0.45, -0.1, 0, 0, //
  -0.15, 1.25, -0.1, 0, 0, //
  -0.15, -0.45, 1.6, 0, 0, //
  0, 0, 0, 1, 0, //
];

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.focus,
  });

  final String label;
  final IconData icon;

  /// 1 when the lens sits on this item, 0 when it is a tab away.
  final double focus;

  @override
  Widget build(BuildContext context) {
    final color = Color.lerp(
      MgmtPalette.navy.withValues(alpha: 0.5),
      MgmtPalette.navy,
      focus,
    )!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.scale(
          scale: 1 + 0.08 * focus,
          child: Icon(icon, size: 23, color: color),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontWeight: focus > 0.5 ? FontWeight.w700 : FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

/// The selection lens: a brighter pane of glass with its own rim.
class _Lens extends StatelessWidget {
  const _Lens({required this.lifted});

  final bool lifted;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final radius = box.maxHeight / 2;
        return AnimatedContainer(
          duration: MgmtMotion.of(context, MgmtMotion.quick),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                MgmtPalette.navy.withValues(alpha: lifted ? 0.16 : 0.11),
                MgmtPalette.navy.withValues(alpha: lifted ? 0.10 : 0.06),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: MgmtPalette.navy.withValues(alpha: lifted ? 0.16 : 0.06),
                blurRadius: lifted ? 18 : 10,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _RimPainter(radius: radius, strength: lifted ? 1.3 : 1),
          ),
        );
      },
    );
  }
}

/// Specular rim: bright along the top-left, faint at the sides and a soft
/// return glow on the bottom-right, the way light wraps thick glass.
class _RimPainter extends CustomPainter {
  const _RimPainter({required this.radius, this.strength = 1});

  final double radius;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(radius),
    );
    double a(double v) => (v * strength).clamp(0.0, 1.0);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: a(0.6)),
          Colors.white.withValues(alpha: a(0.08)),
          Colors.white.withValues(alpha: a(0.05)),
          Colors.white.withValues(alpha: a(0.32)),
        ],
        stops: const [0, 0.35, 0.65, 1],
      ).createShader(rect);
    canvas.drawRRect(rr, rim);
    // A hairline so the white glass still reads against a white page.
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = MgmtPalette.navy.withValues(alpha: a(0.08)),
    );

    // A thin inner sheen just under the top edge.
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [
          Colors.white.withValues(alpha: a(0.14)),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(rect);
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.08, 0, size.width * 0.84, size.height / 2),
      sheen,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius || old.strength != strength;
}

/// Tab icons in the SF Symbols style used by native iOS tab bars.
const List<(String, IconData)> mgmtTabs = [
  ('Home', CupertinoIcons.house_fill),
  ('Meetings', CupertinoIcons.calendar),
  ('Profile', CupertinoIcons.person_crop_circle_fill),
];
