import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'adventure_detail.dart';
import 'adventure_style.dart';
import 'adventure_transition.dart';
import 'adventure_widgets.dart';
import 'model.dart';

class AdventureHome extends StatefulWidget {
  const AdventureHome({super.key});

  @override
  State<AdventureHome> createState() => _AdventureHomeState();
}

class _AdventureHomeState extends State<AdventureHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TrailPalette.paper,
      body: ValueListenableBuilder<int>(
        valueListenable: TrailStore.tab,
        builder: (context, tab, _) {
          final duration = TrailMotion.of(context, TrailMotion.medium);
          Widget page(int index, Widget child) {
            final active = index == tab;
            // Fade lives outside TickerMode so the outgoing tab can finish
            // fading out; only its content's tickers are paused.
            return IgnorePointer(
              ignoring: !active,
              child: AnimatedOpacity(
                opacity: active ? 1 : 0,
                duration: duration,
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: active ? Offset.zero : const Offset(0, 0.02),
                  duration: duration,
                  curve: TrailMotion.emphasized,
                  child: TickerMode(enabled: active, child: child),
                ),
              ),
            );
          }

          return Stack(
            children: [
              page(0, const _ExploreTab()),
              page(1, const _SavedTab()),
              page(2, const _TripsTab()),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _TrailNavBar(),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Explore
// ---------------------------------------------------------------------------

class _ExploreTab extends StatefulWidget {
  const _ExploreTab();

  @override
  State<_ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<_ExploreTab> {
  final TextEditingController _search = TextEditingController();
  TrailActivity _activity = TrailActivity.all;
  bool _firstLoad = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Destination> get _results => destinations
      .where((d) => d.matches(_activity) && d.matchesQuery(_search.text))
      .toList();

  void _select(TrailActivity a) {
    if (a == _activity) return;
    setState(() {
      _activity = a;
      _firstLoad = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final trending = [...destinations]
      ..sort((a, b) => b.reviews.compareTo(a.reviews));
    final base = _firstLoad ? 120 : 0;
    Duration at(int ms) => Duration(milliseconds: base + ms);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        key: const ValueKey('trail-explore-scroll'),
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrailEntrance(delay: at(0), child: const _Greeting()),
                  const SizedBox(height: 22),
                  TrailEntrance(
                    delay: at(80),
                    child: Text.rich(
                      key: const ValueKey('trail-headline'),
                      const TextSpan(
                        children: [
                          TextSpan(text: 'Ready for your next\n'),
                          TextSpan(
                            text: 'adventure',
                            style: TextStyle(color: TrailPalette.sunset),
                          ),
                          TextSpan(text: '?'),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 30,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: TrailPalette.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TrailEntrance(
                    delay: at(160),
                    child: _SearchField(
                      controller: _search,
                      onChanged: () => setState(() => _firstLoad = false),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: TrailEntrance(
              delay: at(230),
              child: Padding(
                padding: const EdgeInsets.only(top: 18),
                child: _ActivityChips(selected: _activity, onSelect: _select),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: TrailEntrance(
                delay: at(290),
                child: TrailSectionHeader(
                  title: 'Recommended for you',
                  trailing: AnimatedSwitcher(
                    duration: TrailMotion.of(context, TrailMotion.quick),
                    child: Text(
                      '${results.length} ${results.length == 1 ? 'trip' : 'trips'}',
                      key: ValueKey(results.length),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: TrailPalette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: TrailMotion.of(context, TrailMotion.medium),
              switchInCurve: TrailMotion.emphasized,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(
                  scale: Tween(begin: 0.96, end: 1.0).animate(a),
                  child: child,
                ),
              ),
              child: results.isEmpty
                  ? SizedBox(
                      key: const ValueKey('trail-empty'),
                      height: 420,
                      child: Center(
                        child: TrailEmptyState(
                          icon: Icons.travel_explore_rounded,
                          title: 'No trips found',
                          message:
                              'Try another activity or search for a state '
                              'like Colorado or Washington.',
                          action: 'Clear filters',
                          actionKey: const ValueKey('trail-clear-filters'),
                          onAction: () {
                            _search.clear();
                            setState(() => _activity = TrailActivity.all);
                          },
                        ),
                      ),
                    )
                  : _Carousel(
                      key: ValueKey('${_activity.name}|${_search.text.trim()}'),
                      items: results,
                      entranceDelay: at(340),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
              child: TrailEntrance(
                delay: at(420),
                child: const TrailSectionHeader(title: 'Trending this week'),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverList.separated(
              itemCount: trending.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => TrailEntrance(
                delay: at(470 + 60 * i),
                child: _TrendingTile(destination: trending[i], rank: i + 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: TrailPalette.sunsetGradient,
          ),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: TrailPalette.paper,
            ),
            child: const CircleAvatar(radius: 21, backgroundImage: trailAvatar),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning',
                style: TextStyle(fontSize: 12.5, color: TrailPalette.muted),
              ),
              SizedBox(height: 2),
              Text(
                TrailStore.travelerName,
                key: ValueKey('trail-traveler'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: TrailPalette.ink,
                ),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            TrailCircleButton(
              key: const ValueKey('trail-bell'),
              icon: Icons.notifications_none_rounded,
              onTap: () => showTrailToast(
                context,
                'Snow is forecast on Mount Rainier this weekend',
                icon: Icons.ac_unit_rounded,
              ),
            ),
            const Positioned(right: 11, top: 10, child: _PulseDot()),
          ],
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TrailMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: const Size(9, 9),
          painter: _PulsePainter(_c.value),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      4.5 + 6 * t,
      Paint()..color = TrailPalette.sunset.withValues(alpha: 0.35 * (1 - t)),
    );
    canvas.drawCircle(c, 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(c, 3.2, Paint()..color = TrailPalette.sunset);
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t;
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final hasText = widget.controller.text.isNotEmpty;
    return AnimatedContainer(
      duration: TrailMotion.of(context, TrailMotion.quick),
      height: 54,
      decoration: BoxDecoration(
        color: focused ? TrailPalette.surface : TrailPalette.field,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused ? TrailPalette.pine : Colors.transparent,
          width: 1.4,
        ),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: TrailPalette.pine.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : const [],
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(
            Icons.search_rounded,
            color: focused ? TrailPalette.pine : TrailPalette.muted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('trail-search'),
              controller: widget.controller,
              focusNode: _focus,
              onChanged: (_) => widget.onChanged(),
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: TrailPalette.ink,
              ),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Search peaks, trails or states',
                hintStyle: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: TrailPalette.muted,
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: TrailMotion.of(context, TrailMotion.quick),
            transitionBuilder: (child, a) =>
                ScaleTransition(scale: a, child: child),
            child: hasText
                ? IconButton(
                    key: const ValueKey('trail-search-clear'),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onChanged();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: TrailPalette.muted,
                    ),
                  )
                : const Padding(
                    key: ValueKey('mic'),
                    padding: EdgeInsets.only(right: 16),
                    child: Icon(
                      Icons.mic_none_rounded,
                      color: TrailPalette.muted,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ActivityChips extends StatelessWidget {
  const _ActivityChips({required this.selected, required this.onSelect});

  final TrailActivity selected;
  final ValueChanged<TrailActivity> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        key: const ValueKey('trail-chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: TrailActivity.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final a = TrailActivity.values[i];
          final on = a == selected;
          final duration = TrailMotion.of(context, TrailMotion.medium);
          return TrailPressable(
            key: ValueKey('trail-chip-${a.name}'),
            onTap: () => onSelect(a),
            child: AnimatedContainer(
              duration: duration,
              curve: TrailMotion.emphasized,
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
              decoration: BoxDecoration(
                color: on ? TrailPalette.pine : TrailPalette.surface,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: on ? TrailPalette.pine : TrailPalette.line,
                ),
                boxShadow: on
                    ? [
                        BoxShadow(
                          color: TrailPalette.pine.withValues(alpha: 0.28),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : const [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    width: 32,
                    height: 32,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on
                          ? Colors.white.withValues(alpha: 0.16)
                          : TrailPalette.mist,
                    ),
                    child: ImageIcon(
                      AssetImage(a.icon),
                      color: on ? Colors.white : TrailPalette.pine,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    style: DefaultTextStyle.of(context).style.merge(
                      TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: on ? Colors.white : TrailPalette.ink,
                      ),
                    ),
                    child: Text(a.label),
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

class _Carousel extends StatefulWidget {
  const _Carousel({
    super.key,
    required this.items,
    required this.entranceDelay,
  });

  final List<Destination> items;
  final Duration entranceDelay;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  final PageController _pages = PageController(viewportFraction: 0.78);
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final screen = MediaQuery.sizeOf(context).height;
    final height = math.min(width * 1.02, screen * 0.44).clamp(300.0, 420.0);
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            key: const ValueKey('trail-carousel'),
            controller: _pages,
            physics: const BouncingScrollPhysics(),
            padEnds: false,
            itemCount: widget.items.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              return AnimatedBuilder(
                animation: _pages,
                builder: (context, child) {
                  final page =
                      _pages.hasClients && _pages.position.haveDimensions
                      ? _pages.page ?? 0
                      : 0.0;
                  final delta = (i - page).clamp(-1.0, 1.0);
                  final scale = 1 - 0.08 * delta.abs();
                  return Padding(
                    padding: EdgeInsets.only(
                      left: i == 0 ? 20 : 8,
                      right: 8,
                      top: 10 + 18 * delta.abs(),
                      bottom: 6,
                    ),
                    child: Transform.scale(
                      scale: scale,
                      alignment: delta < 0
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: TrailEntrance(
                        delay:
                            widget.entranceDelay +
                            Duration(milliseconds: 90 * i),
                        offset: const Offset(60, 0),
                        child: _DestinationCard(
                          destination: widget.items[i],
                          parallax: delta,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        _PageDots(count: widget.items.length, index: _index),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: TrailMotion.of(context, TrailMotion.medium),
            curve: TrailMotion.emphasized,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? TrailPalette.sunset : TrailPalette.line,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

void openDestination(BuildContext context, Destination d) {
  FocusScope.of(context).unfocus();
  Navigator.of(context).push(
    trailRidgeRoute<void>(
      DestinationDetail(destination: d),
      originX: trailOriginOf(context),
    ),
  );
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.parallax});

  final Destination destination;
  final double parallax;

  @override
  Widget build(BuildContext context) {
    final d = destination;
    final a = d.imageAlignment;
    return TrailPressable(
      key: ValueKey('trail-card-${d.id}'),
      onTap: () => openDestination(context, d),
      scale: 0.97,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: d.tint.withValues(alpha: 0.55),
              blurRadius: 26,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            fit: StackFit.expand,
            children: [
              trailImage(
                  d.image,
                  alignment: Alignment(
                    (a.x + parallax * 0.9).clamp(-1.0, 1.0),
                    a.y,
                  ),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.38, 1],
                    colors: [
                      Color(0x33000000),
                      Color(0x00000000),
                      Color(0xD9000000),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                top: 16,
                child: TrailRatingPill(rating: d.rating),
              ),
              Positioned(
                right: 14,
                top: 14,
                child: ValueListenableBuilder<Set<String>>(
                  valueListenable: TrailStore.favorites,
                  builder: (context, favs, _) => TrailHeart(
                    key: ValueKey('trail-fav-${d.id}'),
                    active: favs.contains(d.id),
                    onTap: () {
                      final was = favs.contains(d.id);
                      TrailStore.toggleFavorite(d.id);
                      showTrailToast(
                        context,
                        was
                            ? 'Removed ${d.name} from saved'
                            : 'Saved ${d.name}',
                        icon: was
                            ? Icons.heart_broken_outlined
                            : Icons.favorite_rounded,
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrailLevelChip(level: d.level, onDark: true),
                    const SizedBox(height: 10),
                    Text(
                      d.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 25,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_rounded,
                          size: 15,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${d.trail}, ${d.region}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '\$${d.price}',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' /person',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: TrailPalette.sunsetGradient,
                          ),
                          child: const Icon(
                            Icons.arrow_outward_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingTile extends StatelessWidget {
  const _TrendingTile({required this.destination, required this.rank});

  final Destination destination;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return TrailPressable(
      key: ValueKey('trail-tile-${d.id}'),
      onTap: () => openDestination(context, d),
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: TrailPalette.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: TrailPalette.line),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 74,
              height: 74,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: trailImage(d.image, alignment: d.imageAlignment),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '#$rank',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: TrailPalette.sunset,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: TrailPalette.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d.region} \u00b7 ${d.distanceMi % 1 == 0 ? d.distanceMi.toInt() : d.distanceMi} mi \u00b7 ${d.duration}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: TrailPalette.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Flexible(child: TrailLevelChip(level: d.level)),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: TrailPalette.star,
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          '${d.rating} (${(d.reviews / 1000).toStringAsFixed(1)}k)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: TrailPalette.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${d.price}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: TrailPalette.ink,
                  ),
                ),
                const Text(
                  '/person',
                  style: TextStyle(fontSize: 11, color: TrailPalette.muted),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Saved
// ---------------------------------------------------------------------------

class _SavedTab extends StatelessWidget {
  const _SavedTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<Set<String>>(
        valueListenable: TrailStore.favorites,
        builder: (context, favs, _) {
          final saved = destinations.where((d) => favs.contains(d.id)).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TabHeader(
                title: 'Saved trips',
                subtitle: saved.isEmpty
                    ? 'Tap the heart on any trip to keep it here'
                    : '${saved.length} ${saved.length == 1 ? 'peak' : 'peaks'} on your list',
              ),
              Expanded(
                child: saved.isEmpty
                    ? Center(
                        child: TrailEmptyState(
                          icon: Icons.favorite_border_rounded,
                          title: 'Nothing saved yet',
                          message:
                              'Save the trips you love and plan them later.',
                          action: 'Explore trips',
                          actionKey: const ValueKey('trail-saved-explore'),
                          onAction: () => TrailStore.tab.value = 0,
                        ),
                      )
                    : ListView.separated(
                        key: const ValueKey('trail-saved-list'),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                        itemCount: saved.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, i) => TrailEntrance(
                          key: ValueKey('saved-${saved[i].id}'),
                          delay: Duration(milliseconds: 60 * i),
                          child: _SavedCard(destination: saved[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return TrailPressable(
      key: ValueKey('trail-saved-${d.id}'),
      onTap: () => openDestination(context, d),
      scale: 0.98,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 170,
          child: Stack(
            fit: StackFit.expand,
            children: [
              trailImage(d.image, alignment: d.imageAlignment),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xCC000000), Color(0x00000000)],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                top: 18,
                bottom: 18,
                right: 90,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrailLevelChip(level: d.level, onDark: true),
                    const Spacer(),
                    Text(
                      d.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${d.region} \u00b7 from \$${d.price}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 14,
                top: 14,
                child: TrailHeart(
                  key: ValueKey('trail-saved-fav-${d.id}'),
                  active: true,
                  onTap: () {
                    TrailStore.toggleFavorite(d.id);
                    showTrailToast(
                      context,
                      'Removed ${d.name} from saved',
                      icon: Icons.heart_broken_outlined,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Trips
// ---------------------------------------------------------------------------

class _TripsTab extends StatelessWidget {
  const _TripsTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<List<TrailBooking>>(
        valueListenable: TrailStore.bookings,
        builder: (context, bookings, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TabHeader(
                title: 'My trips',
                subtitle: bookings.isEmpty
                    ? 'Your upcoming adventures will appear here'
                    : '${bookings.length} upcoming ${bookings.length == 1 ? 'trip' : 'trips'}',
              ),
              Expanded(
                child: bookings.isEmpty
                    ? Center(
                        child: TrailEmptyState(
                          icon: Icons.confirmation_number_outlined,
                          title: 'No trips booked',
                          message:
                              'Pick a peak, choose a date and your pass '
                              'shows up here.',
                          action: 'Find a trip',
                          actionKey: const ValueKey('trail-trips-explore'),
                          onAction: () => TrailStore.tab.value = 0,
                        ),
                      )
                    : ListView.separated(
                        key: const ValueKey('trail-trips-list'),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                        itemCount: bookings.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, i) => TrailEntrance(
                          key: ValueKey('trip-${bookings[i].code}'),
                          delay: Duration(milliseconds: 80 * i),
                          offset: const Offset(0, 40),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: TrailPalette.ink.withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: TrailTicket(booking: bookings[i]),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabHeader extends StatelessWidget {
  const _TabHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: TrailPalette.ink,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: TrailMotion.of(context, TrailMotion.quick),
            child: Text(
              subtitle,
              key: ValueKey(subtitle),
              style: const TextStyle(fontSize: 13.5, color: TrailPalette.muted),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Navigation
// ---------------------------------------------------------------------------

class _TrailNavBar extends StatelessWidget {
  const _TrailNavBar();

  static const _items = [
    (Icons.explore_outlined, Icons.explore_rounded, 'Explore'),
    (Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
    (
      Icons.confirmation_number_outlined,
      Icons.confirmation_number_rounded,
      'Trips',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottom > 0 ? bottom : 18),
      child: Container(
        height: 66,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: TrailPalette.ink,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: TrailPalette.ink.withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ValueListenableBuilder<int>(
          valueListenable: TrailStore.tab,
          builder: (context, tab, _) => Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  flex: i == tab ? 5 : 3,
                  child: _NavItem(
                    index: i,
                    active: i == tab,
                    icon: i == tab ? _items[i].$2 : _items[i].$1,
                    label: _items[i].$3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.active,
    required this.icon,
    required this.label,
  });

  final int index;
  final bool active;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final duration = TrailMotion.of(context, TrailMotion.medium);
    return TrailPressable(
      key: ValueKey('trail-tab-$index'),
      onTap: () => TrailStore.tab.value = index,
      scale: 0.92,
      child: AnimatedContainer(
        duration: duration,
        curve: TrailMotion.emphasized,
        decoration: BoxDecoration(
          gradient: active ? TrailPalette.sunsetGradient : null,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: active ? Colors.white : Colors.white60,
                ),
                if (index == 2)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: ValueListenableBuilder<List<TrailBooking>>(
                      valueListenable: TrailStore.bookings,
                      builder: (context, b, _) => AnimatedScale(
                        scale: b.isEmpty || active ? 0 : 1,
                        duration: duration,
                        curve: TrailMotion.pop,
                        child: Container(
                          key: const ValueKey('trail-trips-badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: TrailPalette.sunset,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: TrailPalette.ink,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            '${b.length}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Flexible(
              child: ClipRect(
                child: AnimatedSize(
                  duration: TrailMotion.size(context, TrailMotion.medium),
                  curve: TrailMotion.emphasized,
                  child: active
                      ? Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
