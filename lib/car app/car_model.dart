import 'package:flutter/material.dart';

/// Fictional brand used across the showcase.
const String carBrand = 'HALVOR';

enum CarCategory {
  all('All', Icons.apps_rounded),
  electric('Electric', Icons.bolt_rounded),
  suv('SUV', Icons.terrain_rounded),
  performance('Performance', Icons.speed_rounded);

  const CarCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// A trim level; picking one re-prices the car and nudges its stats.
class CarTrim {
  const CarTrim(this.name, this.extra, this.note);

  final String name;
  final int extra;
  final String note;
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.kind,
    required this.tagline,
    required this.about,
    required this.categories,
    required this.price,
    required this.year,
    required this.horsepower,
    required this.zeroToSixty,
    required this.topSpeed,
    required this.range,
    required this.rangeUnit,
    required this.seats,
    required this.drivetrain,
    required this.tint,
    required this.features,
    required this.image,
  });

  final String id;
  final String name;
  final String kind;
  final String tagline;
  final String about;
  final Set<CarCategory> categories;
  final int price;
  final int year;
  final int horsepower;
  final double zeroToSixty;
  final int topSpeed;
  final int range;

  /// "mi" for electric range, "mpg" for combustion and hybrids.
  final String rangeUnit;
  final int seats;
  final String drivetrain;
  final Color tint;
  final List<String> features;

  /// Studio side-profile photo (car facing left).
  final String image;

  String get fullName => '$carBrand ${name.toUpperCase()}';

  bool matches(CarCategory c) => c == CarCategory.all || categories.contains(c);

  static const List<CarTrim> trims = [
    CarTrim('Core', 0, 'Everything you need'),
    CarTrim('Sport', 4800, 'Adaptive suspension · 21" wheels'),
    CarTrim('Signature', 9600, 'Nappa leather · Studio audio'),
  ];
}

const String _img = 'images/carapp';

const List<Vehicle> lineup = [
  Vehicle(
    id: 'summit',
    name: 'Summit EV',
    kind: 'Electric adventure SUV',
    tagline: 'Silent power, anywhere.',
    about:
        'Quad-motor torque vectoring, 14 inches of adjustable clearance and a '
        'range that outlasts the trail. Built for weekends that start where '
        'the pavement ends.',
    categories: {CarCategory.electric, CarCategory.suv},
    price: 79500,
    year: 2026,
    horsepower: 835,
    zeroToSixty: 3.0,
    topSpeed: 125,
    range: 352,
    rangeUnit: 'mi',
    seats: 7,
    drivetrain: 'Quad-motor AWD',
    tint: Color(0xFF4F6B3A),
    features: ['Air suspension', 'Gear tunnel', 'Camp mode', '360° cameras'],
    image: '$_img/car5.png',
  ),
  Vehicle(
    id: 'strada',
    name: 'Strada',
    kind: 'Sport crossover',
    tagline: 'A sports car that took the long way.',
    about:
        'Rear-biased all-wheel drive, a twin-turbo four and steering so quick '
        'it feels telepathic. The Strada turns the school run into the best '
        'drive of the day.',
    categories: {CarCategory.performance, CarCategory.suv},
    price: 49900,
    year: 2026,
    horsepower: 280,
    zeroToSixty: 5.4,
    topSpeed: 144,
    range: 26,
    rangeUnit: 'mpg',
    seats: 5,
    drivetrain: 'Q4 AWD',
    tint: Color(0xFFC0182B),
    features: ['Carbon paddles', 'Launch control', 'Big brake kit'],
    image: '$_img/car3.png',
  ),
  Vehicle(
    id: 'terra',
    name: 'Terra',
    kind: 'Luxury midsize SUV',
    tagline: 'Quiet confidence, every mile.',
    about:
        'Hand-finished open-pore wood, four-zone climate and a cabin so quiet '
        'you will hear the stitching. The Terra is the grand tourer of SUVs.',
    categories: {CarCategory.suv},
    price: 58400,
    year: 2026,
    horsepower: 335,
    zeroToSixty: 5.8,
    topSpeed: 135,
    range: 24,
    rangeUnit: 'mpg',
    seats: 5,
    drivetrain: 'Full-time AWD',
    tint: Color(0xFF6B4A33),
    features: ['Panoramic roof', 'Massage seats', 'Night vision'],
    image: '$_img/car2.png',
  ),
  Vehicle(
    id: 'atlas',
    name: 'Atlas',
    kind: 'Three-row SUV',
    tagline: 'Room for the whole story.',
    about:
        'Seven seats, a locking rear differential and towing for 7,700 lb. '
        'The Atlas carries the team on Saturday and the boat on Sunday.',
    categories: {CarCategory.suv},
    price: 44700,
    year: 2026,
    horsepower: 275,
    zeroToSixty: 7.2,
    topSpeed: 118,
    range: 22,
    rangeUnit: 'mpg',
    seats: 7,
    drivetrain: '4x4 · Low range',
    tint: Color(0xFF5B6068),
    features: ['Trail control', 'Tow assist', 'Third-row vents'],
    image: '$_img/car4.png',
  ),
  Vehicle(
    id: 'crest',
    name: 'Crest',
    kind: 'Compact hybrid SUV',
    tagline: 'Small footprint, big days out.',
    about:
        'A self-charging hybrid that sips fuel in the city and still has room '
        'for two bikes. Easy to park, easy to love.',
    categories: {CarCategory.suv, CarCategory.electric},
    price: 31900,
    year: 2026,
    horsepower: 201,
    zeroToSixty: 7.9,
    topSpeed: 124,
    range: 41,
    rangeUnit: 'mpg',
    seats: 5,
    drivetrain: 'Hybrid AWD',
    tint: Color(0xFF7D8796),
    features: ['Hybrid drive', 'Roof rails', 'Phone mirroring'],
    image: '$_img/car1.png',
  ),
];

Vehicle vehicleById(String id) => lineup.firstWhere((v) => v.id == id);

/// The car on the home screen's spotlight card for each category.
Vehicle spotlightFor(CarCategory c) => vehicleById(switch (c) {
  CarCategory.all || CarCategory.performance => 'strada',
  CarCategory.electric => 'summit',
  CarCategory.suv => 'terra',
});

class TestDrive {
  const TestDrive({
    required this.vehicle,
    required this.date,
    required this.time,
    required this.showroom,
    required this.code,
  });

  final Vehicle vehicle;
  final DateTime date;
  final String time;
  final String showroom;
  final String code;
}

class CarStore {
  const CarStore._();

  static const String driverName = 'Ryan Brooks';

  static const List<String> showrooms = [
    'Halvor Studio · Austin, TX',
    'Halvor Studio · Scottsdale, AZ',
    'Halvor Studio · Denver, CO',
  ];

  static const List<String> times = [
    '9:00 AM',
    '10:30 AM',
    '12:00 PM',
    '1:30 PM',
    '3:00 PM',
    '4:30 PM',
  ];

  static final ValueNotifier<Set<String>> garage = ValueNotifier({'summit'});
  static final ValueNotifier<List<TestDrive>> drives = ValueNotifier(const []);

  static void toggleGarage(String id) {
    final next = {...garage.value};
    if (!next.remove(id)) next.add(id);
    garage.value = next;
  }

  static TestDrive book({
    required Vehicle vehicle,
    required DateTime date,
    required String time,
    required String showroom,
  }) {
    final n = drives.value.length + 1;
    final drive = TestDrive(
      vehicle: vehicle,
      date: date,
      time: time,
      showroom: showroom,
      code: 'HLV-${(3100 + n * 211 + vehicle.price ~/ 100) % 10000}',
    );
    drives.value = [...drives.value, drive];
    return drive;
  }

  static void reset() {
    garage.value = {'summit'};
    drives.value = const [];
  }
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String monthShort(DateTime d) => _months[d.month - 1];
String weekdayShort(DateTime d) => _weekdays[d.weekday - 1];
String formatDriveDate(DateTime d) =>
    '${weekdayShort(d)}, ${monthShort(d)} ${d.day}';
