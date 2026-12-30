import 'package:flutter/material.dart';

import 'money_charts.dart';
import 'money_model.dart';
import 'money_style.dart';

/// Account statement. Opens with the ledger roll; the balance rolls, the
/// chart draws in and morphs between periods, and quick actions post real
/// transactions that slide into the list as the balance moves.
class MoneyAccountPage extends StatefulWidget {
  const MoneyAccountPage({super.key, required this.accountId});

  final String accountId;

  @override
  State<MoneyAccountPage> createState() => _MoneyAccountPageState();
}

class _MoneyAccountPageState extends State<MoneyAccountPage> {
  late String _account = widget.accountId;
  Period _period = Period.month;
  double? _scrub;

  /// Last balance shown, so the next change rolls from it.
  double? _shown;

  /// Floating "+$250.00" chip; a new key replays it.
  (double, int)? _delta;
  int _deltaSeq = 0;

  late List<double> _series = MoneyStore.series(_account, _period);
  late double _seriesBalance = MoneyStore.balance(_account);

  void _refreshSeries() {
    _series = MoneyStore.series(_account, _period);
    _seriesBalance = MoneyStore.balance(_account);
  }

  void _setPeriod(int i) => setState(() {
    _period = Period.values[i];
    _refreshSeries();
  });

  void _setAccount(int i) => setState(() {
    _shown = MoneyStore.balance(_account);
    _account = accounts[i].id;
    _refreshSeries();
  });

  void _act(String id) {
    final before = MoneyStore.balance(_account);
    final other = _account == 'checking' ? 'savings' : 'checking';
    switch (id) {
      case 'transfer':
        MoneyStore.post(
          account: _account,
          merchant: 'To ${accountById(other).name}',
          note: 'Instant transfer',
          amount: -100,
          category: SpendCategory.savings,
        );
        MoneyStore.post(
          account: other,
          merchant: 'From ${accountById(_account).name}',
          note: 'Instant transfer',
          amount: 100,
          category: SpendCategory.savings,
        );
      case 'deposit':
        MoneyStore.post(
          account: _account,
          merchant: 'Mobile check deposit',
          note: 'Check #1042',
          amount: 250,
          category: SpendCategory.income,
        );
      case 'send':
        MoneyStore.post(
          account: _account,
          merchant: 'Maya Chen',
          note: 'Concert tickets',
          amount: -25,
          category: SpendCategory.fun,
        );
      case 'request':
        MoneyStore.post(
          account: _account,
          merchant: 'Leo Park',
          note: 'Dinner split',
          amount: 40,
          category: SpendCategory.income,
        );
    }
    setState(() {
      _shown = before;
      _delta = (MoneyStore.balance(_account) - before, _deltaSeq++);
      _refreshSeries();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final account = accountById(_account);
    return Scaffold(
      backgroundColor: MoneyPalette.night,
      body: ValueListenableBuilder<List<Txn>>(
        valueListenable: MoneyStore.txns,
        builder: (context, _, _) {
          final balance = MoneyStore.balance(_account);
          if (balance != _seriesBalance) _refreshSeries();
          final items = MoneyStore.history(_account, _period);
          final inflow = items
              .where((t) => t.amount > 0)
              .fold(0.0, (s, t) => s + t.amount);
          final outflow = items
              .where((t) => t.amount < 0)
              .fold(0.0, (s, t) => s - t.amount);
          return Stack(
            children: [
              CustomScrollView(
                key: const ValueKey('money-account-scroll'),
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, pad.top + 8, 20, 0),
                    sliver: SliverList.list(
                      children: [
                        Row(
                          children: [
                            MoneyIconButton(
                              key: const ValueKey('money-account-back'),
                              icon: Icons.arrow_back_rounded,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  AnimatedSwitcher(
                                    duration: MoneyMotion.of(
                                      context,
                                      MoneyMotion.medium,
                                    ),
                                    child: Text(
                                      account.name,
                                      key: ValueKey(account.id),
                                      style: const TextStyle(
                                        color: MoneyPalette.text,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    account.mask,
                                    style: const TextStyle(
                                      color: MoneyPalette.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              width: 44,
                              child: ImageIcon(
                                AssetImage(moneyLogo),
                                color: MoneyPalette.violetSoft,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Center(
                          child: AnimatedSwitcher(
                            duration: MoneyMotion.of(
                              context,
                              MoneyMotion.quick,
                            ),
                            child: Text(
                              _scrub == null
                                  ? 'Current balance'
                                  : 'On this day',
                              key: ValueKey(_scrub == null),
                              style: const TextStyle(
                                color: MoneyPalette.muted,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 52,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _scrub != null
                                    ? Text(
                                        usd(_scrub!),
                                        key: const ValueKey(
                                          'money-account-balance',
                                        ),
                                        style: _balanceStyle,
                                      )
                                    : MoneyCountUp(
                                        key: const ValueKey(
                                          'money-account-balance',
                                        ),
                                        value: balance,
                                        from: _shown ?? balance * 0.85,
                                        style: _balanceStyle,
                                      ),
                              ),
                              if (_delta != null)
                                Positioned(
                                  top: -6,
                                  right: 0,
                                  child: _DeltaChip(
                                    key: ValueKey(_delta!.$2),
                                    amount: _delta!.$1,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        MoneyEntrance(
                          delay: const Duration(milliseconds: 380),
                          child: _Actions(onAct: _act),
                        ),
                        const SizedBox(height: 22),
                        MoneySegmented(
                          keyPrefix: 'money-period',
                          labels: [for (final p in Period.values) p.short],
                          selected: _period.index,
                          onPick: _setPeriod,
                          height: 40,
                        ),
                        const SizedBox(height: 14),
                        BalanceChart(
                          values: _series,
                          color: _account == 'savings'
                              ? MoneyPalette.mint
                              : MoneyPalette.violetSoft,
                          onScrub: (v) => setState(() => _scrub = v),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _Flow(
                              label: 'In',
                              value: inflow,
                              color: MoneyPalette.mint,
                              icon: Icons.south_west_rounded,
                            ),
                            const SizedBox(width: 10),
                            _Flow(
                              label: 'Out',
                              value: outflow,
                              color: MoneyPalette.coral,
                              icon: Icons.north_east_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        MoneySectionHeader(
                          title: 'Transactions',
                          trailing: Text(
                            _period.label,
                            style: const TextStyle(color: MoneyPalette.muted),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, pad.bottom + 96),
                    sliver: _TxnList(
                      // New account or period re-deals the list.
                      key: ValueKey('$_account-${_period.name}'),
                      items: items,
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 40,
                right: 40,
                bottom: pad.bottom + 14,
                child: MoneySegmented(
                  keyPrefix: 'money-acct',
                  labels: const ['Checking', 'Savings'],
                  selected: accounts.indexWhere((a) => a.id == _account),
                  onPick: _setAccount,
                  height: 50,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static const TextStyle _balanceStyle = TextStyle(
    color: MoneyPalette.text,
    fontSize: 42,
    fontWeight: FontWeight.w900,
    letterSpacing: -1.4,
  );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onAct});

  final ValueChanged<String> onAct;

  static const List<(String, String, String)> _items = [
    ('transfer', 'Transfer', 'images/moneymanagement/trans.png'),
    ('deposit', 'Deposit', 'images/moneymanagement/deposit.png'),
    ('send', 'Send', 'images/moneymanagement/send.png'),
    ('request', 'Request', 'images/moneymanagement/rec.png'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final (id, label, asset) in _items)
          Expanded(
            child: MoneyPressable(
              key: ValueKey('money-act-$id'),
              onTap: () => onAct(id),
              scale: 0.9,
              child: Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: MoneyPalette.card,
                      border: Border.all(color: MoneyPalette.line),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: ImageIcon(
                      AssetImage(asset),
                      color: MoneyPalette.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: MoneyPalette.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MoneyPalette.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: MoneyPalette.line),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: MoneyPalette.muted,
                      fontSize: 12,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyCountUp(
                      key: ValueKey('money-flow-${label.toLowerCase()}'),
                      value: value,
                      from: 0,
                      style: const TextStyle(
                        color: MoneyPalette.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Transactions grouped under day headers, cascading in.
class _TxnList extends StatelessWidget {
  const _TxnList({super.key, required this.items});

  final List<Txn> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 30),
          child: Center(
            child: Text(
              'No activity in this period',
              style: TextStyle(color: MoneyPalette.muted),
            ),
          ),
        ),
      );
    }
    final rows = <Widget>[];
    int? day;
    for (final (i, t) in items.indexed) {
      if (t.daysAgo != day) {
        day = t.daysAgo;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 8),
            child: Text(
              dayLabel(t.daysAgo).toUpperCase(),
              style: const TextStyle(
                color: MoneyPalette.faint,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
        );
      }
      rows.add(
        MoneyEntrance(
          key: ValueKey(t.id),
          delay: Duration(milliseconds: 60 * i.clamp(0, 8)),
          offset: const Offset(0, 22),
          child: _TxnRow(txn: t),
        ),
      );
    }
    return SliverList.list(children: rows);
  }
}

class _TxnRow extends StatelessWidget {
  const _TxnRow({required this.txn});

  final Txn txn;

  @override
  Widget build(BuildContext context) {
    final t = txn;
    final incoming = t.amount > 0;
    return Container(
      key: ValueKey('money-txn-${t.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MoneyPalette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: MoneyPalette.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: t.category.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(t.category.icon, color: t.category.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.merchant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MoneyPalette.text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${t.note} · ${t.time}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MoneyPalette.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            usd(t.amount, sign: true),
            style: TextStyle(
              color: incoming ? MoneyPalette.mint : MoneyPalette.text,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// "+$250.00" floats up off the balance and fades.
class _DeltaChip extends StatelessWidget {
  const _DeltaChip({super.key, required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final up = amount >= 0;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MoneyMotion.of(context, const Duration(milliseconds: 1600)),
        builder: (context, t, child) {
          final fade = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
          return Opacity(
            opacity: MoneyMotion.reduced(context) ? 0 : fade.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -26 * Curves.easeOutCubic.transform(t)),
              child: child,
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: (up ? MoneyPalette.mint : MoneyPalette.coral).withValues(
              alpha: 0.18,
            ),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            usd(amount, sign: true),
            style: TextStyle(
              color: up ? MoneyPalette.mint : MoneyPalette.coral,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
