import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'drone_model.dart';
import 'drone_widgets.dart';

/// Opens the part inspector and flies the camera to [part].
Future<void> showDronePartInspector(
  BuildContext context,
  DroneModel drone,
  DronePart part,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => DronePartInspector(drone: drone, initialPart: part),
  );
}

class DronePartInspector extends StatefulWidget {
  const DronePartInspector({
    super.key,
    required this.drone,
    required this.initialPart,
  });

  final DroneModel drone;
  final DronePart initialPart;

  @override
  State<DronePartInspector> createState() => _DronePartInspectorState();
}

class _DronePartInspectorState extends State<DronePartInspector>
    with TickerProviderStateMixin {
  static const Offset _overview = Offset(0.5, 0.5);

  late final AnimationController _camera = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  late DronePart _part = widget.initialPart;

  /// Camera move currently playing: from → to.
  double _fromScale = 1;
  double _toScale = 1;
  Offset _fromFocus = _overview;
  Offset _toFocus = _overview;
  bool _fromLocked = false;
  bool _toLocked = false;

  Timer? _intro;
  bool _reduced = false;

  DroneModel get drone => widget.drone;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = DroneMotion.reduced(context);
    _camera.duration = _reduced
        ? Duration.zero
        : const Duration(milliseconds: 1000);
    if (_reduced) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
    // Start on the whole drone, then glide into the requested part once the
    // sheet has settled.
    if (_intro == null && !_toLocked) {
      _intro = Timer(
        _reduced ? Duration.zero : const Duration(milliseconds: 380),
        () {
          if (mounted) _flyTo(_part);
        },
      );
    }
  }

  @override
  void dispose() {
    _intro?.cancel();
    _camera.dispose();
    _pulse.dispose();
    super.dispose();
  }

  double get _t => DroneMotion.emphasized.transform(_camera.value);

  /// Current scale, with a slight pull-back mid-move between two parts.
  double get _scale {
    final t = _t;
    final base = lerpDouble(_fromScale, _toScale, t)!;
    final dip = (_fromLocked && _toLocked) ? 0.55 : 0.0;
    return math.max(1, base - dip * math.sin(math.pi * t));
  }

  Offset get _focus => Offset.lerp(_fromFocus, _toFocus, _t)!;

  /// The hotspot fades out as a move starts and back in as it lands.
  double get _hotspot {
    final v = _camera.value;
    final out = _fromLocked ? (1 - v / 0.25).clamp(0.0, 1.0) : 0.0;
    final into = _toLocked ? ((v - 0.72) / 0.28).clamp(0.0, 1.0) : 0.0;
    return math.max(out, into);
  }

  void _flyTo(DronePart part) {
    final scale = _scale;
    final focus = _focus;
    final locked = _hotspot > 0.5;
    setState(() {
      _part = part;
      _fromScale = scale;
      _fromFocus = focus;
      _fromLocked = locked;
      _toScale = part.zoom;
      _toFocus = drone.parts[part] ?? _overview;
      _toLocked = true;
    });
    _camera.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final viewerHeight = math.min(300.0, media.size.height * 0.36);
    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
      decoration: const BoxDecoration(
        color: DronePalette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 10, 18, 18 + media.padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DronePalette.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _buildHeader(),
            const SizedBox(height: 16),
            SizedBox(height: viewerHeight, child: _buildViewer()),
            const SizedBox(height: 16),
            _buildPartChips(),
            const SizedBox(height: 18),
            _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Inside the ${drone.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: DronePalette.ink,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Tap a part to fly the camera to it',
                style: TextStyle(fontSize: 12.5, color: DronePalette.muted),
              ),
            ],
          ),
        ),
        DroneCircleButton(
          key: const ValueKey('drone-parts-close'),
          icon: Icons.close_rounded,
          semanticLabel: 'Close',
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }

  Widget _buildViewer() {
    final decodeWidth = math.min(drone.imageSize.width, 2000).round();
    return ClipRRect(
      key: const ValueKey('drone-part-viewer'),
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: const BoxDecoration(color: DronePalette.tile),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewport = constraints.biggest;
            final rect = _imageRect(viewport);
            final image = Positioned.fromRect(
              rect: rect,
              child: Image.asset(
                drone.image,
                fit: BoxFit.fill,
                cacheWidth: decodeWidth,
                filterQuality: FilterQuality.medium,
              ),
            );
            return AnimatedBuilder(
              animation: Listenable.merge([_camera, _pulse]),
              builder: (context, _) {
                final scale = _scale;
                final focus =
                    rect.topLeft +
                    Offset(_focus.dx * rect.width, _focus.dy * rect.height);
                final center = viewport.center(Offset.zero);
                final matrix = Matrix4.identity()
                  ..translateByDouble(center.dx, center.dy, 0, 1)
                  ..scaleByDouble(scale, scale, 1, 1)
                  ..translateByDouble(-focus.dx, -focus.dy, 0, 1);
                final hotspot = _hotspot;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BlueprintPainter(
                          scale: scale,
                          shift: center - focus * scale,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Transform(
                        transform: matrix,
                        child: Stack(children: [image]),
                      ),
                    ),
                    if (hotspot > 0)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _HotspotPainter(
                              reveal: hotspot,
                              pulse: _reduced ? 0.35 : _pulse.value,
                            ),
                          ),
                        ),
                      ),
                    if (hotspot > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: center.dy - 92,
                        child: Center(
                          child: Opacity(
                            opacity: hotspot,
                            child: Transform.translate(
                              offset: Offset(0, (1 - hotspot) * 10),
                              child: _PartLabel(
                                key: const ValueKey('drone-part-label'),
                                text:
                                    '${_part.shortName} · ${_part.specValue(drone)}',
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 14,
                      bottom: 12,
                      child: Text(
                        '${scale.toStringAsFixed(1)}×',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: DronePalette.muted.withValues(alpha: 0.9),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Rect _imageRect(Size viewport) {
    const pad = 22.0;
    final availW = viewport.width - pad * 2;
    final availH = viewport.height - pad * 2;
    final aspect = drone.imageSize.width / drone.imageSize.height;
    var w = availW;
    var h = w / aspect;
    if (h > availH) {
      h = availH;
      w = h * aspect;
    }
    return Rect.fromCenter(
      center: viewport.center(Offset.zero),
      width: w,
      height: h,
    );
  }

  Widget _buildPartChips() {
    return Row(
      children: [
        for (final part in DronePart.values) ...[
          if (part != DronePart.values.first) const SizedBox(width: 8),
          Expanded(
            child: _PartChip(
              key: ValueKey('drone-part-${part.name}'),
              part: part,
              selected: part == _part,
              onTap: () {
                if (part != _part || _camera.value < 1) _flyTo(part);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfo() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: DroneMotion.emphasized,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey(_part);
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: incoming
                ? const Interval(0.3, 1, curve: Curves.easeOut)
                : const Interval(0.5, 1),
          ),
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, incoming ? 0.12 : 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Column(
        key: ValueKey(_part),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _part.specLabel.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w800,
                        color: DronePalette.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _part.title,
                      key: const ValueKey('drone-part-title'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: DronePalette.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: DronePalette.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _part.specValue(drone),
                  key: const ValueKey('drone-part-value'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: DronePalette.accentDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _part.describe(drone),
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: Color(0xFF5E6672),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartChip extends StatelessWidget {
  const _PartChip({
    super.key,
    required this.part,
    required this.selected,
    required this.onTap,
  });

  final DronePart part;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : DronePalette.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: part.shortName,
      child: DronePressable(
        onTap: onTap,
        scale: 0.92,
        child: AnimatedContainer(
          duration: DroneMotion.medium,
          curve: DroneMotion.emphasized,
          height: 66,
          decoration: BoxDecoration(
            color: selected ? DronePalette.ink : DronePalette.tile,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              if (selected)
                BoxShadow(
                  color: DronePalette.ink.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ImageIcon(
                AssetImage(part.icon),
                size: 20,
                color: selected ? DronePalette.accent : DronePalette.accentDeep,
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: DroneMotion.quick,
                    style: DefaultTextStyle.of(context).style.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                    child: Text(part.shortName, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartLabel extends StatelessWidget {
  const _PartLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: DronePalette.ink,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Faint dot grid that pans and zooms with the camera, so moves read as
/// travelling across a technical drawing.
class _BlueprintPainter extends CustomPainter {
  _BlueprintPainter({required this.scale, required this.shift});

  final double scale;
  final Offset shift;

  @override
  void paint(Canvas canvas, Size size) {
    final step = 18.0 * scale;
    final paint = Paint()
      ..color = DronePalette.accentDeep.withValues(alpha: 0.13);
    final ox = shift.dx % step;
    final oy = shift.dy % step;
    final r = (1.1 * math.sqrt(scale)).clamp(1.0, 1.8);
    for (var x = ox; x < size.width; x += step) {
      for (var y = oy; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintPainter old) =>
      old.scale != scale || old.shift != shift;
}

/// Pulsing ring + scanner brackets locked on the viewport centre.
class _HotspotPainter extends CustomPainter {
  _HotspotPainter({required this.reveal, required this.pulse});

  final double reveal;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final ease = Curves.easeOutBack.transform(reveal);

    // Expanding pulse rings.
    for (final phase in [0.0, 0.5]) {
      final p = (pulse + phase) % 1;
      canvas.drawCircle(
        c,
        10 + 30 * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = DronePalette.accent.withValues(
            alpha: (1 - p) * 0.7 * reveal,
          ),
      );
    }

    // Core dot.
    canvas.drawCircle(
      c,
      9 * ease,
      Paint()..color = DronePalette.accent.withValues(alpha: 0.28 * reveal),
    );
    canvas.drawCircle(
      c,
      5.5 * ease,
      Paint()..color = Colors.white.withValues(alpha: reveal),
    );
    canvas.drawCircle(
      c,
      3.5 * ease,
      Paint()..color = DronePalette.accentDeep.withValues(alpha: reveal),
    );

    // Scanner brackets close in from wide to snug.
    final half = 64 - 18 * ease;
    const arm = 12.0;
    // Dark under-stroke + white stroke reads on light and dark parts alike.
    final under = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..color = DronePalette.ink.withValues(alpha: 0.35 * reveal);
    final bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: reveal);
    for (final paint in [under, bracket]) {
      for (final sx in [-1.0, 1.0]) {
        for (final sy in [-1.0, 1.0]) {
          final corner = c + Offset(sx * half, sy * half);
          canvas.drawLine(corner, corner + Offset(-sx * arm, 0), paint);
          canvas.drawLine(corner, corner + Offset(0, -sy * arm), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HotspotPainter old) =>
      old.reveal != reveal || old.pulse != pulse;
}
