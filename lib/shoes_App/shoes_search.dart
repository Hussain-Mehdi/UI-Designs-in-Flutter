import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shoes_cart.dart';
import 'shoes_detail.dart';
import 'shoes_model.dart';
import 'shoes_style.dart';
import 'shoes_transitions.dart';

/// Opens the search page in a circle that grows out of [from] (the search
/// icon's center). With [favorites] it lists the liked pairs instead.
Future<void> openShoeSearch(
  BuildContext context, {
  Offset? from,
  bool favorites = false,
}) {
  final size = MediaQuery.sizeOf(context);
  final center = from ?? Offset(size.width - 36, 80);
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      // Opaque: the page below shows through the circle while it grows,
      // then is hidden once the search covers the screen.
      transitionDuration: const Duration(milliseconds: 560),
      reverseTransitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, _, _) => ShoeSearchPage(favorites: favorites),
      transitionsBuilder: (context, animation, _, child) {
        if (ShoeMotion.reduced(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: const Cubic(0.4, 0, 0, 1),
          reverseCurve: Curves.easeInCubic,
        );
        return AnimatedBuilder(
          animation: curved,
          child: child,
          builder: (context, child) {
            final full = Offset.zero & MediaQuery.sizeOf(context);
            // Far enough to cover the farthest corner from the icon.
            final reach = [
              full.topLeft,
              full.topRight,
              full.bottomLeft,
              full.bottomRight,
            ].map((p) => (p - center).distance).reduce(math.max);
            return ClipPath(
              clipper: _CircleClip(center, reach * curved.value),
              child: child,
            );
          },
        );
      },
    ),
  );
}

class _CircleClip extends CustomClipper<Path> {
  const _CircleClip(this.center, this.radius);

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(_CircleClip old) =>
      old.radius != radius || old.center != center;
}

const List<String> _popular = ['Running', 'Court', 'Knit', 'Leather', 'Blue'];

bool _matches(Shoe s, String query) {
  final words = query.toLowerCase().split(' ').where((w) => w.isNotEmpty);
  if (words.isEmpty) return true;
  final text = [
    s.name,
    s.tagline,
    s.title,
    s.description,
    for (final c in s.categories) c.label,
  ].join(' ').toLowerCase();
  return words.every(text.contains);
}

class ShoeSearchPage extends StatefulWidget {
  const ShoeSearchPage({super.key, this.favorites = false});

  final bool favorites;

  @override
  State<ShoeSearchPage> createState() => _ShoeSearchPageState();
}

class _ShoeSearchPageState extends State<ShoeSearchPage> {
  final TextEditingController _field = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _field.addListener(() => setState(() {}));
    if (!widget.favorites) {
      // Raise the keyboard once the circle has opened.
      Future.delayed(const Duration(milliseconds: 420), () {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _chip(String word) {
    HapticFeedback.selectionClick();
    _field.value = TextEditingValue(
      text: word,
      selection: TextSelection.collapsed(offset: word.length),
    );
  }

  void _open(Shoe s, Rect origin) {
    _focus.unfocus();
    Navigator.of(context).push(
      shoeExpandRoute(
        ShoesDetail(shoeId: s.id),
        origin,
        preview: _ResultCard(shoe: s),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: ShoePalette.page,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: pad.top + 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('shoe-search-close'),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: ShoePalette.navy,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: widget.favorites
                      ? const Text(
                          'Favorites',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: ShoePalette.navy,
                          ),
                        )
                      : _SearchField(
                          controller: _field,
                          focus: _focus,
                          onClear: () => _field.clear(),
                        ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.favorites
                ? ValueListenableBuilder<Set<String>>(
                    valueListenable: ShoeStore.liked,
                    builder: (context, liked, _) => _Results(
                      shoes: [
                        for (final s in shoes)
                          if (liked.contains(s.id)) s,
                      ],
                      onOpen: _open,
                      showLike: true,
                      empty: const _Empty(
                        icon: Icons.favorite_border_rounded,
                        title: 'No favorites yet',
                        body: 'Tap the heart on any pair to save it here.',
                      ),
                    ),
                  )
                : _searchBody(),
          ),
        ],
      ),
    );
  }

  Widget _searchBody() {
    final q = _field.text.trim();
    final found = [
      for (final s in shoes)
        if (_matches(s, q)) s,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            children: [
              for (final (i, w) in _popular.indexed)
                ShoeEntrance(
                  delay: Duration(milliseconds: 260 + 50 * i),
                  offset: const Offset(24, 0),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _Chip(
                      key: ValueKey('shoe-search-chip-${w.toLowerCase()}'),
                      label: w,
                      selected: q.toLowerCase() == w.toLowerCase(),
                      onTap: () => _chip(w),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
          child: AnimatedSwitcher(
            duration: ShoeMotion.of(context, ShoeMotion.quick),
            child: Text(
              q.isEmpty
                  ? 'All pairs'
                  : '${found.length} result${found.length == 1 ? '' : 's'}',
              key: ValueKey('${q.isEmpty}-${found.length}'),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ShoePalette.grey,
              ),
            ),
          ),
        ),
        Expanded(
          child: _Results(
            shoes: found,
            onOpen: _open,
            empty: _Empty(
              icon: Icons.search_off_rounded,
              title: 'No pairs match “$q”',
              body: 'Try a style like running, court or knit.',
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focus,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: ShoePalette.tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: ShoePalette.navy, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('shoe-search-field'),
              controller: controller,
              focusNode: focus,
              textInputAction: TextInputAction.search,
              cursorColor: ShoePalette.navy,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ShoePalette.navy,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search shoes and styles',
                hintStyle: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: ShoePalette.navySoft,
                ),
              ),
            ),
          ),
          AnimatedScale(
            scale: controller.text.isEmpty ? 0 : 1,
            duration: ShoeMotion.of(context, ShoeMotion.quick),
            curve: Curves.easeOutBack,
            child: IconButton(
              key: const ValueKey('shoe-search-clear'),
              onPressed: onClear,
              icon: const Icon(
                Icons.close_rounded,
                size: 20,
                color: ShoePalette.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ShoePressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: ShoeMotion.of(context, ShoeMotion.quick),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? ShoePalette.navy : ShoePalette.page,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? ShoePalette.navy : ShoePalette.line,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : ShoePalette.navy,
          ),
        ),
      ),
    );
  }
}

/// The result list; it re-deals whenever the set of pairs changes.
class _Results extends StatelessWidget {
  const _Results({
    required this.shoes,
    required this.onOpen,
    required this.empty,
    this.showLike = false,
  });

  final List<Shoe> shoes;
  final void Function(Shoe shoe, Rect origin) onOpen;
  final Widget empty;
  final bool showLike;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return AnimatedSwitcher(
      duration: ShoeMotion.of(context, ShoeMotion.medium),
      switchInCurve: const Interval(0.3, 1),
      switchOutCurve: const Interval(0.5, 1),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: shoes.isEmpty
          ? KeyedSubtree(key: const ValueKey('empty'), child: empty)
          : ListView(
              key: ValueKey(shoes.map((s) => s.id).join(',')),
              padding: EdgeInsets.fromLTRB(16, 8, 16, pad.bottom + 24),
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                for (final (i, s) in shoes.indexed)
                  ShoeEntrance(
                    key: ValueKey('res-${s.id}'),
                    delay: Duration(milliseconds: 40 * math.min(i, 6)),
                    offset: const Offset(0, 22),
                    duration: const Duration(milliseconds: 460),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ResultTile(
                        shoe: s,
                        showLike: showLike,
                        onOpen: (r) => onOpen(s, r),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.shoe,
    required this.onOpen,
    required this.showLike,
  });

  final Shoe shoe;
  final ValueChanged<Rect> onOpen;
  final bool showLike;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: Stack(
        children: [
          Positioned.fill(
            child: ShoePressable(
              key: ValueKey('shoe-result-${shoe.id}'),
              scale: 0.97,
              onTap: () {
                final box = context.findRenderObject() as RenderBox;
                onOpen(box.localToGlobal(Offset.zero) & box.size);
              },
              child: _ResultCard(shoe: shoe),
            ),
          ),
          if (showLike)
            Positioned(
              right: 6,
              top: 0,
              bottom: 0,
              child: Center(
                child: LikeHeart(
                  shoeId: shoe.id,
                  tapKey: 'shoe-fav-like-${shoe.id}',
                  color: ShoePalette.navy,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A search result as a soft card; also rides the expand into the detail.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.shoe});

  final Shoe shoe;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ShoePalette.page,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ShoePalette.navy.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.only(right: 48),
      child: Row(
        children: [
          Container(
            width: 112,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ShoePalette.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(6),
            child: ShoePhoto(shoe: shoe),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shoe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ShoePalette.navy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  shoe.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontStyle: FontStyle.italic,
                    color: ShoePalette.navySoft,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  amount(shoe.price, dollar: true),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ShoePalette.navy,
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

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 64, 32, 0),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: ShoeMotion.of(context, ShoeMotion.slow),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: lerpDouble(0.85, 1, t), child: child),
        ),
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: ShoePalette.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: ShoePalette.navy),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ShoePalette.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: ShoePalette.grey),
            ),
          ],
        ),
      ),
    );
  }
}
