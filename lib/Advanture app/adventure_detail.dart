import 'package:flutter/material.dart';

import 'adventure_booking.dart';
import 'adventure_style.dart';
import 'adventure_widgets.dart';
import 'model.dart';

class DestinationDetail extends StatefulWidget {
  const DestinationDetail({
    super.key,
    required this.destination,
  });

  final Destination destination;

  @override
  State<DestinationDetail> createState() => _DestinationDetailState();
}

class _DestinationDetailState extends State<DestinationDetail> {
  final ScrollController _scroll = ScrollController();
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  int _dateIndex = 2;
  bool _expanded = false;

  Destination get d => widget.destination;

  DateTime get _date => _today.add(Duration(days: _dateIndex + 1));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _book() async {
    final viewTrips = await showTrailBooking(context, d, _date);
    if (!mounted || viewTrips != true) return;
    TrailStore.tab.value = 2;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final imageHeight = (size.height * 0.5).clamp(300.0, 470.0);
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: TrailPalette.paper,
      body: Stack(
        children: [
          // Header photo: drifts up slower than the sheet (parallax) and
          // stretches when the page is pulled down.
          AnimatedBuilder(
            animation: _scroll,
            builder: (context, child) {
              final offset = _scroll.hasClients ? _scroll.offset : 0.0;
              final pull = offset < 0 ? -offset : 0.0;
              return Positioned(
                top: offset > 0 ? -offset * 0.45 : 0,
                left: 0,
                right: 0,
                height: imageHeight + pull,
                child: child!,
              );
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                _RevealZoom(
                  child: trailImage(d.image, alignment: d.imageAlignment),
                ),
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.3, 0.75, 1],
                        colors: [
                          Color(0x66000000),
                          Color(0x00000000),
                          Color(0x00000000),
                          Color(0x55000000),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListView(
            key: const ValueKey('trail-detail-scroll'),
            controller: _scroll,
            padding: EdgeInsets.zero,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: [
              SizedBox(height: imageHeight - 34),
              _sheet(context),
            ],
          ),
          _TopBar(
            destination: d,
            scroll: _scroll,
            fadeStart: imageHeight - topPad - 140,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BookBar(destination: d, onBook: _book),
          ),
        ],
      ),
    );
  }

  Widget _sheet(BuildContext context) {
    Duration at(int ms) => Duration(milliseconds: 380 + ms);
    return Container(
      decoration: const BoxDecoration(
        color: TrailPalette.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TrailPalette.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          TrailEntrance(
            delay: at(0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.name,
                        key: const ValueKey('trail-detail-name'),
                        style: const TextStyle(
                          fontSize: 29,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: TrailPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_rounded,
                            size: 16,
                            color: TrailPalette.sunset,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${d.trail} \u00b7 ${d.region}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: TrailPalette.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TrailRatingPill(rating: d.rating, glass: false),
                    const SizedBox(height: 6),
                    Text(
                      '${formatFeet(d.reviews)} reviews',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: TrailPalette.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _StatTile(
                delay: at(60),
                icon: Icons.terrain_rounded,
                label: 'Peak',
                unit: 'ft',
                value: TrailCountUp(
                  key: const ValueKey('trail-stat-summit'),
                  value: d.summitFt.toDouble(),
                  from: d.summitFt * 0.6,
                  duration: const Duration(milliseconds: 1300),
                  format: (v) => formatFeet(v.round()),
                  style: _statStyle,
                ),
              ),
              const SizedBox(width: 10),
              _StatTile(
                delay: at(120),
                icon: Icons.route_rounded,
                label: 'Distance',
                unit: 'mi',
                value: TrailCountUp(
                  key: const ValueKey('trail-stat-distance'),
                  value: d.distanceMi,
                  duration: const Duration(milliseconds: 1100),
                  format: (v) => d.distanceMi % 1 == 0
                      ? v.round().toString()
                      : v.toStringAsFixed(1),
                  style: _statStyle,
                ),
              ),
              const SizedBox(width: 10),
              _StatTile(
                delay: at(180),
                icon: Icons.schedule_rounded,
                label: 'Duration',
                unit: d.days == 1 ? 'day' : 'days',
                value: Text('${d.days}', style: _statStyle),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TrailEntrance(
            delay: at(220),
            child: ElevationChart(destination: d),
          ),
          const SizedBox(height: 24),
          TrailEntrance(
            delay: at(280),
            child: Row(
              children: [
                const Expanded(
                  child: TrailSectionHeader(title: 'About the trip'),
                ),
                TrailLevelChip(level: d.level),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TrailEntrance(
            delay: at(320),
            child: AnimatedSize(
              duration: TrailMotion.size(context, TrailMotion.medium),
              curve: TrailMotion.emphasized,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.about,
                    key: const ValueKey('trail-about'),
                    maxLines: _expanded ? null : 3,
                    overflow: _expanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.55,
                      color: Color(0xFF4D5957),
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    key: const ValueKey('trail-read-more'),
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      _expanded ? 'Show less' : 'Read more',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: TrailPalette.sunset,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          TrailEntrance(
            delay: at(360),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final h in d.highlights)
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                    decoration: BoxDecoration(
                      color: TrailPalette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: TrailPalette.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(h.icon, size: 18, color: TrailPalette.pine),
                        const SizedBox(width: 8),
                        Text(
                          h.label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: TrailPalette.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          TrailEntrance(
            delay: at(400),
            child: TrailSectionHeader(
              title: 'Choose a date',
              trailing: AnimatedSwitcher(
                duration: TrailMotion.of(context, TrailMotion.quick),
                child: Text(
                  '${monthShort(_date)} ${_date.year}',
                  key: ValueKey(_date.month),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: TrailPalette.muted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TrailEntrance(
            delay: at(440),
            offset: const Offset(40, 0),
            child: _DatePicker(
              start: _today.add(const Duration(days: 1)),
              selected: _dateIndex,
              onSelect: (i) => setState(() => _dateIndex = i),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _statStyle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: TrailPalette.ink,
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.delay,
    required this.icon,
    required this.label,
    required this.unit,
    required this.value,
  });

  final Duration delay;
  final IconData icon;
  final String label;
  final String unit;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TrailEntrance(
        delay: delay,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: TrailPalette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: TrailPalette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: TrailPalette.mist,
                ),
                child: Icon(icon, size: 17, color: TrailPalette.pine),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    value,
                    const SizedBox(width: 3),
                    Text(
                      unit,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: TrailPalette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: TrailPalette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePicker extends StatelessWidget {
  const _DatePicker({
    required this.start,
    required this.selected,
    required this.onSelect,
  });

  final DateTime start;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final duration = TrailMotion.of(context, TrailMotion.medium);
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        physics: const BouncingScrollPhysics(),
        itemCount: 12,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final day = start.add(Duration(days: i));
          final on = i == selected;
          return TrailPressable(
            key: ValueKey('trail-date-$i'),
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: duration,
              curve: TrailMotion.emphasized,
              width: 58,
              decoration: BoxDecoration(
                gradient: on ? TrailPalette.sunsetGradient : null,
                color: on ? null : TrailPalette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: on ? Colors.transparent : TrailPalette.line,
                ),
                boxShadow: on
                    ? [
                        BoxShadow(
                          color: TrailPalette.sunset.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ]
                    : const [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekdayShort(day),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: on ? Colors.white70 : TrailPalette.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: on ? Colors.white : TrailPalette.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Glass buttons over the photo that turn into a solid title bar once the
/// photo scrolls away.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.destination,
    required this.scroll,
    required this.fadeStart,
  });

  final Destination destination;
  final ScrollController scroll;
  final double fadeStart;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return AnimatedBuilder(
      animation: scroll,
      builder: (context, _) {
        final offset = scroll.hasClients ? scroll.offset : 0.0;
        final t = ((offset - fadeStart) / 60).clamp(0.0, 1.0);
        return Container(
          padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 10),
          decoration: BoxDecoration(
            color: TrailPalette.paper.withValues(alpha: t),
            border: Border(
              bottom: BorderSide(color: TrailPalette.line.withValues(alpha: t)),
            ),
          ),
          child: Row(
            children: [
              TrailCircleButton(
                key: const ValueKey('trail-detail-back'),
                icon: Icons.arrow_back_rounded,
                glass: t < 0.5,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Opacity(
                  opacity: t,
                  child: Text(
                    destination.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: TrailPalette.ink,
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<Set<String>>(
                valueListenable: TrailStore.favorites,
                builder: (context, favs, _) => TrailHeart(
                  key: const ValueKey('trail-detail-fav'),
                  size: 44,
                  glass: t < 0.5,
                  active: favs.contains(destination.id),
                  onTap: () => TrailStore.toggleFavorite(destination.id),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar({required this.destination, required this.onBook});

  final Destination destination;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return TrailEntrance(
      delay: const Duration(milliseconds: 640),
      offset: const Offset(0, 60),
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, bottom > 0 ? bottom : 16),
        decoration: BoxDecoration(
          color: TrailPalette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: TrailPalette.ink.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'From',
                  style: TextStyle(fontSize: 12, color: TrailPalette.muted),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '\$${destination.price}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const TextSpan(
                        text: ' /person',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: TrailPalette.muted,
                        ),
                      ),
                    ],
                  ),
                  key: const ValueKey('trail-detail-price'),
                  style: const TextStyle(color: TrailPalette.ink),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TrailPressable(
                key: const ValueKey('trail-book'),
                onTap: onBook,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: TrailPalette.sunsetGradient,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                        color: TrailPalette.sunset.withValues(alpha: 0.4),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Book trip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slow "Ken Burns" settle on the header photo while the ridge reveal plays,
/// so the mountain seems to come into focus as the range uncovers it.
class _RevealZoom extends StatelessWidget {
  const _RevealZoom({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || TrailMotion.reduced(context)) return child;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return Transform.scale(
          scale: 1 + 0.18 * (1 - t),
          alignment: const Alignment(0, 0.4),
          child: child,
        );
      },
    );
  }
}
