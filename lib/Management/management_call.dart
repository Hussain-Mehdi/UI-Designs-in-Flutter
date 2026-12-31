import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_model.dart';
import 'management_style.dart';

/// A meeting call: teammates in a grid with the speaker ringed and their
/// voice drawn as bars, your own view in a corner you can drag, and glass
/// controls for mic, camera, reactions and leaving.
class CallPage extends StatefulWidget {
  const CallPage({super.key, required this.meetingId});

  final String meetingId;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> with TickerProviderStateMixin {
  late final Meeting _m = MgmtStore.meetings.value.firstWhere(
    (m) => m.id == widget.meetingId,
  );
  late final List<Person> _others = [
    for (final id in _m.attendees)
      if (id != me.id) personById(id),
  ];
  late final AnimationController _voice = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Timer? _clock;
  Timer? _turns;
  int _seconds = 0;
  int _speaker = 0;
  bool _mic = true;
  bool _cam = true;
  final List<_Reaction> _reactions = [];
  int _reactionId = 0;

  /// The self view's corner: 0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right.
  int _corner = 3;
  Offset? _drag;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MgmtMotion.reduced(context)) {
      _voice.stop();
      _turns?.cancel();
      _turns = null;
    } else if (_turns == null) {
      _voice.repeat();
      _turns = Timer.periodic(const Duration(milliseconds: 2600), (_) {
        if (mounted && _others.isNotEmpty) {
          setState(() => _speaker = (_speaker + 1) % _others.length);
        }
      });
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _turns?.cancel();
    _voice.dispose();
    for (final r in _reactions) {
      r.controller.dispose();
    }
    super.dispose();
  }

  String get _time {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _react() {
    HapticFeedback.lightImpact();
    if (MgmtMotion.reduced(context)) return;
    const emojis = ['👏', '🎉', '👍', '❤️'];
    final c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    final r = _Reaction(
      id: _reactionId++,
      emoji: emojis[_reactionId % emojis.length],
      controller: c,
      sway: (_reactionId % 3 - 1) * 0.6,
    );
    setState(() => _reactions.add(r));
    c.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _reactions.remove(r));
      c.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: MgmtPalette.callBg,
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: pad.top + 6),
              _TopBar(meeting: _m, time: _time, count: _m.attendees.length),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: _Grid(
                    people: _others,
                    speaker: _speaker,
                    voice: _voice,
                  ),
                ),
              ),
              SizedBox(height: pad.bottom + 104),
            ],
          ),
          // Your own view, dragged between corners.
          _selfView(size, pad),
          // Floating reactions.
          for (final r in _reactions)
            AnimatedBuilder(
              animation: r.controller,
              builder: (context, _) {
                final t = r.controller.value;
                return Positioned(
                  left: size.width / 2 - 20 + math.sin(t * 6) * 30 * r.sway,
                  bottom: pad.bottom + 100 + t * size.height * 0.45,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: (1 - t).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale:
                            0.8 +
                            0.8 *
                                Curves.easeOutBack.transform(
                                  math.min(t * 3, 1),
                                ),
                        child: Text(
                          r.emoji,
                          style: const TextStyle(fontSize: 34),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          Positioned(
            left: 20,
            right: 20,
            bottom: pad.bottom + 18,
            child: _Controls(
              mic: _mic,
              cam: _cam,
              onMic: () {
                HapticFeedback.selectionClick();
                setState(() => _mic = !_mic);
              },
              onCam: () {
                HapticFeedback.selectionClick();
                setState(() => _cam = !_cam);
              },
              onReact: _react,
              onLeave: () {
                HapticFeedback.mediumImpact();
                Navigator.of(context).maybePop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _selfView(Size size, EdgeInsets pad) {
    const w = 96.0, h = 132.0, m = 16.0;
    final top = pad.top + 70;
    final bottom = size.height - pad.bottom - 104 - h - 8;
    final spots = [
      Offset(m, top),
      Offset(size.width - w - m, top),
      Offset(m, bottom),
      Offset(size.width - w - m, bottom),
    ];
    final at = _drag ?? spots[_corner];
    return AnimatedPositioned(
      duration: _drag != null
          ? Duration.zero
          : MgmtMotion.of(context, const Duration(milliseconds: 420)),
      curve: const Cubic(0.3, 1.3, 0.5, 1),
      left: at.dx,
      top: at.dy,
      width: w,
      height: h,
      child: GestureDetector(
        key: const ValueKey('mgmt-call-self'),
        onPanStart: (_) => setState(() => _drag = spots[_corner]),
        onPanUpdate: (d) => setState(() => _drag = _drag! + d.delta),
        onPanEnd: (_) {
          final c = _drag! + const Offset(w / 2, h / 2);
          var best = 0;
          for (var i = 1; i < 4; i++) {
            final a = spots[i] + const Offset(w / 2, h / 2);
            final b = spots[best] + const Offset(w / 2, h / 2);
            if ((a - c).distance < (b - c).distance) best = i;
          }
          HapticFeedback.selectionClick();
          setState(() {
            _corner = best;
            _drag = null;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white24, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: AnimatedSwitcher(
              duration: MgmtMotion.of(context, MgmtMotion.medium),
              child: _cam
                  ? Image.asset(
                      me.photo!,
                      key: const ValueKey('cam-on'),
                      fit: BoxFit.cover,
                      width: w,
                      height: h,
                      cacheWidth: 300,
                    )
                  : Container(
                      key: const ValueKey('cam-off'),
                      color: MgmtPalette.deep,
                      alignment: Alignment.center,
                      child: const Avatar(person: me, size: 52),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Reaction {
  _Reaction({
    required this.id,
    required this.emoji,
    required this.controller,
    required this.sway,
  });

  final int id;
  final String emoji;
  final AnimationController controller;
  final double sway;
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.meeting,
    required this.time,
    required this.count,
  });

  final Meeting meeting;
  final String time;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('mgmt-call-back'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meeting.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '$count people',
                  style: const TextStyle(fontSize: 12, color: Colors.white60),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: MgmtPalette.live,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  time,
                  key: const ValueKey('mgmt-call-timer'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFeatures: [ui.FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({
    required this.people,
    required this.speaker,
    required this.voice,
  });

  final List<Person> people;
  final int speaker;
  final Animation<double> voice;

  @override
  Widget build(BuildContext context) {
    if (people.isEmpty) {
      return const Center(
        child: Text(
          'Waiting for others to join…',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
    // One or two people share the screen top to bottom; more form a grid.
    final cols = people.length <= 2 ? 1 : 2;
    final rows = (people.length / cols).ceil();
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        final h = math.min(
          (box.maxHeight - gap * (rows - 1)) / rows,
          cols == 1 ? w * 1.2 : w * 1.35,
        );
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          alignment: WrapAlignment.center,
          children: [
            for (final (i, p) in people.indexed)
              MgmtEntrance(
                delay: Duration(milliseconds: 200 + 80 * i),
                offset: const Offset(0, 0),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.85, end: 1),
                  duration: MgmtMotion.of(
                    context,
                    Duration(milliseconds: 500 + 80 * i),
                  ),
                  curve: Curves.easeOutBack,
                  builder: (context, s, child) =>
                      Transform.scale(scale: s, child: child),
                  child: SizedBox(
                    width: w,
                    height: h,
                    child: _Tile(
                      person: p,
                      speaking: i == speaker,
                      muted: i % 3 == 2,
                      voice: voice,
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

class _Tile extends StatelessWidget {
  const _Tile({
    required this.person,
    required this.speaking,
    required this.muted,
    required this.voice,
  });

  final Person person;
  final bool speaking;
  final bool muted;
  final Animation<double> voice;

  @override
  Widget build(BuildContext context) {
    final photo = person.photo;
    return AnimatedContainer(
      key: ValueKey('mgmt-call-tile-${person.id}'),
      duration: MgmtMotion.of(context, MgmtMotion.medium),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: speaking ? const Color(0xFF7FB2FF) : Colors.transparent,
          width: 3,
        ),
        boxShadow: speaking
            ? [
                BoxShadow(
                  color: const Color(0xFF7FB2FF).withValues(alpha: 0.4),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photo != null)
              Image.asset(photo, fit: BoxFit.cover, cacheWidth: 400)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      person.color,
                      Color.lerp(person.color, Colors.black, 0.45)!,
                    ],
                  ),
                ),
                child: Center(child: Avatar(person: person, size: 64)),
              ),
            // Shade under the name label.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x99000000)],
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      person.first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (muted)
                    const Icon(
                      Icons.mic_off_rounded,
                      size: 16,
                      color: Colors.white70,
                    )
                  else
                    _VoiceBars(active: speaking, voice: voice),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three bars that bounce with the speaker's voice.
class _VoiceBars extends StatelessWidget {
  const _VoiceBars({required this.active, required this.voice});

  final bool active;
  final Animation<double> voice;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: voice,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              margin: const EdgeInsets.only(left: 2),
              width: 3,
              height: active
                  ? 5 +
                        9 *
                            (0.5 +
                                0.5 *
                                    math.sin(
                                      voice.value * math.pi * 2 * (i + 1.3) + i,
                                    ))
                  : 4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.mic,
    required this.cam,
    required this.onMic,
    required this.onCam,
    required this.onReact,
    required this.onLeave,
  });

  final bool mic;
  final bool cam;
  final VoidCallback onMic;
  final VoidCallback onCam;
  final VoidCallback onReact;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _RoundButton(
                key: const ValueKey('mgmt-call-mic'),
                icon: mic ? Icons.mic_rounded : Icons.mic_off_rounded,
                on: mic,
                onTap: onMic,
              ),
              _RoundButton(
                key: const ValueKey('mgmt-call-cam'),
                icon: cam ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                on: cam,
                onTap: onCam,
              ),
              _RoundButton(
                key: const ValueKey('mgmt-call-react'),
                icon: Icons.emoji_emotions_rounded,
                on: true,
                onTap: onReact,
              ),
              _RoundButton(
                key: const ValueKey('mgmt-call-leave'),
                icon: Icons.call_end_rounded,
                on: true,
                color: MgmtPalette.live,
                wide: true,
                onTap: onLeave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.on,
    required this.onTap,
    this.color,
    this.wide = false,
  });

  final IconData icon;
  final bool on;
  final VoidCallback onTap;
  final Color? color;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final bg =
        color ?? (on ? Colors.white.withValues(alpha: 0.14) : Colors.white);
    final fg = color != null
        ? Colors.white
        : on
        ? Colors.white
        : MgmtPalette.callBg;
    return MgmtPressable(
      scale: 0.88,
      onTap: onTap,
      child: AnimatedContainer(
        duration: MgmtMotion.of(context, MgmtMotion.quick),
        width: wide ? 66 : 50,
        height: 50,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(25),
        ),
        child: AnimatedSwitcher(
          duration: MgmtMotion.of(context, MgmtMotion.quick),
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: Icon(icon, key: ValueKey(icon), color: fg, size: 24),
        ),
      ),
    );
  }
}
