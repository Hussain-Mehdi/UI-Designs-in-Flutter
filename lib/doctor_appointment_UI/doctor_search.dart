import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'doctor_detail.dart';

class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen>
    with SingleTickerProviderStateMixin {
  static const _blue = Color(0xff3677E8);
  static const _ink = Color(0xff172033);
  static const _muted = Color(0xff697386);

  final _controller = TextEditingController();
  final _doctors = const [
    _SearchDoctor(
      'Dr. Amelia Wilson',
      'Cardiologist',
      'Mayo Clinic',
      '4.9',
      '12 years',
      'images/doctorappimages/doctor2.png',
    ),
    _SearchDoctor(
      'Dr. Benjamin Scott',
      'Neurologist',
      'Bellevue Hospital',
      '4.8',
      '10 years',
      'images/doctorappimages/doctor1.png',
    ),
    _SearchDoctor(
      'Dr. Lucas Martin',
      'Pediatrician',
      'ACMH Hospital',
      '4.7',
      '8 years',
      'images/doctorappimages/doctor.png',
    ),
    _SearchDoctor(
      'Dr. Sophia Chen',
      'Pulmonologist',
      'Mayo Clinic',
      '4.8',
      '9 years',
      'images/doctorappimages/doctor1.png',
    ),
  ];

  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onQueryChanged);
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..forward();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onQueryChanged)
      ..dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _onQueryChanged() => setState(() {});

  Widget _reveal(Widget child, double begin, double end) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.13),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim().toLowerCase();
    final specialtyQuery = switch (query) {
      'cardiology' => 'cardiologist',
      'neurology' => 'neurologist',
      'pediatrics' => 'pediatrician',
      'pulmonology' => 'pulmonologist',
      _ => query,
    };
    final results = _doctors.where((doctor) {
      return query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(specialtyQuery) ||
          doctor.hospital.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FC),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: _SearchHero(
                controller: _controller,
                entryController: _entryController,
                onBack: () => Navigator.pop(context),
              ),
            ),
            if (query.isEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
                sliver: SliverToBoxAdapter(
                  child: _reveal(
                    const _SectionHeading(
                      title: 'Find care by specialty',
                      subtitle: 'A great place to start',
                    ),
                    0.12,
                    0.42,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  delegate: SliverChildListDelegate([
                    _reveal(
                      _SpecialtyTile(
                        title: 'Heart',
                        specialty: 'Cardiology',
                        count: '12 specialists',
                        icon: CupertinoIcons.heart_fill,
                        color: const Color(0xffEE6B79),
                        surface: const Color(0xffffebee),
                        onTap: () => _setQuery('Cardiology'),
                      ),
                      0.18,
                      0.52,
                    ),
                    _reveal(
                      _SpecialtyTile(
                        title: 'Brain',
                        specialty: 'Neurology',
                        count: '10 specialists',
                        icon: CupertinoIcons.waveform_path_ecg,
                        color: const Color(0xff8368E8),
                        surface: const Color(0xfff0edff),
                        onTap: () => _setQuery('Neurology'),
                      ),
                      0.25,
                      0.59,
                    ),
                    _reveal(
                      _SpecialtyTile(
                        title: 'Children',
                        specialty: 'Pediatrics',
                        count: '15 specialists',
                        icon: CupertinoIcons.person_2_fill,
                        color: const Color(0xff25A98A),
                        surface: const Color(0xffe6f7f2),
                        onTap: () => _setQuery('Pediatrics'),
                      ),
                      0.32,
                      0.66,
                    ),
                    _reveal(
                      _SpecialtyTile(
                        title: 'Lungs',
                        specialty: 'Pulmonology',
                        count: '6 specialists',
                        icon: CupertinoIcons.wind,
                        color: const Color(0xff4299D1),
                        surface: const Color(0xffe8f5fc),
                        onTap: () => _setQuery('Pulmonology'),
                      ),
                      0.39,
                      0.73,
                    ),
                  ]),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 118,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: _reveal(
                    const _SectionHeading(
                      title: 'Doctors you may like',
                      subtitle: 'Trusted care, close to you',
                    ),
                    0.35,
                    0.72,
                  ),
                ),
              ),
            ] else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _SectionHeading(
                        title: 'Search results',
                        subtitle: 'The right care is closer than you think',
                      ),
                      Text(
                        '${results.length}',
                        style: const TextStyle(
                          color: _blue,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.search,
                          size: 44,
                          color: Color(0xffAAB3C1),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No doctors found',
                          style: TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Try another name or specialty.',
                          style: TextStyle(color: _muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doctor = results[index];
                    return _reveal(
                      _SearchDoctorCard(
                        doctor: doctor,
                        onTap: () => Navigator.push(
                          context,
                          PageRouteBuilder<void>(
                            transitionDuration: const Duration(
                              milliseconds: 650,
                            ),
                            pageBuilder: (_, _, _) => DoctorDetail(
                              name: doctor.name,
                              specialty: doctor.specialty,
                              hospital: doctor.hospital,
                              image: doctor.image,
                              rating: doctor.rating,
                              experience: doctor.experience,
                            ),
                            transitionsBuilder:
                                (_, animation, secondaryAnimation, child) {
                                  final curve = CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutCubic,
                                  );
                                  return FadeTransition(
                                    opacity: curve,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0.06, 0),
                                        end: Offset.zero,
                                      ).animate(curve),
                                      child: child,
                                    ),
                                  );
                                },
                          ),
                        ),
                      ),
                      0.42 + index * 0.12,
                      0.78 + index * 0.07,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _setQuery(String value) {
    _controller
      ..text = value
      ..selection = TextSelection.collapsed(offset: value.length);
  }
}

class _SearchHero extends StatelessWidget {
  const _SearchHero({
    required this.controller,
    required this.entryController,
    required this.onBack,
  });

  final TextEditingController controller;
  final AnimationController entryController;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final doctorMotion = CurvedAnimation(
      parent: entryController,
      curve: const Interval(0.12, 0.72, curve: Curves.elasticOut),
    );

    return SizedBox(
      height: 342,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff142C58), Color(0xff3677E8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(34),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -90,
                    right: -80,
                    child: _GlowCircle(
                      diameter: 250,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                  Positioned(
                    top: 105,
                    right: 105,
                    child: _GlowCircle(
                      diameter: 78,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 18,
            child: IconButton(
              onPressed: onBack,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                foregroundColor: Colors.white,
                minimumSize: const Size(44, 44),
              ),
              icon: const Icon(CupertinoIcons.back),
            ),
          ),
          const Positioned(
            top: 25,
            right: 22,
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.shield_fill,
                  color: Color(0xffB8E8D4),
                  size: 16,
                ),
                SizedBox(width: 5),
                Text(
                  'CARE YOU CAN TRUST',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 82,
            left: 22,
            child: _HeroCopy(
              animation: CurvedAnimation(
                parent: entryController,
                curve: const Interval(0.08, 0.5, curve: Curves.easeOutCubic),
              ),
            ),
          ),
          Positioned(
            right: -6,
            bottom: 36,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.72, end: 1).animate(doctorMotion),
              child: FadeTransition(
                opacity: doctorMotion,
                child: Image.asset(
                  'images/doctorappimages/doctor2.png',
                  width: 194,
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Positioned(
            right: 22,
            bottom: 166,
            child: _FloatingRating(animation: doctorMotion),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: Hero(
              tag: 'doctor-search-field',
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
                elevation: 10,
                shadowColor: const Color(0x44365080),
                child: TextField(
                  controller: controller,
                  autofocus: false,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search doctor, specialty...',
                    hintStyle: const TextStyle(
                      color: Color(0xff9AA4B2),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      CupertinoIcons.search,
                      color: Color(0xff3677E8),
                    ),
                    suffixIcon: controller.text.isEmpty
                        ? Container(
                            margin: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xff3677E8),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              CupertinoIcons.slider_horizontal_3,
                              color: Colors.white,
                              size: 20,
                            ),
                          )
                        : IconButton(
                            onPressed: controller.clear,
                            icon: const Icon(CupertinoIcons.xmark),
                          ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 19),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(19),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.08, 0.12),
          end: Offset.zero,
        ).animate(animation),
        child: const SizedBox(
          width: 225,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR HEALTH,',
                style: TextStyle(
                  color: Color(0xffB9D2FF),
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 9),
              Text(
                'in good hands.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  height: 1.02,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Meet trusted specialists who put you first.',
                style: TextStyle(
                  color: Color(0xffE0EBFF),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingRating extends StatelessWidget {
  const _FloatingRating({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26304466),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.star_fill,
                color: Color(0xffF5B640),
                size: 17,
              ),
              SizedBox(width: 4),
              Text(
                '4.9',
                style: TextStyle(
                  color: Color(0xff172033),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 5),
              Text(
                'top rated',
                style: TextStyle(color: Color(0xff697386), fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xff172033),
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xff8791A1), fontSize: 12),
        ),
      ],
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  const _SpecialtyTile({
    required this.title,
    required this.specialty,
    required this.count,
    required this.icon,
    required this.color,
    required this.surface,
    required this.onTap,
  });

  final String title;
  final String specialty;
  final String count;
  final IconData icon;
  final Color color;
  final Color surface;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 23),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff172033),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      count,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff697386),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchDoctor {
  const _SearchDoctor(
    this.name,
    this.specialty,
    this.hospital,
    this.rating,
    this.experience,
    this.image,
  );

  final String name;
  final String specialty;
  final String hospital;
  final String rating;
  final String experience;
  final String image;
}

class _SearchDoctorCard extends StatelessWidget {
  const _SearchDoctorCard({required this.doctor, required this.onTap});

  final _SearchDoctor doctor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'doctor-${doctor.name}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    doctor.image,
                    width: 76,
                    height: 82,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff172033),
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${doctor.specialty} • ${doctor.hospital}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff697386),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.star_fill,
                          color: Color(0xffF7B84B),
                          size: 17,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          doctor.rating,
                          style: const TextStyle(
                            color: Color(0xff344054),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          doctor.experience,
                          style: const TextStyle(
                            color: Color(0xff697386),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                CupertinoIcons.chevron_right,
                color: Color(0xff3568D4),
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
