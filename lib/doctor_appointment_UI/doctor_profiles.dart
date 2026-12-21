import 'package:flutter/material.dart';

@immutable
class DoctorProfile {
  const DoctorProfile({
    required this.name,
    required this.specialty,
    required this.clinic,
    required this.location,
    required this.focus,
    required this.sourceUrl,
    required this.imageAsset,
    required this.accent,
  });

  final String name;
  final String specialty;
  final String clinic;
  final String location;
  final String focus;
  final String sourceUrl;
  final String imageAsset;
  final Color accent;
}

const doctorProfiles = <DoctorProfile>[
  DoctorProfile(
    name: 'Dr. Omar F. Abou Ezzeddine',
    specialty: 'Cardiologist',
    clinic: 'Mayo Clinic',
    location: 'Rochester, MN',
    focus: 'Heart failure and cardiac sarcoidosis',
    sourceUrl: 'https://www.mayoclinic.org/biographies/abou-ezzeddine-omar-f-m-d-m-s/bio-20313642',
    imageAsset: 'assets/doctor_profiles/omar_abou_ezzeddine.png',
    accent: Color(0xff3568D4),
  ),
  DoctorProfile(
    name: 'Dr. Sara K. Rostanski',
    specialty: 'Vascular Neurologist',
    clinic: 'NYC Health + Hospitals/Bellevue',
    location: 'New York, NY',
    focus: 'Stroke and neurovascular care',
    sourceUrl:
        'https://www.nychealthandhospitals.org/doctors/rostanski-sara-kate/',
    imageAsset: 'assets/doctor_profiles/sara_rostanski.png',
    accent: Color(0xff8066D8),
  ),
  DoctorProfile(
    name: 'Dr. Sarah M. Norman',
    specialty: 'Pediatrician',
    clinic: 'Mayo Clinic',
    location: 'Rochester, MN',
    focus: 'Newborn care and preventive counseling',
    sourceUrl: 'https://www.mayoclinic.org/biographies/norman-sarah-m-m-d/bio-20583793',
    imageAsset: 'assets/doctor_profiles/sarah_norman.png',
    accent: Color(0xff25A98A),
  ),
  DoctorProfile(
    name: 'Dr. Megan M. Dulohery Scrodin',
    specialty: 'Pulmonologist',
    clinic: 'Mayo Clinic',
    location: 'Rochester, MN',
    focus: 'COPD and asthma',
    sourceUrl: 'https://www.mayoclinic.org/biographies/dulohery-scrodin-megan-m-m-d/bio-20146827',
    imageAsset: 'assets/doctor_profiles/megan_dulohery_scrodin.png',
    accent: Color(0xff4299D1),
  ),
  DoctorProfile(
    name: 'Aia H. Shalan, DDS',
    specialty: 'Dentist',
    clinic: 'Park Slope Family Health Center at NYU Langone',
    location: 'Brooklyn, NY',
    focus: 'Family and general dentistry',
    sourceUrl: 'https://nyulangone.org/doctors/1215560271/aia-h-shalan',
    imageAsset: 'assets/doctor_profiles/aia_shalan.png',
    accent: Color(0xffE69A4F),
  ),
];

class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar({
    super.key,
    required this.name,
    required this.accent,
    required this.width,
    required this.height,
    this.image,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  final String name;
  final Color accent;
  final double width;
  final double height;
  final String? image;
  final BorderRadius borderRadius;

  String get _initials {
    final words = name
        .replaceFirst(RegExp(r'^Dr\.\s*'), '')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    return words.map((word) => word[0]).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = image;
    return ClipRRect(
      borderRadius: borderRadius,
      child: imagePath != null && imagePath.isNotEmpty
          ? Image.asset(
              imagePath,
              width: width,
              height: height,
              fit: BoxFit.contain,
            )
          : Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accent.withValues(alpha: 0.12),
                    accent.withValues(alpha: 0.28),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -width * 0.18,
                    right: -width * 0.16,
                    child: Container(
                      width: width * 0.72,
                      height: width * 0.72,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.28),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      _initials,
                      style: TextStyle(
                        color: accent,
                        fontSize: width * 0.28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
