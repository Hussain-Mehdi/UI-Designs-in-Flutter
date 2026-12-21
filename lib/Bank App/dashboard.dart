import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bank_widgets.dart';

class TransactionDone extends StatefulWidget {
  const TransactionDone({
    super.key,
    this.title = 'Done',
    this.message = 'You successfully have refilled the car.',
    this.primaryLabel = 'AMOUNT',
    this.primaryValue = '25',
    this.primaryUnit = 'LTR',
    this.secondaryLabel = 'WITHDRAW',
    this.secondaryValue = '34.45',
    this.secondaryUnit = '\$',
    this.merchantName = 'Shell Station',
    this.transactionId = '#BK-48291',
    this.dateLabel = 'Today · 2:45 PM',
    this.isIncoming = false,
    this.onDone,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final String primaryValue;
  final String primaryUnit;
  final String secondaryLabel;
  final String secondaryValue;
  final String secondaryUnit;
  final String merchantName;
  final String transactionId;
  final String dateLabel;
  final bool isIncoming;
  final VoidCallback? onDone;

  @override
  State<TransactionDone> createState() => _TransactionDoneState();
}

class _TransactionDoneState extends State<TransactionDone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String? _activeAction;
  bool _copiedId = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  Animation<double>? _routeAnimation;
  bool _entranceStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entranceStarted || _routeAnimation != null) return;

    // Hold the celebration until the page transition has mostly landed, so
    // the checkmark and confetti play on a fully revealed screen.
    final routeAnimation = ModalRoute.of(context)?.animation;
    if (routeAnimation == null || routeAnimation.value >= 0.7) {
      _startEntrance();
    } else {
      _routeAnimation = routeAnimation..addListener(_onRouteTick);
    }
  }

  void _onRouteTick() {
    if ((_routeAnimation?.value ?? 1) >= 0.7) _startEntrance();
  }

  void _startEntrance() {
    if (_entranceStarted) return;
    _entranceStarted = true;
    _routeAnimation?.removeListener(_onRouteTick);
    _controller.forward();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _routeAnimation?.removeListener(_onRouteTick);
    _controller.dispose();
    super.dispose();
  }

  void _triggerReceiptAction(String id, String feedback) {
    setState(() => _activeAction = id);
    showBankToast(context, feedback, bottomOffset: 96);
  }

  void _copyReference() {
    Clipboard.setData(ClipboardData(text: widget.transactionId));
    setState(() => _copiedId = true);
    showBankToast(
      context,
      'Copied ${widget.transactionId} to clipboard',
      bottomOffset: 96,
    );
  }

  Widget _buildStatusOrb(double orbSize) {
    final orbScaleAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.36, curve: BankMotion.pop),
    );
    final confettiAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 1.0, curve: Curves.linear),
    );
    final checkAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.66, curve: BankMotion.decelerate),
    );
    final pulseAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 1.0, curve: Curves.linear),
    );
    final textAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.72, curve: BankMotion.decelerate),
    );

    final accent = widget.isIncoming ? BankPalette.success : BankPalette.brand;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          width: orbSize + 100,
          height: orbSize + 40,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: Size(orbSize + 100, orbSize + 100),
                painter: ConfirmationPulsePainter(
                  progress: pulseAnim.value,
                  orbRadius: orbSize / 2,
                  color: accent,
                ),
              ),
              // Celebration burst bursting out from behind the status orb.
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: BankConfettiPainter(
                      progress: confettiAnim.value,
                      origin: Alignment.center,
                    ),
                  ),
                ),
              ),
              Transform.scale(
                scale: 0.7 + 0.3 * orbScaleAnim.value,
                child: Opacity(
                  opacity: (orbScaleAnim.value * 2.5).clamp(0.0, 1.0),
                  child: Container(
                    width: orbSize,
                    height: orbSize,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: BankPalette.white,
                      border: Border.all(color: BankPalette.border, width: 1.2),
                      boxShadow: BankPalette.cardShadow(
                        blur: 36,
                        offsetY: 16,
                        alpha: 0.08,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: BankPalette.brandSurface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: BankPalette.brandBorder,
                              width: 1.2,
                            ),
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CustomPaint(
                                painter: AnimatedCheckmarkPainter(
                                  progress: checkAnim.value,
                                  color: accent,
                                  strokeWidth: 3.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Opacity(
                          opacity: textAnim.value,
                          child: Transform.translate(
                            offset: Offset(0, (1 - textAnim.value) * 6),
                            child: Text(
                              widget.title,
                              style: BankTypography.receiptTitle,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Opacity(
                          opacity: textAnim.value,
                          child: Text(
                            widget.message,
                            textAlign: TextAlign.center,
                            style: BankTypography.caption.copyWith(
                              color: BankPalette.textSecondary,
                              height: 1.38,
                            ),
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
    );
  }

  Widget _buildReceiptCard() {
    final sheetSlide = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.72, curve: BankMotion.decelerate),
    );
    final detailFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.88, curve: BankMotion.decelerate),
    );
    final buttonFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.54, 1.0, curve: BankMotion.decelerate),
    );

    final countUp = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.9, curve: BankMotion.decelerate),
    );

    const notchY = 152.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.14),
        end: Offset.zero,
      ).animate(sheetSlide),
      child: FadeTransition(
        opacity: sheetSlide,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: BankPalette.elevatedShadow(
              blur: 32,
              offsetY: -8,
              alpha: 0.08,
            ),
          ),
          child: ClipPath(
            clipper: TicketNotchClipper(
              notchY: notchY,
              notchRadius: 10,
              topRadius: 32,
            ),
            child: Container(
              width: double.infinity,
              color: BankPalette.white,
              padding: EdgeInsets.fromLTRB(26, 26, 26, 24 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Merchant & copyable transaction ID header pill.
                  FadeTransition(
                    opacity: detailFade,
                    child: BankPressScale(
                      key: const ValueKey('receipt-copy-id'),
                      tooltip: 'Copy reference ID',
                      scaleDown: 0.96,
                      onTap: _copyReference,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: BankPalette.canvas,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: BankPalette.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: BankPalette.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                '${widget.merchantName} · ${widget.transactionId}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: BankPalette.inkSoft,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              _copiedId
                                  ? Icons.check_rounded
                                  : Icons.copy_rounded,
                              size: 13,
                              color: _copiedId
                                  ? BankPalette.success
                                  : BankPalette.textSubtle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Amount & Withdraw columns.
                  FadeTransition(
                    opacity: detailFade,
                    child: Row(
                      children: [
                        Expanded(
                          child: _ReceiptMetric(
                            label: widget.primaryLabel,
                            value: widget.primaryValue,
                            unit: widget.primaryUnit,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 44,
                          color: BankPalette.border,
                        ),
                        Expanded(
                          // Amount ticks up from zero as the receipt lands.
                          child: AnimatedBuilder(
                            animation: countUp,
                            builder: (context, _) {
                              final target = double.tryParse(
                                widget.secondaryValue,
                              );
                              final shown = target == null
                                  ? widget.secondaryValue
                                  : (target * countUp.value).toStringAsFixed(2);
                              return _ReceiptMetric(
                                label: widget.secondaryLabel,
                                value: shown,
                                unit: widget.secondaryUnit,
                                accent: widget.isIncoming
                                    ? BankPalette.success
                                    : BankPalette.ink,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const DashedDivider(color: BankPalette.borderStrong),
                  const SizedBox(height: 16),

                  FadeTransition(
                    opacity: detailFade,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.dateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BankTypography.caption,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: BankPalette.successSurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'SETTLED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: BankPalette.success,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Crisp vector receipt action buttons.
                  FadeTransition(
                    opacity: detailFade,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ReceiptActionButton(
                          id: 'share',
                          label: 'Share',
                          icon: Icons.ios_share_rounded,
                          selected: _activeAction == 'share',
                          onTap: () => _triggerReceiptAction(
                            'share',
                            'Receipt link ready to share',
                          ),
                        ),
                        _ReceiptActionButton(
                          id: 'download',
                          label: 'Save PDF',
                          icon: Icons.download_rounded,
                          selected: _activeAction == 'download',
                          onTap: () => _triggerReceiptAction(
                            'download',
                            'Saved receipt ${widget.transactionId}',
                          ),
                        ),
                        _ReceiptActionButton(
                          id: 'print',
                          label: 'Print',
                          icon: Icons.print_outlined,
                          selected: _activeAction == 'print',
                          onTap: () => _triggerReceiptAction(
                            'print',
                            'Receipt sent to print queue',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Confident full-width Slate 900 primary CTA button.
                  FadeTransition(
                    opacity: buttonFade,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.2),
                        end: Offset.zero,
                      ).animate(buttonFade),
                      child: SizedBox(
                        width: double.infinity,
                        child: BankPressScale(
                          key: const ValueKey('transaction-ok'),
                          onTap: () {
                            if (widget.onDone != null) {
                              widget.onDone!();
                            } else {
                              Navigator.of(context).maybePop();
                            }
                          },
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              gradient: BankPalette.heroGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: BankPalette.elevatedShadow(
                                color: BankPalette.ink,
                                alpha: 0.22,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Ok',
                                style: BankTypography.button.copyWith(
                                  color: BankPalette.white,
                                ),
                              ),
                            ),
                          ),
                        ),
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
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: BankPalette.canvasAlt,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF3F6F9), Color(0xFFE7F2F0)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final orbSize = math
                      .min(
                        constraints.maxWidth * 0.56,
                        constraints.maxHeight * 0.30,
                      )
                      .clamp(178.0, 228.0);

                  return Column(
                    children: [
                      if (canPop)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: BankPressScale(
                              tooltip: 'Close receipt',
                              onTap: () => Navigator.of(context).maybePop(),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: BankPalette.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: BankPalette.border),
                                  boxShadow: BankPalette.cardShadow(
                                    blur: 10,
                                    offsetY: 3,
                                    alpha: 0.04,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: BankPalette.ink,
                                  size: 19,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 24),
                      const Spacer(),
                      _buildStatusOrb(orbSize),
                      const Spacer(),
                      _buildReceiptCard(),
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

class _ReceiptMetric extends StatelessWidget {
  const _ReceiptMetric({
    required this.label,
    required this.value,
    required this.unit,
    this.accent = BankPalette.ink,
  });

  final String label;
  final String value;
  final String unit;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label.toUpperCase(), style: BankTypography.microLabel),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BankTypography.metricValue.copyWith(color: accent),
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 3),
              Text(
                unit.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BankPalette.textMuted,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ReceiptActionButton extends StatelessWidget {
  const _ReceiptActionButton({
    required this.id,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BankPressScale(
      key: ValueKey('receipt-action-$id'),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: BankMotion.quick,
            curve: BankMotion.decelerate,
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: selected ? BankPalette.brandSurface : BankPalette.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? BankPalette.brand : BankPalette.border,
              ),
            ),
            child: Icon(
              selected ? Icons.check_rounded : icon,
              color: selected ? BankPalette.brand : BankPalette.ink,
              size: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: selected ? BankPalette.brand : BankPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
