import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'beauty_style.dart';
import 'beauty_widgets.dart';
import 'product_detail.dart';
import 'product_model.dart';
import 'profile_screen.dart';
import 'skin_quiz.dart';

class SkinProductScreen extends StatefulWidget {
  const SkinProductScreen({super.key});

  @override
  State<SkinProductScreen> createState() => _SkinProductScreenState();
}

class _SkinProductScreenState extends State<SkinProductScreen> {
  final TextEditingController _search = TextEditingController();
  final GlobalKey _bagKey = GlobalKey();

  SkinType? _skin = BeautyStore.mySkin;
  SortOrder _sort = SortOrder.popular;
  String _query = '';

  /// Bumps whenever the result set changes so the grid cascades back in.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    BeautyStore.skin.addListener(_onSkinChanged);
  }

  @override
  void dispose() {
    BeautyStore.skin.removeListener(_onSkinChanged);
    _search.dispose();
    super.dispose();
  }

  /// The quiz saved a new skin type: retitle and reshuffle the catalog.
  void _onSkinChanged() {
    if (mounted) _update(() => _skin = BeautyStore.mySkin);
  }

  List<ProductModel> get _results {
    final q = _query.trim().toLowerCase();
    final list = beautyProducts.where((p) {
      final skinOk = _skin == null || p.skinTypes.contains(_skin);
      final queryOk =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return skinOk && queryOk;
    }).toList();
    list.sort(
      (a, b) => switch (_sort) {
        SortOrder.popular => b.popularity.compareTo(a.popularity),
        SortOrder.rating => b.rating.compareTo(a.rating),
        SortOrder.priceLow => a.price.compareTo(b.price),
        SortOrder.priceHigh => b.price.compareTo(a.price),
      },
    );
    return list;
  }

  void _update(VoidCallback change) {
    setState(() {
      change();
      _generation++;
    });
  }

  void _open(ProductModel p) {
    Navigator.of(context).push(beautyRoute(ProductDetailScreen(product: p)));
  }

  void _quickAdd(ProductModel p, Rect? from) {
    final bag = globalRectOf(_bagKey);
    if (BeautyMotion.reduced(context) || from == null || bag == null) {
      BeautyStore.add(p);
      return;
    }
    flyToBag(
      context: context,
      image: p.image,
      from: from,
      to: bag,
      onArrive: () => BeautyStore.add(p),
    );
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<SortOrder>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SortSheet(current: _sort),
    );
    if (picked != null && picked != _sort) _update(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: BeautyPalette.background,
      body: SafeArea(
        bottom: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(
                child: BeautyEntrance(
                  delay: const Duration(milliseconds: 80),
                  child: _buildProfileBanner(),
                ),
              ),
              SliverToBoxAdapter(
                child: BeautyEntrance(
                  delay: const Duration(milliseconds: 150),
                  child: _buildSearch(),
                ),
              ),
              SliverToBoxAdapter(
                child: BeautyEntrance(
                  delay: const Duration(milliseconds: 210),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: SkinTypeChips(
                      selected: _skin,
                      onSelected: (t) => _update(() => _skin = t),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildResultsBar(results.length)),
              if (results.isEmpty)
                SliverToBoxAdapter(child: _buildEmpty())
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(18, 0, 18, 28 + bottom),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.62,
                        ),
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final p = results[i];
                      return BeautyEntrance(
                        key: ValueKey('$_generation-${p.id}'),
                        // First load waits for the header; re-filters snap in.
                        delay: Duration(
                          milliseconds:
                              (_generation == 0 ? 260 : 40) +
                              (_generation == 0 ? 70 : 50) * math.min(i, 5),
                        ),
                        offset: 30,
                        scaleFrom: 0.94,
                        child: ProductCard(
                          product: p,
                          onOpen: () => _open(p),
                          onQuickAdd: (rect) => _quickAdd(p, rect),
                          sheenPhase: (i * 0.14) % 1,
                        ),
                      );
                    }, childCount: results.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final title = _skin == null ? 'All Skin Types' : '${_skin!.label} Skin';
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
      child: Row(
        children: [
          BeautyIconButton(
            key: const ValueKey('beauty-back'),
            icon: Icons.arrow_back_rounded,
            semanticLabel: 'Back',
            onTap: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: BeautyMotion.medium,
                  transitionBuilder: (child, a) {
                    final incoming = child.key == ValueKey(title);
                    return FadeTransition(
                      opacity: CurvedAnimation(
                        parent: a,
                        curve: incoming
                            ? const Interval(0.35, 1)
                            : const Interval(0.5, 1),
                      ),
                      child: SlideTransition(
                        position: Tween(
                          begin: Offset(0, incoming ? 0.5 : -0.5),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    title,
                    key: ValueKey(title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BeautyPalette.ink,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'Skincare catalog',
                  style: TextStyle(fontSize: 12, color: BeautyPalette.muted),
                ),
              ],
            ),
          ),
          KeyedSubtree(
            key: _bagKey,
            child: BeautyBagButton(onTap: () => showBeautyBag(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: BeautyPressable(
        key: const ValueKey('beauty-profile-banner'),
        scale: 0.98,
        onTap: () =>
            Navigator.of(context).push(beautyRoute(const UserProfile())),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFFFCE1F0), Color(0xFFFDEBDD)],
            ),
          ),
          child: Row(
            children: [
              const Hero(
                tag: profileHeroTag,
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                  backgroundImage: beautyAvatar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ValueListenableBuilder<SkinType>(
                  valueListenable: BeautyStore.skin,
                  builder: (context, skin, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hi, Jelly',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: BeautyPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedSwitcher(
                        duration: BeautyMotion.medium,
                        child: Text(
                          '${skin.label} skin · '
                          '${(skin.report.$1 * 100).round()}% hydrated',
                          key: ValueKey(skin),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: BeautyPalette.roseDeep,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SkinQuizPrompt(onTap: () => openSkinQuiz(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: BeautyPalette.field,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(
              Icons.search_rounded,
              color: BeautyPalette.muted,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const ValueKey('beauty-search'),
                controller: _search,
                onChanged: (v) => _update(() => _query = v),
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 15, color: BeautyPalette.ink),
                decoration: const InputDecoration(
                  hintText: 'Search products for skin',
                  hintStyle: TextStyle(color: BeautyPalette.muted),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: BeautyMotion.quick,
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: _query.isEmpty
                  ? const SizedBox(width: 12)
                  : IconButton(
                      key: const ValueKey('beauty-search-clear'),
                      onPressed: () {
                        _search.clear();
                        _update(() => _query = '');
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: BeautyPalette.muted,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsBar(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Row(
        children: [
          RollingNumber(
            key: const ValueKey('beauty-result-count'),
            value: count.toDouble(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: BeautyPalette.ink,
            ),
          ),
          const Expanded(
            child: Text(
              ' Products Result',
              style: TextStyle(fontSize: 13, color: BeautyPalette.muted),
            ),
          ),
          BeautyPressable(
            key: const ValueKey('beauty-sort'),
            onTap: _pickSort,
            scale: 0.94,
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: BeautyPalette.field,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text(
                    'Sort by',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: BeautyPalette.ink,
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _sort == SortOrder.priceHigh ? 0.5 : 0,
                    duration: BeautyMotion.medium,
                    child: const Icon(
                      Icons.arrow_downward_rounded,
                      size: 15,
                      color: BeautyPalette.ink,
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

  Widget _buildEmpty() {
    return BeautyEntrance(
      key: ValueKey('empty-$_generation'),
      child: const Padding(
        padding: EdgeInsets.fromLTRB(40, 40, 40, 40),
        child: Column(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: BeautyPalette.blush,
              child: Icon(
                Icons.spa_outlined,
                color: BeautyPalette.roseDeep,
                size: 30,
              ),
            ),
            SizedBox(height: 14),
            Text(
              'No matches yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: BeautyPalette.ink,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Try another skin type or search term.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: BeautyPalette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.current});

  final SortOrder current;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: BeautyPalette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        18,
        18,
        18 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Sort by',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: BeautyPalette.ink,
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, o) in SortOrder.values.indexed)
            BeautyEntrance(
              delay: Duration(milliseconds: 50 * i),
              child: BeautyPressable(
                key: ValueKey('beauty-sort-${o.name}'),
                onTap: () => Navigator.of(context).pop(o),
                scale: 0.98,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: o == current
                        ? BeautyPalette.blush
                        : BeautyPalette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: o == current
                          ? BeautyPalette.mauve
                          : BeautyPalette.line,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          o.label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: o == current
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: BeautyPalette.ink,
                          ),
                        ),
                      ),
                      if (o == current)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: BeautyPalette.roseDeep,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
