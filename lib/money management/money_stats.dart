import 'package:flutter/material.dart';

import 'money_charts.dart';
import 'money_model.dart';
import 'money_style.dart';

/// Insights: this month's spending as a donut, budgets per category and a
/// six-month trend. Tapping a slice or a budget row highlights that
/// category in both places.
class InsightsTab extends StatefulWidget {
  const InsightsTab({super.key});

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ValueListenableBuilder<List<Txn>>(
      valueListenable: MoneyStore.txns,
      builder: (context, _, _) {
        final spend = MoneyStore.spendByCategory();
        final total = MoneyStore.monthSpend;
        final months = MoneyStore.monthlySpend;
        final last = months[months.length - 2];
        final change = (total - last) / last * 100;
        final sel = _selected == null ? null : spend[_selected!];
        return ListView(
          key: const ValueKey('money-insights-scroll'),
          padding: EdgeInsets.fromLTRB(20, pad.top + 10, 20, pad.bottom + 110),
          physics: const BouncingScrollPhysics(),
          children: [
            const MoneyEntrance(child: _TabTitle('Insights')),
            const SizedBox(height: 18),
            MoneyEntrance(
              delay: const Duration(milliseconds: 80),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spent this month',
                          style: TextStyle(
                            color: MoneyPalette.muted,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: MoneyCountUp(
                            key: const ValueKey('money-month-spend'),
                            value: total,
                            from: 0,
                            style: const TextStyle(
                              color: MoneyPalette.text,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (change > 0 ? MoneyPalette.coral : MoneyPalette.mint)
                              .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${change > 0 ? '▲' : '▼'} ${change.abs().toStringAsFixed(1)}% vs last month',
                      style: TextStyle(
                        color: change > 0
                            ? MoneyPalette.coral
                            : MoneyPalette.mint,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            MoneyEntrance(
              delay: const Duration(milliseconds: 160),
              child: Center(
                child: SpendDonut(
                  values: [for (final e in spend) e.$2],
                  colors: [for (final e in spend) e.$1.color],
                  selected: _selected,
                  onSelect: (i) => setState(() => _selected = i),
                  center: AnimatedSwitcher(
                    duration: MoneyMotion.of(context, MoneyMotion.medium),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.8, end: 1.0).animate(a),
                        child: child,
                      ),
                    ),
                    child: Column(
                      key: ValueKey(_selected),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          sel?.$1.icon ?? Icons.donut_large_rounded,
                          color: sel?.$1.color ?? MoneyPalette.violetSoft,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sel?.$1.label ?? 'All spending',
                          key: const ValueKey('money-donut-label'),
                          style: const TextStyle(
                            color: MoneyPalette.muted,
                            fontSize: 12.5,
                          ),
                        ),
                        Text(
                          usd(sel?.$2 ?? total, cents: false),
                          style: const TextStyle(
                            color: MoneyPalette.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (sel != null)
                          Text(
                            '${(sel.$2 / total * 100).round()}% of month',
                            style: TextStyle(
                              color: sel.$1.color,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            MoneyEntrance(
              delay: const Duration(milliseconds: 240),
              child: MoneySectionHeader(
                title: 'Budgets',
                trailing: Text(
                  '${spend.where((e) => e.$2 > (budgets[e.$1] ?? double.infinity)).length} over',
                  style: const TextStyle(color: MoneyPalette.muted),
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (final (i, (cat, value)) in spend.indexed)
              MoneyEntrance(
                delay: Duration(milliseconds: 300 + 60 * i),
                child: _BudgetRow(
                  category: cat,
                  spent: value,
                  budget: budgets[cat] ?? value,
                  selected: _selected == i,
                  dimmed: _selected != null && _selected != i,
                  onTap: () =>
                      setState(() => _selected = _selected == i ? null : i),
                  delay: Duration(milliseconds: 420 + 60 * i),
                ),
              ),
            const SizedBox(height: 16),
            MoneyEntrance(
              delay: const Duration(milliseconds: 520),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                decoration: BoxDecoration(
                  color: MoneyPalette.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: MoneyPalette.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '6-month trend',
                            style: TextStyle(
                              color: MoneyPalette.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          'avg ${usd(months.fold(0.0, (s, v) => s + v) / months.length, cents: false)}',
                          style: const TextStyle(
                            color: MoneyPalette.muted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    MonthBars(values: months, labels: monthLabels),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TabTitle extends StatelessWidget {
  const _TabTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ImageIcon(
          AssetImage(moneyLogo),
          color: MoneyPalette.violetSoft,
          size: 30,
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: MoneyPalette.text,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.category,
    required this.spent,
    required this.budget,
    required this.selected,
    required this.dimmed,
    required this.onTap,
    required this.delay,
  });

  final SpendCategory category;
  final double spent;
  final double budget;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final over = spent > budget;
    final d = MoneyMotion.of(context, MoneyMotion.medium);
    final reduced = MoneyMotion.reduced(context);
    final total = delay + const Duration(milliseconds: 900);
    final lead = delay.inMicroseconds / total.inMicroseconds;
    return MoneyPressable(
      key: ValueKey('money-budget-${category.name}'),
      onTap: onTap,
      scale: 0.98,
      child: AnimatedOpacity(
        duration: d,
        opacity: dimmed ? 0.45 : 1,
        child: AnimatedContainer(
          duration: d,
          curve: MoneyMotion.emphasized,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? category.color.withValues(alpha: 0.12)
                : MoneyPalette.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? category.color : MoneyPalette.line,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(category.icon, size: 18, color: category.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      category.label,
                      style: const TextStyle(
                        color: MoneyPalette.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    usd(spent, cents: false),
                    style: const TextStyle(
                      color: MoneyPalette.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    ' / ${usd(budget, cents: false)}',
                    style: const TextStyle(
                      color: MoneyPalette.faint,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (spent / budget).clamp(0.0, 1.0)),
                  duration: reduced ? Duration.zero : total,
                  curve: Interval(lead, 1, curve: MoneyMotion.emphasized),
                  builder: (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 7,
                    color: over ? MoneyPalette.coral : category.color,
                    backgroundColor: MoneyPalette.raised,
                  ),
                ),
              ),
              if (over) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Over by ${usd(spent - budget, cents: false)}',
                    style: const TextStyle(
                      color: MoneyPalette.coral,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
