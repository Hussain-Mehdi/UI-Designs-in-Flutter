import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bank_widgets.dart';
import 'dashboard.dart';

class BankHomeScreen extends StatefulWidget {
  const BankHomeScreen({super.key});

  @override
  State<BankHomeScreen> createState() => _BankHomeScreenState();
}

class _BankHomeScreenState extends State<BankHomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _menuController;
  late final AnimationController _sheenController;

  double _balance = 38704.25;
  // Starts at zero so the balance counts up on launch.
  double _previousBalance = 0;

  /// Transaction that was just added; its row plays a one-time highlight.
  String? _freshTxId;

  /// Signed amount of the latest balance change, shown as a floating chip.
  double? _lastDelta;

  /// Bumped on every balance change so one-shot effects replay.
  int _balanceEvent = 0;
  bool _hideBalance = false;
  bool _menuOpen = false;
  double _monthlyGoal = 52000.0;

  late final List<_BankContact> _contacts = const [
    _BankContact(
      name: 'Liam Brooks',
      avatarAsset: 'images/bankapp/pot1.jpg',
      message: 'Split dinner at Oak & Salt',
      amount: 48.50,
      isIncoming: true,
      time: '12m ago',
      txId: '#BK-48274',
    ),
    _BankContact(
      name: 'Maya Patel',
      avatarAsset: 'images/bankapp/pot3.jpg',
      message: 'Monthly apartment utilities',
      amount: 120.00,
      isIncoming: false,
      time: '2h ago',
      txId: '#BK-48251',
    ),
    _BankContact(
      name: 'Noah Carter',
      avatarAsset: 'images/bankapp/pot4.jpg',
      message: 'Refund for concert tickets',
      amount: 85.00,
      isIncoming: true,
      time: 'Yesterday',
      txId: '#BK-48199',
    ),
  ];

  late final List<_BankActivity> _activities = [
    const _BankActivity(
      title: 'Shell Station',
      subtitle: 'Fuel refill · 25 LTR',
      icon: Icons.local_gas_station_rounded,
      primaryLabel: 'AMOUNT',
      primaryValue: '25',
      primaryUnit: 'LTR',
      secondaryLabel: 'WITHDRAW',
      amount: 34.45,
      isIncoming: false,
      dateLabel: 'Today · 2:45 PM',
      txId: '#BK-48291',
      confirmationMessage: 'You successfully have refilled the car.',
    ),
    const _BankActivity(
      title: 'Liam Brooks',
      avatarAsset: 'images/bankapp/pot1.jpg',
      subtitle: 'Split dinner transfer',
      icon: Icons.arrow_downward_rounded,
      primaryLabel: 'FROM',
      primaryValue: 'Liam',
      primaryUnit: '',
      secondaryLabel: 'RECEIVED',
      amount: 48.50,
      isIncoming: true,
      dateLabel: 'Today · 12:18 PM',
      txId: '#BK-48274',
      confirmationMessage: 'You received a transfer from Liam Brooks.',
    ),
    const _BankActivity(
      title: 'City Electric',
      subtitle: 'Monthly utility bill',
      icon: Icons.receipt_long_rounded,
      primaryLabel: 'PERIOD',
      primaryValue: 'Dec',
      primaryUnit: '2026',
      secondaryLabel: 'PAID',
      amount: 64.20,
      isIncoming: false,
      dateLabel: 'Yesterday · 6:05 PM',
      txId: '#BK-48220',
      confirmationMessage: 'Your electricity bill has been paid.',
    ),
    const _BankActivity(
      title: 'Stripe Payout',
      subtitle: 'Invoice #1042 settlement',
      icon: Icons.account_balance_rounded,
      primaryLabel: 'SOURCE',
      primaryValue: 'Stripe',
      primaryUnit: '',
      secondaryLabel: 'RECEIVED',
      amount: 1280.00,
      isIncoming: true,
      dateLabel: 'Dec 19 · 9:12 AM',
      txId: '#BK-48208',
      confirmationMessage: 'Your payout settled into your wallet.',
    ),
    const _BankActivity(
      title: 'Blue Bottle Coffee',
      subtitle: 'Café & pastries',
      icon: Icons.local_cafe_rounded,
      primaryLabel: 'ITEMS',
      primaryValue: '3',
      primaryUnit: 'QTY',
      secondaryLabel: 'PAID',
      amount: 14.80,
      isIncoming: false,
      dateLabel: 'Dec 18 · 8:42 AM',
      txId: '#BK-48195',
      confirmationMessage: 'Card payment completed at Blue Bottle Coffee.',
    ),
    const _BankActivity(
      title: 'Noah Carter',
      avatarAsset: 'images/bankapp/pot4.jpg',
      subtitle: 'Concert ticket refund',
      icon: Icons.arrow_downward_rounded,
      primaryLabel: 'FROM',
      primaryValue: 'Noah',
      primaryUnit: '',
      secondaryLabel: 'RECEIVED',
      amount: 85.00,
      isIncoming: true,
      dateLabel: 'Dec 17 · 4:20 PM',
      txId: '#BK-48182',
      confirmationMessage: 'Noah Carter refunded your ticket share.',
    ),
    const _BankActivity(
      title: 'Whole Foods Market',
      subtitle: 'Weekly groceries',
      icon: Icons.shopping_bag_rounded,
      primaryLabel: 'ITEMS',
      primaryValue: '14',
      primaryUnit: 'QTY',
      secondaryLabel: 'PAID',
      amount: 142.35,
      isIncoming: false,
      dateLabel: 'Dec 16 · 5:51 PM',
      txId: '#BK-48169',
      confirmationMessage: 'Your grocery purchase has been completed.',
    ),
    const _BankActivity(
      title: 'Cloud+ Storage',
      subtitle: 'Monthly subscription',
      icon: Icons.cloud_outlined,
      primaryLabel: 'PLAN',
      primaryValue: '2',
      primaryUnit: 'TB',
      secondaryLabel: 'PAID',
      amount: 9.99,
      isIncoming: false,
      dateLabel: 'Dec 15 · 11:00 AM',
      txId: '#BK-48154',
      confirmationMessage: 'Your monthly subscription renewed cleanly.',
    ),
    const _BankActivity(
      title: 'Maya Patel',
      avatarAsset: 'images/bankapp/pot3.jpg',
      subtitle: 'Apartment utilities share',
      icon: Icons.arrow_upward_rounded,
      primaryLabel: 'TO',
      primaryValue: 'Maya',
      primaryUnit: '',
      secondaryLabel: 'SENT',
      amount: 120.00,
      isIncoming: false,
      dateLabel: 'Dec 14 · 3:15 PM',
      txId: '#BK-48141',
      confirmationMessage: 'Your transfer to Maya Patel was completed.',
    ),
    const _BankActivity(
      title: 'Delta Air Lines',
      subtitle: 'Flight booking · SFO–NYC',
      icon: Icons.flight_takeoff_rounded,
      primaryLabel: 'TICKET',
      primaryValue: 'DL',
      primaryUnit: '418',
      secondaryLabel: 'PAID',
      amount: 386.00,
      isIncoming: false,
      dateLabel: 'Dec 12 · 10:30 AM',
      txId: '#BK-48120',
      confirmationMessage: 'Your flight reservation has been confirmed.',
    ),
  ];

  static const List<_RadialAction> _actions = [
    _RadialAction(
      id: 'gas',
      label: 'Gas',
      icon: Icons.local_gas_station_rounded,
      angleDeg: 168,
      sheetTitle: 'Refill Car',
      sheetSubtitle: 'Authorize a direct pump payment from your wallet.',
      presets: [25, 34.45, 50, 75],
      primaryLabel: 'AMOUNT',
      secondaryLabel: 'WITHDRAW',
      merchant: 'Shell Station',
      confirmationMessage: 'You successfully have refilled the car.',
      isIncoming: false,
    ),
    _RadialAction(
      id: 'withdraw',
      label: 'Withdraw',
      icon: Icons.arrow_upward_rounded,
      angleDeg: 135,
      sheetTitle: 'Transfer Out',
      sheetSubtitle: 'Move funds immediately to your linked debit card.',
      presets: [100, 250, 500, 1000],
      primaryLabel: 'CARD',
      secondaryLabel: 'WITHDRAW',
      merchant: 'Visa Debit •• 4092',
      confirmationMessage: 'Your transfer has been initiated.',
      isIncoming: false,
    ),
    _RadialAction(
      id: 'report',
      label: 'Report',
      icon: Icons.bar_chart_rounded,
      angleDeg: 90,
      sheetTitle: 'Spending Report',
      sheetSubtitle: 'Monthly breakdown across active categories.',
      presets: [],
      primaryLabel: '',
      secondaryLabel: '',
      merchant: '',
      confirmationMessage: '',
      isIncoming: false,
    ),
    _RadialAction(
      id: 'request',
      label: 'Request',
      icon: Icons.arrow_downward_rounded,
      angleDeg: 45,
      sheetTitle: 'Request Funds',
      sheetSubtitle: 'Generate a direct settlement request link.',
      presets: [25, 50, 120, 200],
      primaryLabel: 'CONTACT',
      secondaryLabel: 'REQUESTED',
      merchant: 'Maya Patel',
      confirmationMessage: 'Your payment request has been settled.',
      isIncoming: true,
    ),
    _RadialAction(
      id: 'bill',
      label: 'Bill',
      icon: Icons.receipt_long_rounded,
      angleDeg: 12,
      sheetTitle: 'Pay Bill',
      sheetSubtitle: 'Settle a scheduled utility or vendor invoice.',
      presets: [45, 64.20, 95, 140],
      primaryLabel: 'BILLER',
      secondaryLabel: 'PAID',
      merchant: 'City Electric',
      confirmationMessage: 'Your bill payment was processed cleanly.',
      isIncoming: false,
    ),
  ];

  static const AnimationStyle _sheetMotion = AnimationStyle(
    duration: BankMotion.sheet,
    reverseDuration: Duration(milliseconds: 220),
    curve: BankMotion.decelerate,
    reverseCurve: BankMotion.accelerate,
  );

  @override
  void initState() {
    super.initState();
    _sheenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _introController.forward().whenComplete(() {
      if (mounted) _sheenController.forward(from: 0);
    });
    _menuController = AnimationController(
      vsync: this,
      duration: BankMotion.menuOpen,
      reverseDuration: BankMotion.menuClose,
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    _menuController.dispose();
    _sheenController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() => _menuOpen = !_menuOpen);
    if (_menuOpen) {
      _menuController.forward();
    } else {
      _menuController.reverse();
    }
  }

  void _closeMenuIfOpen() {
    if (!_menuOpen) return;
    setState(() => _menuOpen = false);
    _menuController.reverse();
  }

  Widget _reveal(Widget child, double begin, double end, {double dy = 0.08}) {
    final animation = CurvedAnimation(
      parent: _introController,
      curve: Interval(begin, end, curve: BankMotion.decelerate),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, dy),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  /// Rows cascade in one after another during the launch choreography.
  Widget _staggeredRow(Widget row, int index) {
    if (index > 9) return row;
    final start = (0.32 + index * 0.05).clamp(0.0, 0.8);
    final animation = CurvedAnimation(
      parent: _introController,
      curve: Interval(
        start,
        (start + 0.3).clamp(0.0, 1.0),
        curve: BankMotion.decelerate,
      ),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.45),
          end: Offset.zero,
        ).animate(animation),
        child: row,
      ),
    );
  }

  Future<void> _openReceipt(_BankActivity activity, {Offset? origin}) {
    final page = TransactionDone(
      title: activity.isIncoming ? 'Received' : 'Done',
      message: activity.confirmationMessage,
      primaryLabel: activity.primaryLabel,
      primaryValue: activity.primaryValue,
      primaryUnit: activity.primaryUnit,
      secondaryLabel: activity.secondaryLabel,
      secondaryValue: activity.amount.toStringAsFixed(2),
      secondaryUnit: '\$',
      merchantName: activity.title,
      transactionId: activity.txId,
      dateLabel: activity.dateLabel,
      isIncoming: activity.isIncoming,
    );
    return Navigator.of(context).push(
      origin == null
          ? createBankPageRoute<void>(page)
          : createBankRevealRoute<void>(page, origin: origin),
    );
  }

  /// Lands a new transaction on the dashboard: balance ticks, a delta chip
  /// floats off the orb, the sheen sweeps again and the row slides in.
  void _commitActivity(_BankActivity activity, {required double delta}) {
    setState(() {
      _previousBalance = _balance;
      _balance += delta;
      _activities.insert(0, activity);
      _freshTxId = activity.txId;
      _lastDelta = delta;
      _balanceEvent++;
    });
    _sheenController.forward(from: 0);
    HapticFeedback.lightImpact();
  }

  Future<void> _applyTransaction({
    required _RadialAction action,
    required double amount,
    Offset? origin,
  }) async {
    final txNumber = 48300 + _activities.length * 7;
    final liters = (amount / 1.378).round();
    final activity = _BankActivity(
      title: action.merchant,
      subtitle: action.id == 'gas'
          ? 'Fuel refill · $liters LTR'
          : action.sheetTitle,
      icon: action.icon,
      primaryLabel: action.primaryLabel,
      primaryValue: action.id == 'gas'
          ? '$liters'
          : action.id == 'withdraw'
          ? '••4092'
          : action.id == 'request'
          ? 'Maya'
          : 'Dec',
      primaryUnit: action.id == 'gas'
          ? 'LTR'
          : action.id == 'bill'
          ? '2026'
          : '',
      secondaryLabel: action.secondaryLabel,
      amount: amount,
      isIncoming: action.isIncoming,
      dateLabel: 'Just now',
      txId: '#BK-$txNumber',
      confirmationMessage: action.confirmationMessage,
      avatarAsset: action.id == 'request' ? 'images/bankapp/pot3.jpg' : null,
    );

    setState(() => _menuOpen = false);
    _menuController.reverse();
    await _openReceipt(activity, origin: origin);
    if (!mounted) return;
    _commitActivity(activity, delta: action.isIncoming ? amount : -amount);
  }

  void _handleRadialAction(_RadialAction action) {
    if (action.id == 'report') {
      _closeMenuIfOpen();
      _openReportSheet();
      return;
    }
    _openActionSheet(action);
  }

  Future<void> _openActionSheet(_RadialAction action) async {
    var selectedAmount = action.presets.length > 1
        ? action.presets[1]
        : action.presets.first;
    var previousAmount = selectedAmount;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      isScrollControlled: true,
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return _BankSheetShell(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: action.isIncoming
                              ? BankPalette.brandSurface
                              : BankPalette.canvas,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: action.isIncoming
                                ? BankPalette.brandBorder
                                : BankPalette.border,
                          ),
                        ),
                        child: Icon(
                          action.icon,
                          color: action.isIncoming
                              ? BankPalette.brand
                              : BankPalette.ink,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              action.sheetTitle,
                              style: BankTypography.sheetTitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              action.sheetSubtitle,
                              style: BankTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: BankPalette.canvas,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BankPalette.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                action.merchant,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BankTypography.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                action.isIncoming
                                    ? 'Credit to Wallet Balance'
                                    : 'Debit from Wallet Balance',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BankTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: AnimatedBalanceText(
                              value: selectedAmount,
                              beginValue: previousAmount,
                              hidden: false,
                              duration: const Duration(milliseconds: 650),
                              style: BankTypography.metricValue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('SELECT AMOUNT', style: BankTypography.microLabel),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: action.presets.map((preset) {
                      final isSelected = preset == selectedAmount;
                      return BankPressScale(
                        onTap: () => setSheetState(() {
                          previousAmount = selectedAmount;
                          selectedAmount = preset;
                        }),
                        child: AnimatedContainer(
                          duration: BankMotion.quick,
                          curve: BankMotion.decelerate,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? BankPalette.ink
                                : BankPalette.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? BankPalette.ink
                                  : BankPalette.border,
                            ),
                          ),
                          child: Text(
                            formatBankCurrency(preset),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? BankPalette.white
                                  : BankPalette.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  BankMorphButton(
                    key: ValueKey('confirm-${action.id}'),
                    label: action.isIncoming
                        ? 'Confirm Request'
                        : 'Confirm ${action.label}',
                    leadingIcon: Icons.lock_rounded,
                    color: action.isIncoming
                        ? BankPalette.brand
                        : BankPalette.ink,
                    gradient: action.isIncoming
                        ? null
                        : BankPalette.heroGradient,
                    onCompleted: (origin) {
                      Navigator.of(sheetContext).pop();
                      _applyTransaction(
                        action: action,
                        amount: selectedAmount,
                        origin: origin,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openTopUpSheet() async {
    const amounts = [100.0, 250.0, 500.0, 1000.0];
    var selected = 250.0;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return _BankSheetShell(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Add Funds', style: BankTypography.sheetTitle),
                  const SizedBox(height: 4),
                  const Text(
                    'Instant simulated deposit into your wallet account.',
                    style: BankTypography.caption,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: amounts.map((amount) {
                      final active = selected == amount;
                      return BankPressScale(
                        onTap: () => setSheetState(() => selected = amount),
                        child: AnimatedContainer(
                          duration: BankMotion.quick,
                          curve: BankMotion.decelerate,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? BankPalette.brand
                                : BankPalette.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active
                                  ? BankPalette.brand
                                  : BankPalette.border,
                            ),
                          ),
                          child: Text(
                            '+${formatBankCurrency(amount)}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? BankPalette.white
                                  : BankPalette.ink,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  BankMorphButton(
                    key: const ValueKey('confirm-deposit'),
                    label: 'Deposit ${formatBankCurrency(selected)}',
                    leadingIcon: Icons.bolt_rounded,
                    color: BankPalette.brand,
                    onCompleted: (_) {
                      Navigator.of(sheetContext).pop();
                      _commitActivity(
                        _BankActivity(
                          title: 'Wallet Deposit',
                          subtitle: 'Instant ACH transfer',
                          icon: Icons.account_balance_rounded,
                          primaryLabel: 'SOURCE',
                          primaryValue: 'Bank',
                          primaryUnit: '',
                          secondaryLabel: 'ADDED',
                          amount: selected,
                          isIncoming: true,
                          dateLabel: 'Just now',
                          txId: '#BK-${48300 + _activities.length * 7}',
                          confirmationMessage:
                              'Funds were deposited into your wallet.',
                        ),
                        delta: selected,
                      );
                      showBankToast(
                        this.context,
                        'Added ${formatBankCurrency(selected)} to wallet',
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return _BankSheetShell(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Account Settings',
                    style: BankTypography.sheetTitle,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: BankPalette.canvas,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BankPalette.border),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: BankPalette.brand,
                      title: const Text(
                        'Privacy Mode',
                        style: BankTypography.titleMedium,
                      ),
                      subtitle: const Text(
                        'Mask wallet balance on the overview',
                        style: BankTypography.caption,
                      ),
                      value: _hideBalance,
                      onChanged: (value) {
                        setSheetState(() {});
                        setState(() => _hideBalance = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    decoration: BoxDecoration(
                      color: BankPalette.canvas,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BankPalette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Target Balance',
                              style: BankTypography.titleMedium,
                            ),
                            Text(
                              formatBankCurrency(_monthlyGoal),
                              style: BankTypography.bodyMedium.copyWith(
                                color: BankPalette.brand,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                          ),
                          child: Slider(
                            value: _monthlyGoal,
                            min: 40000,
                            max: 75000,
                            divisions: 7,
                            activeColor: BankPalette.brand,
                            inactiveColor: BankPalette.borderStrong,
                            onChanged: (value) {
                              setSheetState(() {});
                              setState(() => _monthlyGoal = value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (Navigator.of(this.context).canPop()) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          Navigator.of(this.context).maybePop();
                        },
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Return to Gallery'),
                        style: TextButton.styleFrom(
                          foregroundColor: BankPalette.textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openContactSheet(_BankContact contact) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        return _BankSheetShell(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: BankPalette.border, width: 1.5),
                ),
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: BankPalette.canvasAlt,
                  backgroundImage: AssetImage(contact.avatarAsset),
                ),
              ),
              const SizedBox(height: 12),
              Text(contact.name, style: BankTypography.sheetTitle),
              const SizedBox(height: 4),
              Text(
                '${contact.message} · ${contact.time}',
                style: BankTypography.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: contact.isIncoming
                      ? BankPalette.successSurface
                      : BankPalette.canvas,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: contact.isIncoming
                        ? BankPalette.brandBorder
                        : BankPalette.border,
                  ),
                ),
                child: Text(
                  formatBankCurrency(
                    contact.isIncoming ? contact.amount : -contact.amount,
                    includeSign: true,
                  ),
                  style: BankTypography.metricValue.copyWith(
                    color: contact.isIncoming
                        ? BankPalette.success
                        : BankPalette.ink,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: BankPressScale(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openReceipt(
                      _BankActivity(
                        title: contact.name,
                        subtitle: contact.message,
                        icon: contact.isIncoming
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        primaryLabel: contact.isIncoming ? 'FROM' : 'TO',
                        primaryValue: contact.name.split(' ').first,
                        primaryUnit: '',
                        secondaryLabel: contact.isIncoming
                            ? 'RECEIVED'
                            : 'SENT',
                        amount: contact.amount,
                        isIncoming: contact.isIncoming,
                        dateLabel: contact.time,
                        txId: contact.txId,
                        confirmationMessage: contact.isIncoming
                            ? '${contact.name} sent you funds.'
                            : 'You settled ${contact.message.toLowerCase()}.',
                      ),
                    );
                  },
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: BankPalette.ink,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: BankPalette.elevatedShadow(alpha: 0.2),
                    ),
                    child: Center(
                      child: Text(
                        'View Receipt',
                        style: BankTypography.button.copyWith(
                          color: BankPalette.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openReportSheet() async {
    const categories = [
      ('Travel & Flights', 0.64, 386.00, BankPalette.ink),
      ('Bills & Utilities', 0.48, 260.20, BankPalette.brandDark),
      ('Fuel & Transit', 0.34, 184.45, BankPalette.brand),
      ('Dining & Coffee', 0.30, 163.30, BankPalette.warning),
      ('Groceries', 0.28, 142.35, BankPalette.brandBright),
      ('Subscriptions', 0.18, 93.99, BankPalette.textMuted),
    ];

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      isScrollControlled: true,
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        final maxSheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.8;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: _BankSheetShell(
            child: Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Spending Report',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BankTypography.sheetTitle,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: BankPalette.brandSurface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: BankPalette.brandBorder),
                          ),
                          child: const Text(
                            'DEC 2026',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: BankPalette.brand,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ...categories.map((entry) {
                      final (label, ratio, amount, color) = entry;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: BankTypography.bodyMedium,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  formatBankCurrency(amount),
                                  style: BankTypography.caption.copyWith(
                                    color: BankPalette.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                height: 7,
                                width: double.infinity,
                                color: BankPalette.canvasAlt,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: ratio),
                                  duration: const Duration(milliseconds: 560),
                                  curve: BankMotion.decelerate,
                                  builder: (context, value, _) {
                                    return FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: value,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: color,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 4),
                    const Divider(color: BankPalette.border, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'RECENT ENTRIES',
                          style: BankTypography.microLabel,
                        ),
                        Text(
                          '${_activities.length} total',
                          style: BankTypography.caption.copyWith(
                            fontSize: 11,
                            color: BankPalette.textSubtle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._activities.take(6).map((item) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: BankPalette.canvas,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: BankPalette.border),
                          ),
                          child: Icon(
                            item.icon,
                            color: item.isIncoming
                                ? BankPalette.brand
                                : BankPalette.ink,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: BankTypography.bodyMedium,
                        ),
                        subtitle: Text(
                          item.dateLabel,
                          style: BankTypography.caption,
                        ),
                        trailing: Text(
                          formatBankCurrency(
                            item.isIncoming ? item.amount : -item.amount,
                            includeSign: true,
                          ),
                          style: BankTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: item.isIncoming
                                ? BankPalette.success
                                : BankPalette.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _openReceipt(item);
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAllTransactionsSheet() async {
    const filters = [
      ('all', 'All'),
      ('income', 'Income'),
      ('expenses', 'Expenses'),
    ];
    var filter = 'all';
    // +1 when moving to a tab on the right, -1 when moving left.
    var direction = 1;
    double? previousTotal;

    List<_BankActivity> itemsFor(String id) => _activities.where((item) {
      if (id == 'income') return item.isIncoming;
      if (id == 'expenses') return !item.isIncoming;
      return true;
    }).toList();

    double totalFor(String id) => itemsFor(id).fold<double>(
      0,
      (sum, item) => sum + (item.isIncoming ? item.amount : -item.amount),
    );

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      isScrollControlled: true,
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        // Fixed height so switching between long and short lists never
        // makes the sheet jump.
        final sheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.78;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = itemsFor(filter);
            final total = totalFor(filter);
            final counts = {
              for (final (id, _) in filters) id: itemsFor(id).length,
            };

            void select(String id) {
              if (id == filter) return;
              final from = filters.indexWhere((f) => f.$1 == filter);
              final to = filters.indexWhere((f) => f.$1 == id);
              HapticFeedback.selectionClick();
              setSheetState(() {
                direction = to > from ? 1 : -1;
                previousTotal = total;
                filter = id;
              });
            }

            return SizedBox(
              height: sheetHeight,
              child: _BankSheetShell(
                child: Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Transactions',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BankTypography.sheetTitle,
                            ),
                          ),
                          _RollingCountPill(
                            text: '${filtered.length} items',
                            direction: direction,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _FilterSegments(
                        filters: filters,
                        active: filter,
                        counts: counts,
                        onChanged: select,
                      ),
                      const SizedBox(height: 14),
                      _FilterTotal(
                        filter: filter,
                        total: total,
                        previousTotal: previousTotal ?? total,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ClipRect(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 420),
                            reverseDuration: const Duration(milliseconds: 240),
                            switchInCurve: BankMotion.emphasized,
                            switchOutCurve: BankMotion.accelerate,
                            layoutBuilder: (current, previous) => Stack(
                              alignment: Alignment.topCenter,
                              children: [...previous, ?current],
                            ),
                            transitionBuilder: (child, animation) {
                              final incoming =
                                  child.key == ValueKey('tx-list-$filter');
                              // New list enters from the side you moved
                              // toward; the old one leaves the other way.
                              final dx = incoming
                                  ? 0.22 * direction
                                  : -0.22 * direction;
                              // Old list clears out in the first half of its
                              // exit; the new one fades in after a beat, so
                              // the two never overlap as a jumble.
                              final opacity = CurvedAnimation(
                                parent: animation,
                                curve: incoming
                                    ? const Interval(0.25, 1.0)
                                    : const Interval(0.5, 1.0),
                              );
                              return IgnorePointer(
                                ignoring: !incoming,
                                child: FadeTransition(
                                  opacity: opacity,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: Offset(dx, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                              );
                            },
                            child: filtered.isEmpty
                                ? _EmptyTransactions(
                                    key: ValueKey('tx-list-$filter'),
                                  )
                                : ListView.separated(
                                    key: ValueKey('tx-list-$filter'),
                                    padding: const EdgeInsets.only(bottom: 8),
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 2),
                                    itemBuilder: (context, index) {
                                      final item = filtered[index];
                                      // Rows cascade in behind the slide.
                                      return BankEntrance(
                                        delay: Duration(
                                          milliseconds:
                                              150 + 45 * math.min(index, 9),
                                        ),
                                        duration: const Duration(
                                          milliseconds: 460,
                                        ),
                                        offsetY: 16,
                                        child: _ActivityRow(
                                          activity: item,
                                          compact: false,
                                          onTap: (origin) {
                                            Navigator.of(sheetContext).pop();
                                            _openReceipt(item, origin: origin);
                                          },
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _HeaderIconButton(
            key: const ValueKey('bank-add-funds'),
            tooltip: 'Add funds',
            icon: Icons.add_rounded,
            onTap: _openTopUpSheet,
          ),
          BankPressScale(
            tooltip: 'Account profile',
            onTap: _openSettingsSheet,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: BankPalette.white,
                    border: Border.all(color: BankPalette.border, width: 1.5),
                    boxShadow: BankPalette.cardShadow(
                      blur: 14,
                      offsetY: 4,
                      alpha: 0.06,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 21,
                    backgroundColor: BankPalette.canvasAlt,
                    backgroundImage: AssetImage('images/bankapp/pot2.jpg'),
                  ),
                ),
                Positioned(
                  right: 1,
                  bottom: 1,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: BankPalette.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: BankPalette.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _HeaderIconButton(
            key: const ValueKey('bank-settings'),
            tooltip: 'Account settings',
            icon: Icons.tune_rounded,
            onTap: _openSettingsSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildWalletOrb(double orbSize) {
    final goalRatio = (_balance / _monthlyGoal).clamp(0.12, 1.0);
    final canvasSize = orbSize + 52;
    final avatarRadius = (orbSize * 0.092).clamp(16.0, 20.5);
    final avatarOrbitRadius = orbSize * 0.47;
    const contactAngles = [130.0, 90.0, 50.0];

    return AnimatedBuilder(
      animation: Listenable.merge([_introController, _sheenController]),
      builder: (context, _) {
        final orbIntro = CurvedAnimation(
          parent: _introController,
          curve: const Interval(0.06, 0.72, curve: BankMotion.decelerate),
        ).value;
        final orbScale = 0.92 + (0.08 * orbIntro);

        return SizedBox(
          width: canvasSize,
          height: orbSize + 48,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: Size(orbSize, orbSize),
                painter: WalletOrbPainter(
                  introProgress: orbIntro,
                  goalProgress: goalRatio,
                ),
              ),
              Transform.scale(
                scale: orbScale,
                child: Container(
                  width: orbSize,
                  height: orbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: BankPalette.heroOrbGradient,
                    border: Border.all(
                      color: BankPalette.white.withValues(alpha: 0.08),
                      width: 1.2,
                    ),
                    boxShadow: [
                      // Teal under-glow lifts the orb off the light canvas.
                      BoxShadow(
                        color: BankPalette.brand.withValues(
                          alpha: 0.28 * orbIntro,
                        ),
                        blurRadius: 44,
                        spreadRadius: -6,
                        offset: const Offset(0, 16),
                      ),
                      BoxShadow(
                        color: BankPalette.midnight.withValues(alpha: 0.22),
                        blurRadius: 24,
                        spreadRadius: -8,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Wallet Balance',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: BankPalette.white.withValues(
                                  alpha: 0.62,
                                ),
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _hideBalance = !_hideBalance),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Icon(
                                  _hideBalance
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 15,
                                  color: BankPalette.white.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _hideBalance = !_hideBalance),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedBalanceText(
                            value: _balance,
                            beginValue: _previousBalance,
                            hidden: _hideBalance,
                            style: BankTypography.displayBalance.copyWith(
                              color: BankPalette.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: BankPalette.brandBright.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: BankPalette.brandBright.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.north_east_rounded,
                                size: 12,
                                color: BankPalette.brandBright,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '+4.2% · ${(goalRatio * 100).round()}% goal',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: BankPalette.brandTint,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Notification',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: BankPalette.white.withValues(alpha: 0.42),
                            letterSpacing: 0.35,
                          ),
                        ),
                      ),
                      SizedBox(height: avatarRadius * 1.15),
                    ],
                  ),
                ),
              ),
              // One-shot light sweep (on launch and after every balance change).
              IgnorePointer(
                child: Transform.scale(
                  scale: orbScale,
                  child: CustomPaint(
                    size: Size(orbSize, orbSize),
                    painter: OrbSheenPainter(
                      progress: BankMotion.reveal.transform(
                        _sheenController.value,
                      ),
                    ),
                  ),
                ),
              ),
              // Sonar pulse + floating delta chip whenever money moves.
              if (_lastDelta != null) ...[
                IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('orb-pulse-$_balanceEvent'),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1400),
                    builder: (context, t, _) => CustomPaint(
                      size: Size(orbSize + 80, orbSize + 80),
                      painter: ConfirmationPulsePainter(
                        progress: t >= 1 ? 0 : t,
                        orbRadius: orbSize / 2,
                        color: _lastDelta! >= 0
                            ? BankPalette.brandBright
                            : BankPalette.midnightSoft,
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: Transform.translate(
                    offset: Offset(0, -orbSize * 0.2),
                    child: BankDeltaChip(
                      key: ValueKey('delta-$_balanceEvent'),
                      amount: _lastDelta!,
                    ),
                  ),
                ),
              ],
              for (var i = 0; i < _contacts.length; i++)
                _buildArcContactAvatar(
                  contact: _contacts[i],
                  angleDeg: contactAngles[i],
                  orbitRadius: avatarOrbitRadius,
                  avatarRadius: avatarRadius,
                  index: i,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArcContactAvatar({
    required _BankContact contact,
    required double angleDeg,
    required double orbitRadius,
    required double avatarRadius,
    required int index,
  }) {
    final rad = angleDeg * math.pi / 180;
    final dx = math.cos(rad) * orbitRadius;
    final dy = math.sin(rad) * orbitRadius;
    final staggerStart = (0.30 + index * 0.08).clamp(0.0, 0.78);
    final staggerEnd = (staggerStart + 0.36).clamp(0.0, 1.0);
    final pop = CurvedAnimation(
      parent: _introController,
      curve: Interval(staggerStart, staggerEnd, curve: BankMotion.decelerate),
    ).value;

    return Transform.translate(
      offset: Offset(dx, dy - 4 + (1 - pop) * 10),
      child: Opacity(
        opacity: pop.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.72 + 0.28 * pop,
          child: BankPressScale(
            tooltip: contact.name,
            onTap: () => _openContactSheet(contact),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: BankPalette.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: BankPalette.border),
                    boxShadow: BankPalette.cardShadow(
                      blur: 14,
                      offsetY: 5,
                      alpha: 0.1,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: avatarRadius,
                    backgroundColor: BankPalette.canvasAlt,
                    backgroundImage: AssetImage(contact.avatarAsset),
                  ),
                ),
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: contact.isIncoming
                          ? BankPalette.success
                          : BankPalette.warning,
                      shape: BoxShape.circle,
                      border: Border.all(color: BankPalette.white, width: 1.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivitySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'RECENT ACTIVITY',
                            style: BankTypography.microLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: BankMotion.standard,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: CurvedAnimation(
                                parent: animation,
                                curve: BankMotion.pop,
                              ),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: Container(
                          key: ValueKey(_activities.length),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: BankPalette.ink,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_activities.length}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: BankPalette.white,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                BankPressScale(
                  key: const ValueKey('bank-see-all'),
                  onTap: _openAllTransactionsSheet,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 5, 8, 5),
                    decoration: BoxDecoration(
                      color: BankPalette.brandSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'See all',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: BankPalette.brand,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: BankPalette.brand,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              key: const ValueKey('bank-activity-list-card'),
              decoration: BoxDecoration(
                color: BankPalette.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: BankPalette.cardShadow(
                  blur: 28,
                  offsetY: 10,
                  alpha: 0.06,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                // Rows dissolve into the bottom edge instead of being chopped
                // off under the quick-action button.
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    // Fully clear by the time rows reach the floating + button.
                    colors: const [
                      Colors.black,
                      Colors.black,
                      Colors.transparent,
                      Colors.transparent,
                    ],
                    stops: [0, 1 - 132 / rect.height, 1 - 58 / rect.height, 1],
                  ).createShader(rect),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 92),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _activities.length,
                    itemBuilder: (context, index) {
                      final activity = _activities[index];
                      Widget row = _ActivityRow(
                        key: index == 0
                            ? const ValueKey('bank-latest-activity')
                            : ValueKey('bank-activity-$index'),
                        activity: activity,
                        compact: true,
                        onTap: (origin) =>
                            _openReceipt(activity, origin: origin),
                      );
                      if (activity.txId == _freshTxId) {
                        row = _FreshRowHighlight(
                          key: ValueKey('fresh-${activity.txId}'),
                          child: row,
                        );
                      }
                      return _staggeredRow(row, index);
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadialActionMenu(double arcRadius) {
    const buttonSize = 54.0;
    const toggleSize = 56.0;
    final menuHeight = arcRadius + 96.0;
    final centerY = arcRadius + 52.0;

    return SizedBox(
      height: menuHeight,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _menuController,
        builder: (context, _) {
          final menuValue = _menuController.value;

          return LayoutBuilder(
            builder: (context, constraints) {
              final centerX = constraints.maxWidth / 2;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: RadialTrackPainter(
                          progress: menuValue,
                          radius: arcRadius,
                          centerOffsetY: centerY,
                        ),
                      ),
                    ),
                  ),
                  for (var i = 0; i < _actions.length; i++)
                    _buildRadialButton(
                      action: _actions[i],
                      index: i,
                      centerX: centerX,
                      centerY: centerY,
                      arcRadius: arcRadius,
                      buttonSize: buttonSize,
                    ),
                  // Ripple that rings out of the toggle as the menu blooms.
                  if (_menuOpen)
                    Positioned(
                      left: centerX - 90,
                      top: centerY - 90,
                      width: 180,
                      height: 180,
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: ConfirmationPulsePainter(
                            progress: menuValue >= 1 ? 0 : menuValue,
                            orbRadius: toggleSize / 2,
                            color: BankPalette.brandBright,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: centerX - toggleSize / 2,
                    top: centerY - toggleSize / 2,
                    child: BankPressScale(
                      key: const ValueKey('bank-menu-toggle'),
                      tooltip: _menuOpen ? 'Close actions' : 'Quick actions',
                      scaleDown: 0.9,
                      onTap: _toggleMenu,
                      child: AnimatedContainer(
                        duration: BankMotion.quick,
                        curve: BankMotion.decelerate,
                        width: toggleSize,
                        height: toggleSize,
                        decoration: BoxDecoration(
                          color: _menuOpen ? BankPalette.white : null,
                          gradient: _menuOpen ? null : BankPalette.heroGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _menuOpen
                                ? BankPalette.ink
                                : BankPalette.inkSoft,
                            width: _menuOpen ? 1.8 : 1.0,
                          ),
                          boxShadow: BankPalette.elevatedShadow(
                            color: BankPalette.ink,
                            alpha: _menuOpen ? 0.14 : 0.28,
                          ),
                        ),
                        child: Center(
                          child: Transform.rotate(
                            angle:
                                (math.pi * 0.75) *
                                BankMotion.emphasized.transform(
                                  menuValue.clamp(0.0, 1.0),
                                ),
                            child: Icon(
                              Icons.add_rounded,
                              size: 26,
                              color: _menuOpen
                                  ? BankPalette.ink
                                  : BankPalette.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildRadialButton({
    required _RadialAction action,
    required int index,
    required double centerX,
    required double centerY,
    required double arcRadius,
    required double buttonSize,
  }) {
    final start = (index * 0.07).clamp(0.0, 0.5);
    final end = (start + 0.58).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: _menuController,
      curve: Interval(start, end, curve: BankMotion.decelerate),
      reverseCurve: Interval(start * 0.5, end, curve: BankMotion.accelerate),
    );
    final rawProgress = curved.value;
    final opacity = CurvedAnimation(
      parent: _menuController,
      curve: Interval(start, (start + 0.36).clamp(0.0, 1.0)),
    ).value.clamp(0.0, 1.0);

    final rad = action.angleDeg * math.pi / 180;
    final dx = math.cos(rad) * arcRadius * rawProgress;
    final dy = -math.sin(rad) * arcRadius * rawProgress;
    final scale = (0.55 + 0.45 * rawProgress).clamp(0.0, 1.05);

    const itemWidth = 74.0;
    return Positioned(
      left: centerX + dx - itemWidth / 2,
      top: centerY + dy - buttonSize / 2,
      child: IgnorePointer(
        ignoring: !_menuOpen,
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: SizedBox(
              width: itemWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BankPressScale(
                    key: ValueKey('bank-action-${action.id}'),
                    tooltip: action.label,
                    scaleDown: 0.9,
                    onTap: () => _handleRadialAction(action),
                    child: Container(
                      width: buttonSize,
                      height: buttonSize,
                      decoration: BoxDecoration(
                        color: BankPalette.inkSoft,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: BankPalette.white.withValues(alpha: 0.14),
                          width: 1,
                        ),
                        boxShadow: BankPalette.elevatedShadow(
                          color: BankPalette.ink,
                          alpha: 0.2,
                          blur: 16,
                          offsetY: 6,
                        ),
                      ),
                      child: Icon(
                        action.icon,
                        color: BankPalette.white,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: BankPalette.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: BankPalette.border),
                    ),
                    child: Text(
                      action.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: BankPalette.inkSoft,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BankPalette.canvas,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFC), Color(0xFFF2F6F9), Color(0xFFFFFFFF)],
            stops: [0.0, 0.58, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final orbSize = math
                      .min(
                        constraints.maxWidth * 0.60,
                        constraints.maxHeight * 0.275,
                      )
                      .clamp(184.0, 232.0);
                  final orbToListGap = constraints.maxHeight >= 780
                      ? 26.0
                      : 14.0;
                  final arcRadius = math
                      .min(constraints.maxWidth * 0.34, 128.0)
                      .clamp(104.0, 128.0);

                  return Stack(
                    children: [
                      // Primary dashboard layout with a larger hero orb and 8 visible rows.
                      Column(
                        children: [
                          _reveal(_buildHeader(), 0.0, 0.42, dy: -0.14),
                          const SizedBox(height: 6),
                          _buildWalletOrb(orbSize),
                          SizedBox(height: orbToListGap),
                          Expanded(
                            child: _reveal(
                              // The list gently recedes while the menu is
                              // open so it reads as one calm surface behind
                              // the actions.
                              AnimatedBuilder(
                                animation: _menuController,
                                child: _buildActivitySection(),
                                builder: (context, child) {
                                  final t = BankMotion.decelerate.transform(
                                    _menuController.value.clamp(0.0, 1.0),
                                  );
                                  return Opacity(
                                    opacity: 1.0 - 0.18 * t,
                                    child: Transform.scale(
                                      scale: 1.0 - 0.035 * t,
                                      alignment: Alignment.topCenter,
                                      child: child,
                                    ),
                                  );
                                },
                              ),
                              0.26,
                              0.76,
                              dy: 0.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),

                      // Bottom-anchored progressive blur: strongest behind the
                      // radial menu and fading out as it rises up the screen.
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: constraints.maxHeight * 0.62,
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _menuController,
                            builder: (context, _) => _BottomProgressiveBlur(
                              progress: BankMotion.decelerate.transform(
                                _menuController.value.clamp(0.0, 1.0),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Tap anywhere outside the actions to close the menu.
                      Positioned.fill(
                        child: IgnorePointer(
                          ignoring: !_menuOpen,
                          child: GestureDetector(
                            key: const ValueKey('bank-menu-dismiss'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _closeMenuIfOpen,
                          ),
                        ),
                      ),

                      // Floating radial quick-action menu overlay anchored at bottom.
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 4,
                        child: _reveal(
                          _buildRadialActionMenu(arcRadius),
                          0.4,
                          0.92,
                          dy: 0.16,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    super.key,
    required this.activity,
    required this.compact,
    required this.onTap,
  });

  final _BankActivity activity;
  final bool compact;

  /// Called with the row's global centre, used as the reveal origin.
  final ValueChanged<Offset> onTap;

  /// "Today · 2:45 PM" → "2:45 PM", "Yesterday · …" → "Yesterday",
  /// "Dec 19 · 9:12 AM" → "Dec 19". The full label lives on the receipt.
  static String shortTime(String label) {
    final parts = label.split(' · ');
    if (parts.length < 2) return label;
    return parts.first == 'Today' ? parts[1] : parts.first;
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentFor(activity);
    final tile = compact ? 38.0 : 42.0;
    final amount = formatBankCurrency(
      activity.isIncoming ? activity.amount : -activity.amount,
      includeSign: true,
    ).replaceFirst('-', '\u2212'); // true minus sign, aligns with "+"

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 0, vertical: 1),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashColor: accent.surface,
          highlightColor: accent.surface.withValues(alpha: 0.6),
          onTap: () {
            final box = context.findRenderObject() as RenderBox?;
            onTap(
              box == null
                  ? Offset.zero
                  : box.localToGlobal(box.size.center(Offset.zero)),
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 6,
              vertical: compact ? 8 : 9,
            ),
            child: Row(
              children: [
                _ActivityLeading(
                  activity: activity,
                  size: tile,
                  color: accent.color,
                  surface: accent.surface,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        activity.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: BankPalette.ink,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        activity.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: BankPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      amount,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: activity.isIncoming
                            ? BankPalette.success
                            : BankPalette.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      compact
                          ? shortTime(activity.dateLabel)
                          : activity.dateLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                        color: BankPalette.textSubtle,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Leading visual: a contact photo for people, otherwise a tinted icon tile.
/// People get a tiny direction badge so money in/out reads at a glance.
class _ActivityLeading extends StatelessWidget {
  const _ActivityLeading({
    required this.activity,
    required this.size,
    required this.color,
    required this.surface,
  });

  final _BankActivity activity;
  final double size;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    final avatar = activity.avatarAsset;
    if (avatar == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(activity.icon, color: color, size: size * 0.47),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.32),
            child: Image.asset(
              avatar,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                color: activity.isIncoming
                    ? BankPalette.success
                    : BankPalette.ink,
                shape: BoxShape.circle,
                border: Border.all(color: BankPalette.white, width: 2),
              ),
              child: Icon(
                activity.isIncoming
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                size: 9,
                color: BankPalette.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted blur that is heaviest at the bottom edge and fades to nothing
/// toward the top, so the content above the radial menu stays readable.
///
/// Built from nested layers that all start at the bottom edge and reach
/// progressively higher. Each layer adds a light blur on top of the ones
/// below it, so the blur builds up smoothly toward the bottom with no hard
/// seams slicing through the content (as side-by-side strips would).
class _BottomProgressiveBlur extends StatelessWidget {
  const _BottomProgressiveBlur({required this.progress});

  /// 0 = menu closed (no blur), 1 = menu fully open.
  final double progress;

  static const int _layers = 7;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0.001) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final fullHeight = constraints.maxHeight;

        return Stack(
          children: [
            for (var i = 0; i < _layers; i++)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                // Layer 0 is the shortest; the last layer reaches the top.
                height: fullHeight * (i + 1) / _layers,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: _sigmaFor(i),
                      sigmaY: _sigmaFor(i),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            // Soft frosted tint that also fades upward, lifting the menu
            // buttons off the blurred content.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      BankPalette.canvas.withValues(alpha: 0.78 * progress),
                      BankPalette.canvas.withValues(alpha: 0.42 * progress),
                      BankPalette.canvas.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  double _sigmaFor(int layer) {
    // Short (bottom) layers blur more; the tallest layer only adds a whisper,
    // so the top edge of the blur zone melts into the sharp content above.
    final t = 1.0 - layer / _layers; // 1.0 … ~0.14
    return (1.2 + 6.0 * t) * progress;
  }
}

/// Category colour for a transaction's icon chip.
({Color color, Color surface}) _accentFor(_BankActivity activity) {
  if (activity.isIncoming) {
    return (color: BankPalette.success, surface: BankPalette.successSurface);
  }
  final icon = activity.icon;
  if (icon == Icons.local_gas_station_rounded) {
    return (color: BankPalette.amber, surface: BankPalette.amberSurface);
  }
  if (icon == Icons.receipt_long_rounded) {
    return (color: BankPalette.indigo, surface: BankPalette.indigoSurface);
  }
  if (icon == Icons.local_cafe_rounded) {
    return (color: BankPalette.rose, surface: BankPalette.roseSurface);
  }
  if (icon == Icons.shopping_bag_rounded) {
    return (color: BankPalette.violet, surface: BankPalette.violetSurface);
  }
  if (icon == Icons.flight_takeoff_rounded || icon == Icons.cloud_outlined) {
    return (color: BankPalette.sky, surface: BankPalette.skySurface);
  }
  return (color: BankPalette.ink, surface: BankPalette.canvas);
}

/// A just-added row expands open, then glows teal and settles to normal.
class _FreshRowHighlight extends StatelessWidget {
  const _FreshRowHighlight({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 2200),
      child: child,
      builder: (context, t, child) {
        final open = BankMotion.emphasized.transform(
          (t / 0.28).clamp(0.0, 1.0),
        );
        final glow =
            1 -
            BankMotion.decelerate.transform(((t - 0.3) / 0.7).clamp(0.0, 1.0));
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: open,
            child: Opacity(
              opacity: open,
              child: Stack(
                children: [
                  // Rounded teal glow that sits behind the row and fades out.
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: BankPalette.brandTint.withValues(
                            alpha: 0.7 * glow,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: BankPalette.brandBorder.withValues(
                              alpha: glow,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child!,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Segmented filter with a dark pill that glides to the selected tab.
class _FilterSegments extends StatelessWidget {
  const _FilterSegments({
    required this.filters,
    required this.active,
    required this.counts,
    required this.onChanged,
  });

  final List<(String, String)> filters;
  final String active;
  final Map<String, int> counts;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final activeIndex = filters.indexWhere((f) => f.$1 == active);
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BankPalette.canvas,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: BankPalette.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segment = constraints.maxWidth / filters.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 420),
                curve: BankMotion.emphasized,
                left: segment * activeIndex,
                top: 0,
                bottom: 0,
                width: segment,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: BankPalette.heroGradient,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: BankPalette.elevatedShadow(
                      alpha: 0.22,
                      blur: 14,
                      offsetY: 5,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (id, label) in filters)
                    Expanded(
                      child: BankPressScale(
                        key: ValueKey('tx-filter-$id'),
                        scaleDown: 0.95,
                        onTap: () => onChanged(id),
                        child: Center(
                          child: _SegmentLabel(
                            label: label,
                            count: counts[id] ?? 0,
                            selected: id == active,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({
    required this.label,
    required this.count,
    required this.selected,
  });

  final String label;
  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    // Colours cross-fade as the pill slides underneath.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: const Duration(milliseconds: 320),
      curve: BankMotion.decelerate,
      builder: (context, t, _) {
        final text = Color.lerp(
          BankPalette.textSecondary,
          BankPalette.white,
          t,
        )!;
        final badge = Color.lerp(
          BankPalette.white,
          BankPalette.white.withValues(alpha: 0.16),
          t,
        )!;
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: text,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: badge,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: text.withValues(alpha: 0.85),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "10 items" pill whose text rolls vertically like an odometer.
class _RollingCountPill extends StatelessWidget {
  const _RollingCountPill({required this.text, required this.direction});

  final String text;
  final int direction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: BankPalette.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BankPalette.border),
      ),
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: BankMotion.emphasized,
          switchOutCurve: BankMotion.accelerate,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.center,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) {
            final incoming = child.key == ValueKey(text);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0, (incoming ? 0.9 : -0.9) * direction),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            text,
            key: ValueKey(text),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: BankPalette.textSecondary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// Summary for the active tab — the amount counts to its new value.
class _FilterTotal extends StatelessWidget {
  const _FilterTotal({
    required this.filter,
    required this.total,
    required this.previousTotal,
  });

  final String filter;
  final double total;
  final double previousTotal;

  @override
  Widget build(BuildContext context) {
    final label = switch (filter) {
      'income' => 'TOTAL RECEIVED',
      'expenses' => 'TOTAL SPENT',
      _ => 'NET FLOW',
    };
    final color = total >= 0 ? BankPalette.success : BankPalette.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: BankMotion.standard,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: Text(
                label,
                key: ValueKey(label),
                style: BankTypography.microLabel,
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            key: ValueKey('total-$filter'),
            tween: Tween(begin: previousTotal, end: total),
            duration: const Duration(milliseconds: 700),
            curve: BankMotion.decelerate,
            builder: (context, value, _) => Text(
              formatBankCurrency(
                value,
                includeSign: true,
              ).replaceFirst('-', '\u2212'),
              style: BankTypography.metricValue.copyWith(
                fontSize: 20,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No transactions yet', style: BankTypography.caption),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BankPressScale(
      tooltip: tooltip,
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: BankPalette.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: BankPalette.border),
          boxShadow: BankPalette.cardShadow(blur: 10, offsetY: 3, alpha: 0.04),
        ),
        child: Icon(icon, color: BankPalette.ink, size: 20),
      ),
    );
  }
}

class _BankSheetShell extends StatelessWidget {
  const _BankSheetShell({required this.child});

  final Widget child;

  /// Wraps content in the entrance motion while keeping any Flexible/Expanded
  /// as the direct child of the sheet's Column.
  static Widget _entrance(Widget content) {
    Widget animate(Widget c) => BankEntrance(
      delay: const Duration(milliseconds: 120),
      offsetY: 22,
      child: c,
    );
    if (content is Flexible) {
      return Flexible(
        flex: content.flex,
        fit: content.fit,
        child: animate(content.child),
      );
    }
    return animate(content);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      decoration: BoxDecoration(
        color: BankPalette.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: BankPalette.border),
        boxShadow: BankPalette.elevatedShadow(
          blur: 32,
          offsetY: -4,
          alpha: 0.14,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: BankPalette.borderStrong,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Content lifts in just behind the sheet's own slide-up.
              _entrance(child),
            ],
          ),
        ),
      ),
    );
  }
}

class _BankContact {
  const _BankContact({
    required this.name,
    required this.avatarAsset,
    required this.message,
    required this.amount,
    required this.isIncoming,
    required this.time,
    required this.txId,
  });

  final String name;
  final String avatarAsset;
  final String message;
  final double amount;
  final bool isIncoming;
  final String time;
  final String txId;
}

class _BankActivity {
  const _BankActivity({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryLabel,
    required this.primaryValue,
    required this.primaryUnit,
    required this.secondaryLabel,
    required this.amount,
    required this.isIncoming,
    required this.dateLabel,
    required this.txId,
    required this.confirmationMessage,
    this.avatarAsset,
  });

  /// Contact photo for person-to-person transfers.
  final String? avatarAsset;
  final String title;
  final String subtitle;
  final IconData icon;
  final String primaryLabel;
  final String primaryValue;
  final String primaryUnit;
  final String secondaryLabel;
  final double amount;
  final bool isIncoming;
  final String dateLabel;
  final String txId;
  final String confirmationMessage;
}

class _RadialAction {
  const _RadialAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.angleDeg,
    required this.sheetTitle,
    required this.sheetSubtitle,
    required this.presets,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.merchant,
    required this.confirmationMessage,
    required this.isIncoming,
  });

  final String id;
  final String label;
  final IconData icon;
  final double angleDeg;
  final String sheetTitle;
  final String sheetSubtitle;
  final List<double> presets;
  final String primaryLabel;
  final String secondaryLabel;
  final String merchant;
  final String confirmationMessage;
  final bool isIncoming;
}
