import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_home.dart';
import 'management_meetings.dart';
import 'management_profile.dart';
import 'management_style.dart';
import 'management_tabbar.dart';

/// Team management: Home, Meetings and Profile behind a floating glass tab
/// bar. Tabs keep their state and slide sideways as you move between them.
class ManagementDashboard extends StatefulWidget {
  const ManagementDashboard({super.key});

  @override
  State<ManagementDashboard> createState() => _ManagementDashboardState();
}

class _ManagementDashboardState extends State<ManagementDashboard> {
  int _tab = 0;
  final Set<int> _visited = {0};

  void _go(int i) {
    if (i == _tab) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _tab = i;
      _visited.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final tabs = [
      HomeTab(onProfile: () => _go(2), onMeetings: () => _go(1)),
      const MeetingsTab(),
      const ManagementProfile(),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: MgmtPalette.page,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            for (final (i, tab) in tabs.indexed)
              if (_visited.contains(i))
                _TabLayer(
                  key: ValueKey('mgmt-layer-$i'),
                  active: i == _tab,
                  side: i < _tab ? -1 : 1,
                  child: tab,
                ),
            // A soft band under the status bar so content scrolls beneath it.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: pad.top + 8,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        MgmtPalette.page,
                        MgmtPalette.page.withValues(alpha: 0.85),
                        MgmtPalette.page.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.7, 1],
                    ),
                  ),
                ),
              ),
            ),
            // Fade the page out under the bar so content slips beneath it.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: pad.bottom + 96,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        MgmtPalette.page.withValues(alpha: 0),
                        MgmtPalette.page.withValues(alpha: 0.9),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: pad.bottom + 12,
              child: MgmtGlassTabBar(
                items: mgmtTabs,
                selected: _tab,
                onPick: _go,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tab: slides and fades in from [side] when it becomes active, and is
/// taken offstage once it has faded out so it can't be seen or tapped.
class _TabLayer extends StatefulWidget {
  const _TabLayer({
    super.key,
    required this.active,
    required this.side,
    required this.child,
  });

  final bool active;
  final int side;
  final Widget child;

  @override
  State<_TabLayer> createState() => _TabLayerState();
}

class _TabLayerState extends State<_TabLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.active ? 1 : 0,
  );

  @override
  void didUpdateWidget(_TabLayer old) {
    super.didUpdateWidget(old);
    if (old.active == widget.active) return;
    if (MgmtMotion.reduced(context)) {
      _c.value = widget.active ? 1 : 0;
    } else if (widget.active) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = MgmtMotion.emphasized.transform(_c.value);
        final hidden = _c.value == 0 && !widget.active;
        return Offstage(
          offstage: hidden,
          child: TickerMode(
            enabled: !hidden,
            child: IgnorePointer(
              ignoring: !widget.active,
              child: Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(28.0 * widget.side * (1 - t), 0),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
