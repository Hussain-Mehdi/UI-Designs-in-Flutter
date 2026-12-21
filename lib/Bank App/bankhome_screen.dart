import 'dart:math' as math;

import 'package:flutter/material.dart';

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

  double _balance = 38704.25;
  double _previousBalance = 35920.00;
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
      angleDeg: 180,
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
      angleDeg: 0,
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
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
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

  void _openReceipt(_BankActivity activity) {
    Navigator.of(context).push(
      createBankPageRoute<void>(
        TransactionDone(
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
        ),
      ),
    );
  }

  void _applyTransaction({
    required _RadialAction action,
    required double amount,
  }) {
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
    );

    setState(() {
      _previousBalance = _balance;
      _balance = action.isIncoming ? _balance + amount : _balance - amount;
      _activities.insert(0, activity);
      _menuOpen = false;
    });
    _menuController.reverse();
    _openReceipt(activity);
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
                            child: Text(
                              formatBankCurrency(selectedAmount),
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
                        onTap: () =>
                            setSheetState(() => selectedAmount = preset),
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
                  SizedBox(
                    width: double.infinity,
                    child: BankPressScale(
                      key: ValueKey('confirm-${action.id}'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _applyTransaction(
                          action: action,
                          amount: selectedAmount,
                        );
                      },
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: action.isIncoming
                              ? BankPalette.brand
                              : BankPalette.ink,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: BankPalette.elevatedShadow(
                            color: action.isIncoming
                                ? BankPalette.brand
                                : BankPalette.ink,
                            alpha: 0.22,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            action.isIncoming
                                ? 'Confirm Request'
                                : 'Confirm ${action.label}',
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
                  SizedBox(
                    width: double.infinity,
                    child: BankPressScale(
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        setState(() {
                          _previousBalance = _balance;
                          _balance += selected;
                          _activities.insert(
                            0,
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
                          );
                        });
                        showBankToast(
                          this.context,
                          'Added ${formatBankCurrency(selected)} to wallet',
                        );
                      },
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: BankPalette.brand,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: BankPalette.elevatedShadow(
                            color: BankPalette.brand,
                            alpha: 0.24,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Deposit ${formatBankCurrency(selected)}',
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
    var filter = 'all';

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: BankPalette.ink.withValues(alpha: 0.36),
      isScrollControlled: true,
      sheetAnimationStyle: _sheetMotion,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.78;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = _activities.where((item) {
              if (filter == 'income') return item.isIncoming;
              if (filter == 'expenses') return !item.isIncoming;
              return true;
            }).toList();

            final filters = const [
              ('all', 'All'),
              ('income', 'Income'),
              ('expenses', 'Expenses'),
            ];

            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: _BankSheetShell(
                child: Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Transactions',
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
                              color: BankPalette.canvas,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: BankPalette.border),
                            ),
                            child: Text(
                              '${filtered.length} items',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: BankPalette.textSecondary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        children: filters.map((entry) {
                          final (id, label) = entry;
                          final active = filter == id;
                          return BankPressScale(
                            key: ValueKey('tx-filter-$id'),
                            onTap: () => setSheetState(() => filter = id),
                            child: AnimatedContainer(
                              duration: BankMotion.quick,
                              curve: BankMotion.decelerate,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? BankPalette.ink
                                    : BankPalette.canvas,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: active
                                      ? BankPalette.ink
                                      : BankPalette.border,
                                ),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? BankPalette.white
                                      : BankPalette.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: BankPalette.border,
                            indent: 52,
                          ),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return _ActivityRow(
                              activity: item,
                              compact: false,
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                _openReceipt(item);
                              },
                            );
                          },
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
      animation: _introController,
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
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFF6F9FB)],
                    ),
                    border: Border.all(
                      color: BankPalette.border.withValues(alpha: 0.9),
                      width: 1.2,
                    ),
                    boxShadow: BankPalette.cardShadow(
                      blur: 36,
                      offsetY: 16,
                      alpha: 0.075,
                    ),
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
                            const Text(
                              'Wallet Balance',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: BankPalette.textMuted,
                                letterSpacing: 0.15,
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
                                  color: BankPalette.textSubtle,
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
                            style: BankTypography.displayBalance,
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
                            color: BankPalette.successSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: BankPalette.brandBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.north_east_rounded,
                                size: 12,
                                color: BankPalette.success,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '+4.2% · ${(goalRatio * 100).round()}% goal',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: BankPalette.brandDark,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Notification',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: BankPalette.textSubtle,
                            letterSpacing: 0.35,
                          ),
                        ),
                      ),
                      SizedBox(height: avatarRadius * 1.15),
                    ],
                  ),
                ),
              ),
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
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'RECENT ACTIVITY',
                      style: BankTypography.microLabel,
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: BankPalette.canvasAlt,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${_activities.length}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: BankPalette.textSecondary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                BankPressScale(
                  key: const ValueKey('bank-see-all'),
                  onTap: _openAllTransactionsSheet,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'See all',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: BankPalette.brand,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: BankPalette.brand,
                      ),
                    ],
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
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: BankPalette.border),
                boxShadow: BankPalette.cardShadow(
                  blur: 18,
                  offsetY: 6,
                  alpha: 0.04,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Material(
                  color: Colors.transparent,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _activities.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      color: BankPalette.border,
                      indent: 62,
                      endIndent: 14,
                    ),
                    itemBuilder: (context, index) {
                      final activity = _activities[index];
                      return _ActivityRow(
                        key: index == 0
                            ? const ValueKey('bank-latest-activity')
                            : ValueKey('bank-activity-$index'),
                        activity: activity,
                        compact: true,
                        onTap: () => _openReceipt(activity),
                      );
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
                          color: _menuOpen
                              ? BankPalette.white
                              : BankPalette.ink,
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
                      ? 38.0
                      : 20.0;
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
                              _buildActivitySection(),
                              0.26,
                              0.76,
                              dy: 0.1,
                            ),
                          ),
                          const SizedBox(height: 70),
                        ],
                      ),

                      // Translucent scrim over orb & list while radial menu is open.
                      Positioned.fill(
                        child: IgnorePointer(
                          ignoring: !_menuOpen,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _closeMenuIfOpen,
                            child: AnimatedOpacity(
                              duration: BankMotion.quick,
                              opacity: _menuOpen ? 1.0 : 0.0,
                              child: ColoredBox(
                                color: BankPalette.ink.withValues(alpha: 0.16),
                              ),
                            ),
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 4,
          vertical: compact ? 6 : 12,
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 32 : 40,
              height: compact ? 32 : 40,
              decoration: BoxDecoration(
                color: activity.isIncoming
                    ? BankPalette.successSurface
                    : BankPalette.canvas,
                borderRadius: BorderRadius.circular(compact ? 9 : 12),
                border: Border.all(
                  color: activity.isIncoming
                      ? BankPalette.brandBorder
                      : BankPalette.border,
                ),
              ),
              child: Icon(
                activity.icon,
                color: activity.isIncoming
                    ? BankPalette.success
                    : BankPalette.ink,
                size: compact ? 16 : 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activity.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BankTypography.titleMedium.copyWith(
                      fontSize: compact ? 13 : 14,
                      height: 1.18,
                    ),
                  ),
                  Text(
                    activity.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BankTypography.caption.copyWith(
                      fontSize: compact ? 11 : 11.5,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatBankCurrency(
                    activity.isIncoming ? activity.amount : -activity.amount,
                    includeSign: true,
                  ),
                  style: BankTypography.bodyMedium.copyWith(
                    fontSize: compact ? 12.5 : 13.5,
                    height: 1.18,
                    fontWeight: FontWeight.w700,
                    color: activity.isIncoming
                        ? BankPalette.success
                        : BankPalette.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  activity.dateLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.2,
                    color: BankPalette.textSubtle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (compact) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: BankPalette.textSubtle,
              ),
            ],
          ],
        ),
      ),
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
              child,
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
  });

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
