import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'doctor_profiles.dart';

class DoctorDetail extends StatefulWidget {
  const DoctorDetail({
    super.key,
    this.name = 'Dr. Amelia Wilson',
    this.specialty = 'Cardiologist',
    this.hospital = 'Mayo Clinic',
    this.image = 'images/doctorappimages/doctor2.png',
    this.rating = '4.9',
    this.experience = '12 years',
    this.location = '',
    this.focus = '',
    this.profileUrl = '',
    this.accent = const Color(0xff3568D4),
  });

  final String name;
  final String specialty;
  final String hospital;
  final String image;
  final String rating;
  final String experience;
  final String location;
  final String focus;
  final String profileUrl;
  final Color accent;

  @override
  State<DoctorDetail> createState() => _DoctorDetailState();
}

class _DoctorDetailState extends State<DoctorDetail>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xff3568D4);
  static const _ink = Color(0xff172033);
  static const _muted = Color(0xff697386);
  static const _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _weekdayShortNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  int _selectedDate = 0;
  int _selectedTime = 1;
  bool _favorite = false;
  bool _booked = false;
  final GlobalKey _appointmentActionKey = GlobalKey();
  OverlayEntry? _appointmentFlightEntry;
  late final List<DateTime> _availableDates;
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateUtils.dateOnly(DateTime.now())
        .add(const Duration(days: 1));
    _availableDates = List.generate(
      5,
      (index) => tomorrow.add(Duration(days: index)),
    );
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _appointmentFlightEntry?.remove();
    _entryController.dispose();
    super.dispose();
  }

  Widget _reveal(Widget child, double begin, double end) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Future<void> _confirmAppointment(List<String> times) async {
    final selectedDate = _availableDates[_selectedDate];
    final date =
        '${_weekdayShortNames[selectedDate.weekday - 1]} ${selectedDate.day} • ${_monthNames[selectedDate.month - 1]}';
    final time = times[_selectedTime];
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: const Color(0x660F1B31),
      builder: (context) => _AppointmentConfirmationDialog(
        name: widget.name,
        specialty: widget.specialty,
        hospital: widget.hospital,
        image: widget.image,
        date: date,
        time: time,
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _booked = true);
      _animateAppointmentFlight();
    }
  }

  Future<void> _copyProfileLink() async {
    await Clipboard.setData(ClipboardData(text: widget.profileUrl));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Public profile link copied')));
  }

  void _animateAppointmentFlight() {
    final overlay = Overlay.of(context);
    final overlayObject = overlay.context.findRenderObject();
    final actionObject = _appointmentActionKey.currentContext
        ?.findRenderObject();
    if (overlayObject is! RenderBox || actionObject is! RenderBox) {
      return;
    }

    final end = actionObject.localToGlobal(
      actionObject.size.center(Offset.zero),
      ancestor: overlayObject,
    );
    final start = Offset(
      overlayObject.size.width / 2,
      overlayObject.size.height * 0.88,
    );

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AppointmentFlight(
        start: start,
        end: end,
        onComplete: () {
          if (identical(_appointmentFlightEntry, entry)) {
            _appointmentFlightEntry = null;
            entry.remove();
          }
        },
      ),
    );
    _appointmentFlightEntry = entry;
    overlay.insert(entry);
  }

  String _formatDateAccessibility(DateTime date) {
    return '${_weekdayNames[date.weekday - 1]} ${_monthNames[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final times = ['09:00 AM', '10:30 AM', '12:00 PM', '02:30 PM', '04:00 PM'];
    final selectedDate = _availableDates[_selectedDate];

    return Scaffold(
      backgroundColor: const Color(0xffF7F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xffF7F9FC),
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: IconButton(
            style: IconButton.styleFrom(backgroundColor: Colors.white),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(CupertinoIcons.back, color: _ink),
          ),
        ),
        title: const Text(
          'Doctor profile',
          style: TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: SizedBox(
              key: _appointmentActionKey,
              width: 48,
              height: 48,
              child: Semantics(
                label: _booked ? '1 appointment booked' : 'Appointments',
                liveRegion: _booked,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Image.asset(
                        'images/doctorappimages/medical_appointment.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                      Positioned(
                        top: -8,
                        right: -10,
                        child: AnimatedScale(
                          scale: _booked ? 1 : 0,
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.elasticOut,
                          child: Container(
                            key: const ValueKey('appointment-count-badge'),
                            width: 19,
                            height: 19,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Color(0xffE5484D),
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              '1',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              style: IconButton.styleFrom(backgroundColor: Colors.white),
              onPressed: () => setState(() => _favorite = !_favorite),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Curves.elasticOut,
                  ),
                  child: child,
                ),
                child: Icon(
                  _favorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  key: ValueKey(_favorite),
                  color: _favorite ? const Color(0xffE66A78) : _ink,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _reveal(
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Container(
                height: 250,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xffE6F0FF), Color(0xffC8DCFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -34,
                      right: -25,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.26),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      top: 20,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.profileUrl.isEmpty
                                  ? CupertinoIcons.circle_fill
                                  : CupertinoIcons.doc_text_fill,
                              size: 11,
                              color: widget.profileUrl.isEmpty
                                  ? Color(0xff27AE83)
                                  : _primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              widget.profileUrl.isEmpty
                                  ? 'NEXT AVAILABLE'
                                  : 'PUBLIC PROFILE',
                              style: TextStyle(
                                color: widget.profileUrl.isEmpty
                                    ? Color(0xff2D725F)
                                    : _primary,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      top: 75,
                      child: SizedBox(
                        width: 145,
                        child: Text(
                          widget.specialty,
                          maxLines: 2,
                          style: const TextStyle(
                            color: Color(0xff244C8F),
                            fontSize: 22,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 210,
                      top: 132,
                      child: widget.profileUrl.isEmpty
                          ? Row(
                              children: [
                                const Icon(
                                  CupertinoIcons.star_fill,
                                  size: 18,
                                  color: Color(0xffE9A92F),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  widget.rating,
                                  style: const TextStyle(
                                    color: Color(0xff244C8F),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Flexible(
                                  child: Text(
                                    'patient rating',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xff54719B),
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                const Icon(
                                  CupertinoIcons.location_solid,
                                  size: 13,
                                  color: Color(0xff54719B),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    widget.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xff244C8F),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    Positioned(
                      right: -7,
                      bottom: -6,
                      child: Hero(
                        tag: 'doctor-${widget.name}',
                        child: DoctorAvatar(
                          name: widget.name,
                          accent: widget.accent,
                          image: widget.image,
                          width: 205,
                          height: 236,
                          borderRadius: BorderRadius.circular(70),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            0.0,
            0.42,
          ),
          const SizedBox(height: 14),
          _reveal(
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              CupertinoIcons.location,
                              size: 16,
                              color: _muted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.hospital,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    CupertinoIcons.check_mark_circled_solid,
                    color: _primary,
                    size: 23,
                  ),
                ],
              ),
            ),
            0.08,
            0.48,
          ),
          const SizedBox(height: 14),
          if (widget.profileUrl.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  _Stat(
                    value: widget.rating,
                    label: 'Rating',
                    icon: CupertinoIcons.star_fill,
                  ),
                  _DividerLine(),
                  _Stat(
                    value: '1.2k',
                    label: 'Patients',
                    icon: CupertinoIcons.person_2,
                  ),
                  _DividerLine(),
                  _Stat(
                    value: widget.experience,
                    label: 'Experience',
                    icon: CupertinoIcons.briefcase,
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        CupertinoIcons.doc_text_fill,
                        color: _primary,
                        size: 17,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'PUBLIC DIRECTORY LISTING',
                        style: TextStyle(
                          color: _primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sample profile details are sourced from the provider directory.',
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _copyProfileLink,
                      icon: const Icon(CupertinoIcons.link, size: 15),
                      label: const Text('Copy official profile link'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: _primary,
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(
            widget.profileUrl.isEmpty ? 'About' : 'Profile highlights',
            style: TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.focus.isEmpty
                ? 'A highly experienced specialist focused on clear communication, preventive care, and personalized treatment plans for every patient.'
                : widget.focus,
            style: const TextStyle(color: _muted, height: 1.55, fontSize: 13),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                widget.profileUrl.isEmpty
                    ? 'Choose a date'
                    : 'Choose a sample date',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffEAF1FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.calendar,
                      size: 14,
                      color: _primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_monthNames[selectedDate.month - 1]} ${selectedDate.year}',
                      style: const TextStyle(
                        color: _primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 94,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _availableDates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 9),
              itemBuilder: (context, index) {
                final selected = index == _selectedDate;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: _formatDateAccessibility(_availableDates[index]),
                  child: GestureDetector(
                    key: ValueKey('appointment-date-$index'),
                    onTap: () => setState(() => _selectedDate = index),
                    child: AnimatedScale(
                      scale: selected ? 1 : 0.96,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutBack,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        width: 62,
                        decoration: BoxDecoration(
                          gradient: selected
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xff4C83E8),
                                    Color(0xff3568D4),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: selected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(19),
                          border: selected
                              ? null
                              : Border.all(color: const Color(0xffE8ECF2)),
                          boxShadow: selected
                              ? const [
                                  BoxShadow(
                                    color: Color(0x333568D4),
                                    blurRadius: 13,
                                    offset: Offset(0, 6),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _weekdayShortNames[_availableDates[index]
                                      .weekday -
                                  1],
                              style: TextStyle(
                                color: selected
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : _muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 220),
                              style: TextStyle(
                                color: selected ? Colors.white : _ink,
                                fontSize: selected ? 21 : 19,
                                fontWeight: FontWeight.w800,
                              ),
                              child: Text('${_availableDates[index].day}'),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: selected ? 5 : 4,
                              height: selected ? 5 : 4,
                              decoration: BoxDecoration(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xffD5DCE7),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                widget.profileUrl.isEmpty
                    ? 'Available time'
                    : 'Sample appointment times',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Local time',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: times.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 64,
            ),
            itemBuilder: (context, index) {
              final selected = index == _selectedTime;
              return Semantics(
                button: true,
                selected: selected,
                label: '${times[index]}, available',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: () => setState(() => _selectedTime = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xffEAF1FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: selected ? _primary : const Color(0xffE8ECF2),
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: selected
                                  ? _primary
                                  : const Color(0xffF2F5FA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              CupertinoIcons.clock,
                              size: 17,
                              color: selected ? Colors.white : _muted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              times[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selected ? _primary : _ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: selected
                                ? const Icon(
                                    CupertinoIcons.check_mark_circled_solid,
                                    key: ValueKey('selected'),
                                    color: _primary,
                                    size: 17,
                                  )
                                : const SizedBox(
                                    key: ValueKey('unselected'),
                                    width: 17,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: FilledButton(
            key: ValueKey(_booked),
            onPressed: _booked ? null : () => _confirmAppointment(times),
            style: FilledButton.styleFrom(
              backgroundColor: _primary,
              disabledBackgroundColor: _primary,
              disabledForegroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _booked
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.check_mark_circled_solid,
                        key: ValueKey('appointment-booked-check'),
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Appointment booked',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  )
                : const Text(
                    'Book appointment',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
          ),
        ),
      ),
    );
  }
}

class _AppointmentFlight extends StatelessWidget {
  const _AppointmentFlight({
    required this.start,
    required this.end,
    required this.onComplete,
  });

  final Offset start;
  final Offset end;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
      onEnd: onComplete,
      builder: (context, progress, child) {
        final position = Offset(
          start.dx + (end.dx - start.dx) * progress,
          start.dy +
              (end.dy - start.dy) * progress -
              56 * progress * (1 - progress) * 4,
        );
        return Positioned(
          left: position.dx - 24,
          top: position.dy - 24,
          child: IgnorePointer(
            child: Transform.scale(scale: 1 - progress * 0.35, child: child),
          ),
        );
      },
      child: Container(
        key: const ValueKey('appointment-flight'),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xffDCE7FC)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3324488A),
              blurRadius: 18,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Image.asset(
          'images/doctorappimages/medical_appointment.png',
          width: 36,
          height: 36,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _AppointmentConfirmationDialog extends StatefulWidget {
  const _AppointmentConfirmationDialog({
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.image,
    required this.date,
    required this.time,
  });

  final String name;
  final String specialty;
  final String hospital;
  final String image;
  final String date;
  final String time;

  @override
  State<_AppointmentConfirmationDialog> createState() =>
      _AppointmentConfirmationDialogState();
}

class _AppointmentConfirmationDialogState
    extends State<_AppointmentConfirmationDialog> {
  bool _isBooking = false;
  bool _isConfirmed = false;

  Future<void> _confirmBooking() async {
    if (_isBooking || _isConfirmed) {
      return;
    }

    setState(() => _isBooking = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) {
      return;
    }
    setState(() => _isConfirmed = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const dialogTheme = CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: Color(0xff3568D4),
    );

    return CupertinoTheme(
      data: dialogTheme,
      child: DefaultTextStyle(
        style: dialogTheme.textTheme.textStyle,
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xffFFFFFF),
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F172033),
                  blurRadius: 28,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xffDDE3EC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'APPOINTMENT SUMMARY',
                              style: TextStyle(
                                color: Color(0xff6480AF),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Confirm your visit',
                              style: TextStyle(
                                color: Color(0xff172033),
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Review the details before booking.',
                              style: TextStyle(
                                color: Color(0xff7B8493),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        minSize: 36,
                        onPressed: () => Navigator.pop(context, false),
                        child: const Icon(
                          CupertinoIcons.xmark,
                          color: Color(0xff8D98A8),
                          size: 17,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F7FC),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xffEAF0F8)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: DoctorAvatar(
                            name: widget.name,
                            accent: const Color(0xff3568D4),
                            image: widget.image,
                            width: 62,
                            height: 70,
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xff172033),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.specialty,
                                style: const TextStyle(
                                  color: Color(0xff3568D4),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    CupertinoIcons.check_mark_circled_solid,
                                    size: 13,
                                    color: Color(0xff28A783),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      widget.hospital,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xff778294),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AppointmentSummaryTile(
                          icon: CupertinoIcons.calendar,
                          label: 'DATE',
                          value: widget.date,
                          iconColor: const Color(0xff4D75D8),
                          background: const Color(0xffF0F4FF),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AppointmentSummaryTile(
                          icon: CupertinoIcons.clock,
                          label: 'TIME',
                          value: widget.time,
                          iconColor: const Color(0xff248E79),
                          background: const Color(0xffECF8F4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 54,
                    borderRadius: BorderRadius.circular(17),
                    color: _isConfirmed
                        ? const Color(0xff239A79)
                        : const Color(0xff3568D4),
                    onPressed: _isConfirmed ? null : _confirmBooking,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _isBooking && !_isConfirmed
                          ? const Row(
                              key: ValueKey('appointment-booking'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CupertinoActivityIndicator(color: Colors.white),
                                SizedBox(width: 10),
                                Text(
                                  'Booking...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            )
                          : _isConfirmed
                          ? const Row(
                              key: ValueKey('appointment-confirmed'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  CupertinoIcons.check_mark_circled_solid,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Confirmed!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            )
                          : const Row(
                              key: ValueKey('confirm-appointment'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Confirm booking',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  CupertinoIcons.arrow_right,
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ],
                            ),
                    ),
                  ),
                  Center(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      minSize: 36,
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text(
                        'Change date or time',
                        style: TextStyle(
                          color: Color(0xff6E7C92),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
}

class _AppointmentSummaryTile extends StatelessWidget {
  const _AppointmentSummaryTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.background,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.fromLTRB(11, 10, 9, 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xff172033),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: const Color(0xff3568D4), size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xff172033),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: Color(0xff697386), fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 46, color: const Color(0xffEEF1F5));
  }
}
