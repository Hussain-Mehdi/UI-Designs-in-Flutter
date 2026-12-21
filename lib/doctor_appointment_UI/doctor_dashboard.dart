import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'doctor_detail.dart';
import 'doctor_profiles.dart';
import 'doctor_search.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xff3568D4);
  static const _ink = Color(0xff172033);
  static const _muted = Color(0xff697386);

  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Widget _reveal(Widget child, double begin, double end) {
    final safeBegin = begin.clamp(0.0, 0.98).toDouble();
    final safeEnd = end.clamp(safeBegin + 0.02, 1.0).toDouble();
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(safeBegin, safeEnd, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  void _openSearch({String initialQuery = ''}) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) =>
            DoctorSearchScreen(initialQuery: initialQuery),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final specialties = <_Specialty>[
      const _Specialty(
        'Cardiology',
        '1 sample profile',
        CupertinoIcons.heart,
        Color(0xffEEF5FF),
      ),
      const _Specialty(
        'Dentistry',
        '1 sample profile',
        CupertinoIcons.plus_app,
        Color(0xffFFF3EA),
      ),
      const _Specialty(
        'Neurology',
        '1 sample profile',
        CupertinoIcons.waveform_path_ecg,
        Color(0xffF1EEFF),
      ),
      const _Specialty(
        'Pediatrics',
        '1 sample profile',
        CupertinoIcons.person_2_fill,
        Color(0xffEAF8F4),
      ),
      const _Specialty(
        'Pulmonology',
        '1 sample profile',
        CupertinoIcons.wind,
        Color(0xffEEF8FC),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xffF7F9FC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverToBoxAdapter(
                child: _reveal(
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/doctor_profiles/main_profile_avatar.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good morning',
                              style: TextStyle(
                                color: _muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Find your doctor',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          minimumSize: const Size(44, 44),
                        ),
                        icon: const Icon(CupertinoIcons.bell),
                      ),
                    ],
                  ),
                  0.0,
                  0.32,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              sliver: SliverToBoxAdapter(
                child: _reveal(
                  Hero(
                    tag: 'doctor-search-field',
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: TextField(
                        readOnly: true,
                        onTap: _openSearch,
                        decoration: InputDecoration(
                          hintText: 'Search doctors, specialties...',
                          prefixIcon: const Icon(
                            CupertinoIcons.search,
                            color: _muted,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              CupertinoIcons.slider_horizontal_3,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  0.10,
                  0.42,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Specialties',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: _openSearch,
                      child: const Text('See all'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _reveal(
                SizedBox(
                  height: 122,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: specialties.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final specialty = specialties[index];
                      return Material(
                        color: specialty.background,
                        borderRadius: BorderRadius.circular(18),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () =>
                              _openSearch(initialQuery: specialty.name),
                          child: SizedBox(
                            width: 150,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      specialty.icon,
                                      color: _primary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          specialty.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: _ink,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          specialty.count,
                                          style: const TextStyle(
                                            color: _muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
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
                0.24,
                0.68,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Featured profiles',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: _openSearch,
                      child: const Text('View all'),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
              sliver: SliverList.separated(
                itemCount: doctorProfiles.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doctor = doctorProfiles[index];
                  return _reveal(
                    _DoctorCard(
                      doctor: doctor,
                      onTap: () => Navigator.push(
                        context,
                        PageRouteBuilder<void>(
                          transitionDuration: const Duration(milliseconds: 700),
                          reverseTransitionDuration: const Duration(
                            milliseconds: 500,
                          ),
                          pageBuilder: (_, animation, secondaryAnimation) =>
                              DoctorDetail(
                                name: doctor.name,
                                specialty: doctor.specialty,
                                hospital: doctor.clinic,
                                image: doctor.imageAsset,
                                rating: '',
                                experience: '',
                                location: doctor.location,
                                focus: doctor.focus,
                                profileUrl: doctor.sourceUrl,
                                accent: doctor.accent,
                              ),
                          transitionsBuilder:
                              (_, animation, secondaryAnimation, child) {
                                final curved = CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                );
                                return FadeTransition(
                                  opacity: curved,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.08, 0),
                                      end: Offset.zero,
                                    ).animate(curved),
                                    child: child,
                                  ),
                                );
                              },
                        ),
                      ),
                    ),
                    0.42 + (index * 0.12),
                    0.82 + (index * 0.06),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Specialty {
  const _Specialty(this.name, this.count, this.icon, this.background);
  final String name;
  final String count;
  final IconData icon;
  final Color background;
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.doctor, required this.onTap});

  final DoctorProfile doctor;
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
                child: DoctorAvatar(
                  name: doctor.name,
                  accent: doctor.accent,
                  image: doctor.imageAsset,
                  width: 96,
                  height: 108,
                ),
              ),
              const SizedBox(width: 14),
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
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${doctor.specialty} • ${doctor.clinic}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff697386),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.location_solid,
                          color: Color(0xff6D7E98),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          doctor.location,
                          style: const TextStyle(
                            color: Color(0xff697386),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: Color(0xff3568D4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
