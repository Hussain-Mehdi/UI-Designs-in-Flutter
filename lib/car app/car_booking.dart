import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'car_model.dart';
import 'car_style.dart';

/// Test-drive booking sheet. Resolves with the booking, or null if closed.
Future<TestDrive?> showTestDrive(BuildContext context, Vehicle vehicle) {
  return showModalBottomSheet<TestDrive>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xB3000000),
    builder: (_) => _BookingSheet(vehicle: vehicle),
  );
}

enum _Stage { form, processing, done }

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.vehicle});

  final Vehicle vehicle;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  int _day = 1;
  int _time = 1;
  int _showroom = 0;
  _Stage _stage = _Stage.form;
  TestDrive? _drive;

  DateTime get _date => _today.add(Duration(days: _day + 1));

  Future<void> _confirm() async {
    setState(() => _stage = _Stage.processing);
    await Future<void>.delayed(
      CarMotion.reduced(context)
          ? Duration.zero
          : const Duration(milliseconds: 1000),
    );
    if (!mounted) return;
    final drive = CarStore.book(
      vehicle: widget.vehicle,
      date: _date,
      time: CarStore.times[_time],
      showroom: CarStore.showrooms[_showroom],
    );
    setState(() {
      _drive = drive;
      _stage = _Stage.done;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: CarPalette.stage,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: CarPalette.line)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, math.max(bottom, 18)),
      child: AnimatedSize(
        duration: CarMotion.size(context, CarMotion.slow),
        curve: CarMotion.emphasized,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: CarMotion.of(context, CarMotion.medium),
          switchInCurve: CarMotion.emphasized,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(a),
              child: child,
            ),
          ),
          child: _stage == _Stage.done
              ? _Success(key: const ValueKey('done'), drive: _drive!)
              : _form(context),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final v = widget.vehicle;
    return SingleChildScrollView(
      key: const ValueKey('form'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: CarPalette.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 74,
                height: 52,
                decoration: BoxDecoration(
                  color: CarPalette.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(6),
                child: carImage(v.image),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Book a test drive',
                      style: TextStyle(
                        color: CarPalette.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      v.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CarPalette.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const _Label('Pick a day'),
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 10,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final d = _today.add(Duration(days: i + 1));
                final on = i == _day;
                return CarPressable(
                  key: ValueKey('car-day-$i'),
                  onTap: () => setState(() => _day = i),
                  child: AnimatedContainer(
                    duration: CarMotion.of(context, CarMotion.quick),
                    curve: Curves.easeOut,
                    width: 58,
                    decoration: BoxDecoration(
                      gradient: on ? CarPalette.ionGradient : null,
                      color: on ? null : CarPalette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: on ? Colors.transparent : CarPalette.line,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekdayShort(d),
                          style: TextStyle(
                            color: on ? Colors.white70 : CarPalette.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.day}',
                          style: const TextStyle(
                            color: CarPalette.text,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const _Label('Time'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.6,
            children: [
              for (var i = 0; i < CarStore.times.length; i++)
                CarPressable(
                  key: ValueKey('car-time-$i'),
                  onTap: () => setState(() => _time = i),
                  child: AnimatedContainer(
                    duration: CarMotion.of(context, CarMotion.quick),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == _time
                          ? CarPalette.ionSoft
                          : CarPalette.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: i == _time ? CarPalette.ion : CarPalette.line,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        CarStore.times[i],
                        style: TextStyle(
                          color: i == _time
                              ? CarPalette.text
                              : CarPalette.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const _Label('Showroom'),
          const SizedBox(height: 10),
          for (var i = 0; i < CarStore.showrooms.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CarPressable(
                key: ValueKey('car-showroom-$i'),
                scale: 0.98,
                onTap: () => setState(() => _showroom = i),
                child: AnimatedContainer(
                  duration: CarMotion.of(context, CarMotion.quick),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: CarPalette.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: i == _showroom ? CarPalette.ion : CarPalette.line,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: CarPalette.muted,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          CarStore.showrooms[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: CarPalette.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AnimatedScale(
                        scale: i == _showroom ? 1 : 0,
                        duration: CarMotion.of(context, CarMotion.medium),
                        curve: CarMotion.pop,
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: CarPalette.ion,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          Center(
            child: _ConfirmButton(
              busy: _stage == _Stage.processing,
              label: 'Confirm · ${formatDriveDate(_date)}',
              onTap: _confirm,
            ),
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
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: CarPalette.faint,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
      ),
    );
  }
}

/// Full-width button that shrinks into a spinning ring while booking.
class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({
    required this.busy,
    required this.label,
    required this.onTap,
  });

  final bool busy;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => CarPressable(
        key: const ValueKey('car-confirm'),
        onTap: busy ? null : onTap,
        child: AnimatedContainer(
          duration: CarMotion.of(context, CarMotion.medium),
          curve: CarMotion.emphasized,
          width: busy ? 56 : box.maxWidth,
          height: 56,
          decoration: BoxDecoration(
            gradient: CarPalette.ionGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x663D9BFF),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: busy
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Booking confirmed: a digital key card flips in, then the details.
class _Success extends StatelessWidget {
  const _Success({super.key, required this.drive});

  final TestDrive drive;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 14),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: CarMotion.of(context, const Duration(milliseconds: 1100)),
          curve: Curves.easeOutBack,
          builder: (context, t, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY((1 - t) * -math.pi / 2)
              ..rotateX((1 - t) * 0.25),
            child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
          ),
          child: _KeyCard(drive: drive),
        ),
        const SizedBox(height: 22),
        CarEntrance(
          delay: const Duration(milliseconds: 500),
          child: Text(
            'You’re booked!',
            key: const ValueKey('car-success-title'),
            style: const TextStyle(
              color: CarPalette.text,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        CarEntrance(
          delay: const Duration(milliseconds: 600),
          child: Text(
            'Your digital key unlocks the ${drive.vehicle.name} on '
            '${formatDriveDate(drive.date)} at ${drive.time}.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: CarPalette.muted, height: 1.45),
          ),
        ),
        const SizedBox(height: 22),
        CarEntrance(
          delay: const Duration(milliseconds: 700),
          child: CarPressable(
            key: const ValueKey('car-done'),
            onTap: () => Navigator.of(context).pop(drive),
            child: Container(
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: CarPalette.surface,
                borderRadius: BorderRadius.circular(27),
                border: Border.all(color: CarPalette.line),
              ),
              child: const Text(
                'Done',
                style: TextStyle(
                  color: CarPalette.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KeyCard extends StatelessWidget {
  const _KeyCard({required this.drive});

  final TestDrive drive;

  @override
  Widget build(BuildContext context) {
    final v = drive.vehicle;
    return AspectRatio(
      aspectRatio: 1.7,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(v.tint, Colors.black, 0.25)!,
              const Color(0xFF0B0F16),
            ],
          ),
          border: Border.all(color: const Color(0x33FFFFFF)),
          boxShadow: [
            BoxShadow(
              color: v.tint.withValues(alpha: 0.45),
              blurRadius: 34,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: 18,
              width: 190,
              child: Opacity(opacity: 0.95, child: carImage(v.image)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      carBrand,
                      style: TextStyle(
                        color: CarPalette.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.nfc_rounded, color: Colors.white70),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Digital key',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  v.name,
                  style: const TextStyle(
                    color: CarPalette.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  drive.code,
                  key: const ValueKey('car-drive-code'),
                  style: const TextStyle(
                    color: CarPalette.champagne,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
