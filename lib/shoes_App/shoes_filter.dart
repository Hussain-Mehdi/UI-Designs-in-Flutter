import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shoes_model.dart';
import 'shoes_style.dart';

enum ShoeSort {
  featured('Featured'),
  low('Price: Low'),
  high('Price: High'),
  name('Name A–Z');

  const ShoeSort(this.label);
  final String label;
}

/// Sorting and a price window applied to the collection list.
class ShoeFilter {
  const ShoeFilter({this.sort = ShoeSort.featured, this.price = full});

  static const RangeValues full = RangeValues(100, 200);

  final ShoeSort sort;
  final RangeValues price;

  bool get active => sort != ShoeSort.featured || price != full;

  List<Shoe> apply(List<Shoe> list) {
    final out = [
      for (final s in list)
        if (s.price >= price.start && s.price <= price.end) s,
    ];
    switch (sort) {
      case ShoeSort.featured:
        break;
      case ShoeSort.low:
        out.sort((a, b) => a.price.compareTo(b.price));
      case ShoeSort.high:
        out.sort((a, b) => b.price.compareTo(a.price));
      case ShoeSort.name:
        out.sort((a, b) => a.name.compareTo(b.name));
    }
    return out;
  }

  /// Identifies the result so the list can re-deal when it changes.
  String get signature =>
      '${sort.name}-${price.start.round()}-${price.end.round()}';
}

/// Filter & sort sheet for [category]; resolves to the new filter, or null
/// when dismissed.
Future<ShoeFilter?> showFilterSheet(
  BuildContext context, {
  required ShoeFilter current,
  required ShoeCategory category,
}) => showModalBottomSheet<ShoeFilter>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: ShoePalette.cartPanel.withValues(alpha: 0.45),
  builder: (_) => _FilterSheet(current: current, category: category),
);

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.current, required this.category});

  final ShoeFilter current;
  final ShoeCategory category;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ShoeSort _sort = widget.current.sort;
  late RangeValues _price = widget.current.price;

  ShoeFilter get _filter => ShoeFilter(sort: _sort, price: _price);

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final count = _filter.apply(shoesIn(widget.category)).length;
    return Container(
      key: const ValueKey('shoe-filter-sheet'),
      decoration: const BoxDecoration(
        color: ShoePalette.page,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, math.max(pad.bottom, 16) + 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ShoePalette.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filter & Sort',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: ShoePalette.navy,
                  ),
                ),
              ),
              AnimatedOpacity(
                opacity: _filter.active ? 1 : 0.35,
                duration: ShoeMotion.of(context, ShoeMotion.quick),
                child: TextButton(
                  key: const ValueKey('shoe-filter-reset'),
                  onPressed: _filter.active
                      ? () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _sort = ShoeSort.featured;
                            _price = ShoeFilter.full;
                          });
                        }
                      : null,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ShoePalette.navy,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _Label('Sort by'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, s) in ShoeSort.values.indexed)
                ShoeEntrance(
                  delay: Duration(milliseconds: 120 + 50 * i),
                  offset: const Offset(0, 14),
                  child: _SortChip(
                    key: ValueKey('shoe-sort-${s.name}'),
                    label: s.label,
                    selected: s == _sort,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _sort = s);
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: _Label('Price range')),
              Text(
                '\$${_price.start.round()} – \$${_price.end.round()}',
                key: const ValueKey('shoe-filter-range'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ShoePalette.navy,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ShoePalette.navy,
              inactiveTrackColor: ShoePalette.line,
              thumbColor: ShoePalette.navy,
              overlayColor: ShoePalette.navy.withValues(alpha: 0.1),
              trackHeight: 4,
              showValueIndicator: ShowValueIndicator.never,
              rangeTickMarkShape: const RoundRangeSliderTickMarkShape(
                tickMarkRadius: 0,
              ),
            ),
            child: RangeSlider(
              key: const ValueKey('shoe-filter-slider'),
              min: ShoeFilter.full.start,
              max: ShoeFilter.full.end,
              divisions: 20,
              values: _price,
              onChanged: (v) {
                if (v != _price) HapticFeedback.selectionClick();
                setState(() => _price = v);
              },
            ),
          ),
          const SizedBox(height: 18),
          _ApplyButton(
            count: count,
            onTap: () => Navigator.of(context).pop(_filter),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: ShoePalette.grey,
    ),
  );
}

class _SortChip extends StatelessWidget {
  const _SortChip({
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
    final d = ShoeMotion.of(context, ShoeMotion.quick);
    return ShoePressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: d,
        curve: Curves.easeOut,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? ShoePalette.navy : ShoePalette.tint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSize(
              duration: ShoeMotion.size(context, ShoeMotion.quick),
              curve: Curves.easeOut,
              child: selected
                  ? const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : ShoePalette.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Show 4 pairs": the number rolls as the filter changes.
class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final none = count == 0;
    return ShoePressable(
      key: const ValueKey('shoe-filter-apply'),
      onTap: none ? null : onTap,
      child: AnimatedContainer(
        duration: ShoeMotion.of(context, ShoeMotion.quick),
        height: 54,
        decoration: BoxDecoration(
          color: none ? ShoePalette.line : ShoePalette.cartPanel,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: ShoeMotion.of(context, ShoeMotion.quick),
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.5),
                end: Offset.zero,
              ).animate(a),
              child: child,
            ),
          ),
          child: Text(
            none
                ? 'No pairs in this range'
                : 'Show $count pair${count == 1 ? '' : 's'}',
            key: ValueKey('shoe-filter-count-$count'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: none ? ShoePalette.grey : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
