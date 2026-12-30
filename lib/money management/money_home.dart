import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'money_card.dart';
import 'money_checking.dart';
import 'money_goals.dart';
import 'money_model.dart';
import 'money_stats.dart';
import 'money_style.dart';
import 'money_tabbar.dart';
import 'money_transitions.dart';

/// App shell: Wallet, Insights and Goals tabs under a Liquid Glass tab bar.
class MoneyHome extends StatefulWidget {
  const MoneyHome({super.key});

  @override
  State<MoneyHome> createState() => _MoneyHomeState();
}

class _MoneyHomeState extends State<MoneyHome> {
  int _tab = 0;

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final tabs = [
      _WalletTab(onTab: _go),
      const InsightsTab(),
      const GoalsTab(),
    ];
    return Scaffold(
      backgroundColor: MoneyPalette.night,
      body: Stack(
        children: [
          Positioned.fill(
            child: MoneyFadeThrough(
              child: KeyedSubtree(key: ValueKey(_tab), child: tabs[_tab]),
            ),
          ),
          // Fade the content into the night just under the glass so the
          // bar reads cleanly without hiding what scrolls behind it.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: pad.bottom + 70,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x0007061A), Color(0x9907061A)],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: math.max(pad.bottom, 12) + 4,
            child: GlassTabBar(items: moneyTabs, selected: _tab, onPick: _go),
          ),
        ],
      ),
    );
  }
}

class _WalletTab extends StatelessWidget {
  const _WalletTab({required this.onTab});

  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ListView(
      key: const ValueKey('money-wallet-scroll'),
      padding: EdgeInsets.fromLTRB(20, pad.top + 10, 20, pad.bottom + 110),
      physics: const BouncingScrollPhysics(),
      children: [
        const MoneyEntrance(child: _Header(title: 'Wallet')),
        const SizedBox(height: 20),
        const MoneyEntrance(
          delay: Duration(milliseconds: 80),
          child: _NetWorth(),
        ),
        const SizedBox(height: 20),
        const MoneyEntrance(
          delay: Duration(milliseconds: 160),
          offset: Offset(0, 60),
          duration: Duration(milliseconds: 800),
          child: _CardDeck(),
        ),
        const SizedBox(height: 26),
        const MoneyEntrance(
          delay: Duration(milliseconds: 300),
          child: MoneySectionHeader(title: 'Accounts'),
        ),
        const SizedBox(height: 10),
        for (final (i, a) in accounts.indexed)
          MoneyEntrance(
            delay: Duration(milliseconds: 360 + 80 * i),
            child: _AccountRow(account: a),
          ),
        const SizedBox(height: 18),
        const MoneyEntrance(
          delay: Duration(milliseconds: 480),
          child: MoneySectionHeader(title: 'Explore'),
        ),
        const SizedBox(height: 10),
        MoneyEntrance(
          delay: const Duration(milliseconds: 540),
          offset: const Offset(60, 0),
          child: _Explore(onTab: onTab),
        ),
      ],
    );
  }
}

/// Wing logo, page title and the member's avatar.
class _Header extends StatelessWidget {
  const _Header({required this.title});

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
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: MoneyPalette.text,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: MoneyPalette.violetGradient,
          ),
          child: const CircleAvatar(
            radius: 19,
            backgroundImage: moneyAvatar,
            backgroundColor: MoneyPalette.card,
          ),
        ),
      ],
    );
  }
}

class _NetWorth extends StatelessWidget {
  const _NetWorth();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, double>>(
      valueListenable: MoneyStore.balances,
      builder: (context, _, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total balance',
            style: TextStyle(color: MoneyPalette.muted, fontSize: 13.5),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyCountUp(
                    key: const ValueKey('money-networth'),
                    value: MoneyStore.netWorth,
                    duration: const Duration(milliseconds: 1400),
                    style: const TextStyle(
                      color: MoneyPalette.text,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MoneyPalette.mint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: MoneyPalette.mint,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '6.2%',
                      style: TextStyle(
                        color: MoneyPalette.mint,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The card deck. Tapping a card peeking behind lifts it out of the stack
/// and drops it in front; tapping the front card flips it. Actions below
/// flip, freeze or pay with the front card.
class _CardDeck extends StatefulWidget {
  const _CardDeck();

  @override
  State<_CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<_CardDeck> with TickerProviderStateMixin {
  /// Indices into [walletCards], front first.
  List<int> _order = [0, 1, 2];
  bool _flipped = false;
  bool _paying = false;

  /// The card being shuffled to the front, and the lift animation.
  int? _lifting;
  late final AnimationController _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );

  static const double _peek = 20;

  WalletCard get _front => walletCards[_order.first];

  @override
  void dispose() {
    _lift.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _bringForward(int card) async {
    if (_lifting != null) return;
    setState(() {
      _flipped = false;
      _paying = false;
    });
    if (MoneyMotion.reduced(context)) {
      setState(() => _order = [card, ..._order.where((c) => c != card)]);
      return;
    }
    setState(() => _lifting = card);
    var swapped = false;
    void swap() {
      if (!swapped && _lift.value >= 0.5) {
        swapped = true;
        setState(() => _order = [card, ..._order.where((c) => c != card)]);
      }
    }

    _lift.addListener(swap);
    await _lift.forward(from: 0);
    _lift.removeListener(swap);
    if (mounted) setState(() => _lifting = null);
  }

  void _flip() => setState(() {
    _flipped = !_flipped;
    _paying = false;
  });

  void _freeze() => MoneyStore.toggleFreeze(_front.id);

  Future<void> _pay() async {
    if (MoneyStore.frozen.value.contains(_front.id)) {
      _shake.forward(from: 0);
      return;
    }
    setState(() {
      _flipped = false;
      _paying = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 2800));
    if (mounted) setState(() => _paying = false);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: MoneyStore.frozen,
      builder: (context, frozen, _) {
        final isFrozen = frozen.contains(_front.id);
        return Column(
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final cardH = box.maxWidth / WalletCardView.aspect;
                return SizedBox(
                  height: cardH + _peek * 2,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_lift, _shake]),
                    builder: (context, _) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Back to front so the front card paints last.
                        for (final card in _paintOrder())
                          _positioned(card, cardH, box.maxWidth, frozen),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Action(
                  key: const ValueKey('money-card-flip'),
                  icon: _flipped
                      ? Icons.credit_card_rounded
                      : Icons.visibility_rounded,
                  label: _flipped ? 'Hide' : 'Details',
                  onTap: _flip,
                ),
                const SizedBox(width: 10),
                _Action(
                  key: const ValueKey('money-card-freeze'),
                  icon: Icons.ac_unit_rounded,
                  label: isFrozen ? 'Unfreeze' : 'Freeze',
                  active: isFrozen,
                  onTap: _freeze,
                ),
                const SizedBox(width: 10),
                _Action(
                  key: const ValueKey('money-card-pay'),
                  icon: Icons.contactless_rounded,
                  label: _paying ? 'Hold near' : 'Pay',
                  active: _paying,
                  onTap: _pay,
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Fade the old line out before the new one comes in, and let
            // the box ease between their heights.
            AnimatedSize(
              duration: MoneyMotion.size(context, MoneyMotion.medium),
              curve: MoneyMotion.emphasized,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: MoneyMotion.of(context, MoneyMotion.medium),
                switchInCurve: const Interval(0.4, 1),
                switchOutCurve: const Interval(0.6, 1),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
                child: _CardInfo(key: ValueKey(_front.id), card: _front),
              ),
            ),
          ],
        );
      },
    );
  }

  /// While a card is lifting, it stays behind until the swap at halfway.
  List<int> _paintOrder() => _order.reversed.toList();

  Widget _positioned(int card, double cardH, double width, Set<String> frozen) {
    final depth = _order.indexOf(card);
    final c = walletCards[card];
    final top = _peek * (2 - depth);
    final scale = 1 - 0.06 * depth;
    var dy = 0.0;
    var tilt = 0.0;
    if (_lifting == card) {
      // Up and out of the stack, then down into the front slot.
      final t = _lift.value;
      final arc = math.sin(t * math.pi);
      dy = -cardH * 0.72 * arc;
      tilt = -0.06 * arc;
    }
    var dx = 0.0;
    if (depth == 0 && _shake.isAnimating) {
      final t = _shake.value;
      dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
    }
    return AnimatedPositioned(
      key: ValueKey('money-card-${c.id}'),
      duration: MoneyMotion.of(context, const Duration(milliseconds: 520)),
      curve: MoneyMotion.emphasized,
      left: 0,
      width: width,
      top: top,
      height: cardH,
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.rotate(
          angle: tilt,
          child: AnimatedScale(
            duration: MoneyMotion.of(
              context,
              const Duration(milliseconds: 520),
            ),
            curve: MoneyMotion.emphasized,
            scale: scale,
            alignment: Alignment.topCenter,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => depth == 0 ? _flip() : _bringForward(card),
              child: WalletCardView(
                card: c,
                flipped: depth == 0 && _flipped,
                frozen: frozen.contains(c.id),
                paying: depth == 0 && _paying,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final d = MoneyMotion.of(context, MoneyMotion.medium);
    return Expanded(
      child: MoneyPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: d,
          curve: MoneyMotion.emphasized,
          height: 48,
          decoration: BoxDecoration(
            color: active
                ? MoneyPalette.violet.withValues(alpha: 0.22)
                : MoneyPalette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? MoneyPalette.violetSoft : MoneyPalette.line,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? MoneyPalette.violetSoft : MoneyPalette.text,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: AnimatedSwitcher(
                  duration: d,
                  child: Text(
                    label,
                    key: ValueKey(label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MoneyPalette.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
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

/// One line about the front card: available funds or credit used.
class _CardInfo extends StatelessWidget {
  const _CardInfo({super.key, required this.card});

  final WalletCard card;

  @override
  Widget build(BuildContext context) {
    final (title, value, used, cap) = switch (card.id) {
      'credit' => (
        'Credit used',
        usd(MoneyStore.balance('credit')),
        MoneyStore.balance('credit'),
        card.limit!,
      ),
      'virtual' => ('Online spend this month', usd(15.99), 15.99, 500.0),
      _ => (
        'Available in Checking',
        usd(MoneyStore.balance('checking')),
        MoneyStore.balance('checking'),
        0.0,
      ),
    };
    return Container(
      key: const ValueKey('money-card-info'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MoneyPalette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: MoneyPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: MoneyPalette.muted,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: MoneyPalette.text,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              if (cap > 0)
                Text(
                  ' / ${usd(cap, cents: false)}',
                  style: const TextStyle(
                    color: MoneyPalette.faint,
                    fontSize: 12.5,
                  ),
                ),
            ],
          ),
          if (cap > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: used / cap),
                duration: MoneyMotion.of(
                  context,
                  const Duration(milliseconds: 900),
                ),
                curve: MoneyMotion.emphasized,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  color: card.accent,
                  backgroundColor: MoneyPalette.raised,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final a = account;
    return MoneyPressable(
      key: ValueKey('money-account-${a.id}'),
      scale: 0.98,
      onTap: () =>
          Navigator.of(context)
              .push(moneyLedgerRoute<void>(MoneyAccountPage(accountId: a.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MoneyPalette.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: MoneyPalette.line),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: MoneyPalette.raised,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Image.asset(a.icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MoneyPalette.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${a.mask} · ${a.apy}% APY',
                    style: const TextStyle(
                      color: MoneyPalette.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            ValueListenableBuilder<Map<String, double>>(
              valueListenable: MoneyStore.balances,
              builder: (context, b, _) => MoneyCountUp(
                key: ValueKey('money-balance-${a.id}'),
                value: b[a.id] ?? 0,
                style: const TextStyle(
                  color: MoneyPalette.text,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: MoneyPalette.faint),
          ],
        ),
      ),
    );
  }
}

class _Explore extends StatelessWidget {
  const _Explore({required this.onTab});

  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (
        'budget',
        'images/moneymanagement/credit.png',
        'Plan your\nmonthly budget',
        () => onTab(1),
      ),
      (
        'goals',
        'images/moneymanagement/jar.png',
        'Grow your\nsavings goals',
        () => onTab(2),
      ),
      (
        'cash',
        'images/moneymanagement/wallet.png',
        'See where your\ncash goes',
        () => Navigator.of(context).push(
          moneyLedgerRoute<void>(const MoneyAccountPage(accountId: 'checking')),
        ),
      ),
    ];
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: tiles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final (id, asset, label, onTap) = tiles[i];
          return MoneyPressable(
            key: ValueKey('money-explore-$id'),
            onTap: onTap,
            child: Container(
              width: 140,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    i == 0 ? const Color(0xFF3A2A9E) : MoneyPalette.raised,
                    MoneyPalette.card,
                  ],
                ),
                border: Border.all(color: MoneyPalette.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(asset, width: 44, height: 44),
                  const Spacer(),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MoneyPalette.text,
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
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
