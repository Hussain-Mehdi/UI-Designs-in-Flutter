import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shoes_cart.dart';
import 'shoes_detail.dart';
import 'shoes_filter.dart';
import 'shoes_menu.dart';
import 'shoes_search.dart';
import 'shoes_model.dart';
import 'shoes_style.dart';
import 'shoes_transitions.dart';

/// "Best of Shoe Collection": category tabs over a list of shoe rows. Swipe
/// a row left (or long-press it) to slide the white card over and reveal
/// the heart and cart panels behind; tap a row to open the shoe.
class ShoesDashboard extends StatefulWidget {
  const ShoesDashboard({super.key});

  @override
  State<ShoesDashboard> createState() => _ShoesDashboardState();
}

class _ShoesDashboardState extends State<ShoesDashboard>
    with SingleTickerProviderStateMixin {
  ShoeCategory _cat = ShoeCategory.athletic;
  ShoeFilter _filter = const ShoeFilter();
  String? _open;

  /// 0 closed, 1 the page swung aside showing the menu.
  late final AnimationController _menu = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    reverseDuration: const Duration(milliseconds: 440),
  );

  @override
  void initState() {
    super.initState();
    // Re-allow back gestures once the page has fully swung home.
    _menu.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  bool get _menuOpen => _menu.value > 0 || _menu.isAnimating;

  void _toggleMenu() {
    HapticFeedback.lightImpact();
    if (ShoeMotion.reduced(context)) {
      _menu.value = _menu.value > 0.5 ? 0 : 1;
    } else if (_menu.status == AnimationStatus.forward ||
        _menu.status == AnimationStatus.completed) {
      _menu.reverse();
    } else {
      _menu.forward();
    }
    setState(() => _open = null);
  }

  /// Closes the menu, then runs [then] once the page has swung back.
  Future<void> _closeMenu([VoidCallback? then]) async {
    if (ShoeMotion.reduced(context)) {
      _menu.value = 0;
    } else {
      await _menu.reverse();
    }
    if (mounted) setState(() {});
    then?.call();
  }

  void _pick(ShoeCategory c) {
    if (c == _cat) return;
    HapticFeedback.selectionClick();
    setState(() {
      _cat = c;
      _open = null;
    });
  }

  Future<void> _openFilter() async {
    setState(() => _open = null);
    final f = await showFilterSheet(context, current: _filter, category: _cat);
    if (f != null && mounted && f.signature != _filter.signature) {
      setState(() => _filter = f);
    }
  }

  void _show(Shoe s, Rect origin) {
    setState(() => _open = null);
    Navigator.of(context).push(
      shoeExpandRoute(
        ShoesDetail(shoeId: s.id),
        origin,
        preview: _Card(shoe: s, open: 0, index: 0, still: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return PopScope(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeMenu();
      },
      child: Scaffold(
        backgroundColor: ShoePalette.navy,
        body: AnimatedBuilder(
          animation: _menu,
          child: _page(context),
          builder: (context, page) {
            final t = ShoeMotion.emphasized.transform(_menu.value);
            final open = _menu.value > 0;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: _menu.value > 0.4
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: Stack(
                children: [
                  if (open)
                    Positioned.fill(
                      child: ShoeMenu(
                        animation: _menu,
                        selected: _cat,
                        onClose: _toggleMenu,
                        onPick: (c) {
                          _pick(c);
                          _closeMenu();
                        },
                        onFavorites: () => _closeMenu(
                          () => openShoeSearch(context, favorites: true),
                        ),
                        onCart: () => _closeMenu(() => showCartSheet(context)),
                      ),
                    ),
                  // The page swings aside in perspective to show the menu.
                  Transform(
                    alignment: Alignment.centerLeft,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0011)
                      ..translateByDouble(size.width * 0.66 * t, 0, 0, 1)
                      ..rotateY(-0.32 * t)
                      ..scaleByDouble(1 - 0.16 * t, 1 - 0.16 * t, 1, 1),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(34 * t),
                        boxShadow: [
                          if (open)
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3 * t),
                              blurRadius: 40,
                              offset: const Offset(-10, 20),
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(34 * t),
                        child: Stack(
                          children: [
                            page!,
                            if (open)
                              Positioned.fill(
                                child: GestureDetector(
                                  key: const ValueKey('shoe-menu-scrim'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _toggleMenu,
                                  onHorizontalDragUpdate: (d) {
                                    _menu.value -=
                                        d.primaryDelta! / (size.width * 0.66);
                                  },
                                  onHorizontalDragEnd: (d) {
                                    final v = d.primaryVelocity ?? 0;
                                    if (v < -300 || _menu.value < 0.6) {
                                      _closeMenu();
                                    } else {
                                      _menu.forward();
                                    }
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final list = _filter.apply(shoesIn(_cat));
    return ColoredBox(
      color: ShoePalette.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: pad.top),
          ShoeEntrance(
            offset: const Offset(0, -12),
            child: ShoeHeader(
              onMenu: _toggleMenu,
              trailing: const [CartButton()],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                const Expanded(child: _Title()),
                const SizedBox(width: 12),
                _FilterButton(active: _filter.active, onTap: _openFilter),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 20),
            child: ShoeEntrance(
              delay: Duration(milliseconds: 260),
              child: Text(
                'Explore wide range of athletic collection',
                style: TextStyle(fontSize: 12.5, color: ShoePalette.navy),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ShoeEntrance(
            delay: const Duration(milliseconds: 320),
            child: _Tabs(selected: _cat, onPick: _pick),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: ShoeMotion.of(context, ShoeMotion.medium),
              switchOutCurve: const Interval(0.4, 1),
              transitionBuilder: (child, a) =>
                  FadeTransition(opacity: a, child: child),
              child: list.isEmpty
                  ? _NoMatches(
                      key: ValueKey('none-${_cat.name}-${_filter.signature}'),
                      onClear: () =>
                          setState(() => _filter = const ShoeFilter()),
                    )
                  : ListView(
                      key: ValueKey(
                        'shoe-list-${_cat.name}-${_filter.signature}',
                      ),
                      padding: EdgeInsets.fromLTRB(12, 8, 12, pad.bottom + 24),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        for (final (i, s) in list.indexed)
                          ShoeEntrance(
                            key: ValueKey(
                              '${_cat.name}-${_filter.signature}-${s.id}',
                            ),
                            delay: Duration(milliseconds: 380 + 90 * i),
                            offset: const Offset(70, 0),
                            child: _ShoeRow(
                              shoe: s,
                              open: _open == s.id,
                              index: i,
                              onOpenChanged: (v) =>
                                  setState(() => _open = v ? s.id : null),
                              onTap: (origin) => _show(s, origin),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the filter leaves nothing in the current tab.
class _NoMatches extends StatelessWidget {
  const _NoMatches({super.key, required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 0),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: ShoePalette.tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.tune_rounded,
              size: 30,
              color: ShoePalette.navy,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No pairs match these filters',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ShoePalette.navy,
            ),
          ),
          const SizedBox(height: 16),
          ShoePressable(
            key: const ValueKey('shoe-filter-clear'),
            onTap: onClear,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: ShoePalette.navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Clear filters',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 30,
      height: 1.15,
      fontWeight: FontWeight.w700,
      color: ShoePalette.navy,
    );
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RiseLine(text: 'Best of', delay: 80, style: style),
        _RiseLine(text: 'Shoe Collection', delay: 170, style: style),
      ],
    );
  }
}

/// A line of the title rising out of a mask.
class _RiseLine extends StatelessWidget {
  const _RiseLine({
    required this.text,
    required this.delay,
    required this.style,
  });

  final String text;
  final int delay;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: ShoeEntrance(
        delay: Duration(milliseconds: delay),
        offset: const Offset(0, 40),
        duration: const Duration(milliseconds: 700),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(text, style: style),
        ),
      ),
    );
  }
}

/// The round navy filter button; it rolls in, spins when tapped and opens
/// the filter sheet. A dot shows while a filter is applied.
class _FilterButton extends StatefulWidget {
  const _FilterButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  State<_FilterButton> createState() => _FilterButtonState();
}

class _FilterButtonState extends State<_FilterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ShoeMotion.reduced(context)) {
      _c.value = 1;
    } else {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('shoe-filter'),
      onTap: () {
        HapticFeedback.lightImpact();
        if (!ShoeMotion.reduced(context)) _c.forward(from: 0.55);
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = Curves.easeOutBack.transform(_c.value);
          return Transform.translate(
            offset: Offset(60 * (1 - t), 0),
            child: Transform.rotate(
              angle: (1 - _c.value) * -math.pi * 2,
              child: Transform.scale(scale: t.clamp(0.0, 1.2), child: child),
            ),
          );
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: ShoePalette.navy,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ShoePalette.navy.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
              Positioned(
                top: 2,
                right: 2,
                child: AnimatedScale(
                  scale: widget.active ? 1 : 0,
                  duration: ShoeMotion.of(context, ShoeMotion.medium),
                  curve: Curves.easeOutBack,
                  child: Container(
                    key: const ValueKey('shoe-filter-dot'),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: ShoePalette.like,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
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

/// Four category labels; the selected one turns bold with a navy bar that
/// slides under it.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onPick});

  final ShoeCategory selected;
  final ValueChanged<ShoeCategory> onPick;

  @override
  Widget build(BuildContext context) {
    final d = ShoeMotion.of(context, ShoeMotion.medium);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / ShoeCategory.values.length;
          return SizedBox(
            height: 46,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: d,
                  curve: ShoeMotion.spring,
                  left: w * selected.index + w * 0.3,
                  width: w * 0.4,
                  bottom: 4,
                  height: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: ShoePalette.navy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final c in ShoeCategory.values)
                      Expanded(
                        child: GestureDetector(
                          key: ValueKey('shoe-tab-${c.name}'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onPick(c),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: d,
                              style: TextStyle(
                                color: c == selected
                                    ? ShoePalette.navy
                                    : ShoePalette.navySoft,
                                fontSize: c == selected ? 15.5 : 14,
                                fontWeight: c == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                              child: Text(c.label),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One shoe row. Three layers as in the original: the dark cart panel at
/// the back, the heart panel above it, and the white card on top. Sliding
/// the card left uncovers both panels while the shoe shrinks to fit.
class _ShoeRow extends StatefulWidget {
  const _ShoeRow({
    required this.shoe,
    required this.open,
    required this.index,
    required this.onOpenChanged,
    required this.onTap,
  });

  final Shoe shoe;
  final bool open;
  final int index;
  final ValueChanged<bool> onOpenChanged;

  /// Opens the detail, growing out of the card's global rect.
  final ValueChanged<Rect> onTap;

  @override
  State<_ShoeRow> createState() => _ShoeRowState();
}

class _ShoeRowState extends State<_ShoeRow> with TickerProviderStateMixin {
  static const double _panel = 50;
  static const double _height = 120;

  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.open ? 1 : 0,
  );
  late final AnimationController _added = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didUpdateWidget(_ShoeRow old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open) _animateTo(widget.open);
  }

  @override
  void dispose() {
    _slide.dispose();
    _added.dispose();
    super.dispose();
  }

  void _animateTo(bool open) {
    if (ShoeMotion.reduced(context)) {
      _slide.value = open ? 1 : 0;
    } else {
      _slide.animateTo(
        open ? 1 : 0,
        curve: open ? ShoeMotion.spring : ShoeMotion.emphasized,
      );
    }
  }

  void _drag(DragUpdateDetails d) {
    _slide.value = (_slide.value - d.delta.dx / (_panel * 2)).clamp(0.0, 1.0);
  }

  void _dragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    final open = v.abs() > 300 ? v < 0 : _slide.value > 0.5;
    if (open == widget.open) {
      _animateTo(open);
    } else {
      widget.onOpenChanged(open);
    }
  }

  Future<void> _addToCart() async {
    HapticFeedback.lightImpact();
    ShoeStore.add(widget.shoe.id);
    if (ShoeMotion.reduced(context)) {
      _added.value = 1;
      widget.onOpenChanged(false);
      return;
    }
    await _added.forward(from: 0);
    if (mounted) {
      _added.value = 0;
      widget.onOpenChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.shoe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: _height,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            return AnimatedBuilder(
              animation: Listenable.merge([_slide, _added]),
              builder: (context, _) {
                final v = _slide.value;
                final cardW = w - _panel * 2 * v.clamp(0.0, 1.1);
                return Stack(
                  children: [
                    // Back layer: the cart panel.
                    Positioned.fill(
                      left: 10,
                      child: Container(
                        decoration: BoxDecoration(
                          color: ShoePalette.cartPanel,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.centerRight,
                        child: _PanelButton(
                          key: ValueKey('shoe-cart-${s.id}'),
                          width: _panel,
                          onTap: _addToCart,
                          child: _CartGlyph(t: _added.value),
                        ),
                      ),
                    ),
                    // Middle layer: the heart panel.
                    Positioned(
                      left: 10,
                      top: 0,
                      bottom: 0,
                      width: w - 10 - _panel,
                      child: Container(
                        decoration: BoxDecoration(
                          color: ShoePalette.heartPanel,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: _panel,
                          child: Center(
                            child: Opacity(
                              opacity: v.clamp(0.0, 1.0),
                              child: LikeHeart(
                                shoeId: s.id,
                                tapKey: 'shoe-like-${s.id}',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Top layer: the white card.
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: cardW,
                      child: Builder(
                        builder: (cardContext) => GestureDetector(
                          key: ValueKey('shoe-row-${s.id}'),
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.open
                              ? () => widget.onOpenChanged(false)
                              : () {
                                  final box =
                                      cardContext.findRenderObject()
                                          as RenderBox;
                                  widget.onTap(
                                    box.localToGlobal(Offset.zero) & box.size,
                                  );
                                },
                          onLongPress: () => widget.onOpenChanged(!widget.open),
                          onHorizontalDragUpdate: _drag,
                          onHorizontalDragEnd: _dragEnd,
                          child: _Card(shoe: s, open: v, index: widget.index),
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
}

class _Card extends StatelessWidget {
  const _Card({
    required this.shoe,
    required this.open,
    required this.index,
    this.still = false,
  });

  final Shoe shoe;

  /// Skips the shoe's swing-in (for the copy that rides the open transition).
  final bool still;

  /// 0 closed, 1 slid open.
  final double open;
  final int index;

  @override
  Widget build(BuildContext context) {
    final img = 140 - 30 * open.clamp(0.0, 1.0);
    return Container(
      decoration: BoxDecoration(
        color: ShoePalette.page,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ShoePalette.navy.withValues(alpha: 0.06 + 0.08 * open),
            blurRadius: 18,
            offset: Offset(6 * open, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: img,
            child: OverflowBox(
              maxHeight: 140,
              child: _FloatingShoe(
                shoe: shoe,
                width: img,
                index: index,
                still: still,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 12 - 4 * open, right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    shoe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: ShoePalette.navy,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    shoe.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 11,
                      color: ShoePalette.navySoft,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    amount(shoe.price),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ShoePalette.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The row's shoe swings in from a tilt on first build.
class _FloatingShoe extends StatelessWidget {
  const _FloatingShoe({
    required this.shoe,
    required this.width,
    required this.index,
    this.still = false,
  });

  final Shoe shoe;
  final double width;
  final int index;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final reduced = ShoeMotion.reduced(context) || still;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      duration: Duration(milliseconds: reduced ? 0 : 900 + 90 * index),
      curve: Interval(
        math.min(0.5, (380 + 90 * index) / (900 + 90 * index)),
        1,
        curve: Curves.easeOutBack,
      ),
      builder: (context, t, child) => Transform.rotate(
        angle: -0.5 * (1 - t),
        child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: ShoePhoto(shoe: shoe, width: width),
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({
    super.key,
    required this.width,
    required this.onTap,
    required this.child,
  });

  final double width;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShoePressable(
      onTap: onTap,
      scale: 0.85,
      child: SizedBox(width: width, height: double.infinity, child: child),
    );
  }
}

/// Cart icon that drops a shoe into itself and turns into a check.
class _CartGlyph extends StatelessWidget {
  const _CartGlyph({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final done = t > 0.45;
    final drop = Curves.easeIn.transform((t / 0.4).clamp(0.0, 1.0));
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (t > 0 && t < 0.42)
          Transform.translate(
            offset: Offset(0, -26 * (1 - drop)),
            child: Opacity(
              opacity: 1 - drop * 0.6,
              child: const Icon(Icons.circle, size: 7, color: ShoePalette.like),
            ),
          ),
        AnimatedSwitcher(
          duration: ShoeMotion.of(context, ShoeMotion.quick),
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: Icon(
            done ? Icons.check_circle_rounded : Icons.add_shopping_cart_rounded,
            key: ValueKey(done),
            color: done ? ShoePalette.success : Colors.white,
            size: 24,
          ),
        ),
      ],
    );
  }
}
