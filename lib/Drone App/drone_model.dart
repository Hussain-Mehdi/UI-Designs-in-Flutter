import 'package:flutter/widgets.dart';

/// Store brand shown in the header.
const String droneStoreBrand = 'Skyvane';

/// Product lines shown as tabs on the dashboard.
const List<String> droneCategories = [
  'Cinema',
  'Compact',
  'Industrial',
  'Delivery',
];

/// The physical part behind each spec tile.
enum DronePart {
  battery,
  gimbal,
  sensor,
  antenna;

  String get title => switch (this) {
    battery => 'Intelligent Battery',
    gimbal => '3-Axis Gimbal',
    sensor => 'Imaging Sensor',
    antenna => 'Transmission Antennas',
  };

  String get shortName => switch (this) {
    battery => 'Battery',
    gimbal => 'Gimbal',
    sensor => 'Sensor',
    antenna => 'Antennas',
  };

  /// Label of the matching spec tile.
  String get specLabel => switch (this) {
    battery => 'Flight Time',
    gimbal => 'Video Quality',
    sensor => 'Image Sensor',
    antenna => 'Range',
  };

  String get icon => switch (this) {
    battery => './images/droneimages/flighttime.png',
    gimbal => './images/droneimages/video.png',
    sensor => './images/droneimages/imagequality.png',
    antenna => './images/droneimages/signal.png',
  };

  /// How far the inspector zooms in on this part.
  double get zoom => switch (this) {
    battery => 2.1,
    gimbal => 2.5,
    sensor => 3.0,
    antenna => 2.4,
  };

  String specValue(DroneModel d) => switch (this) {
    battery => '${d.flightMinutes} min',
    gimbal => d.videoQuality,
    sensor => d.imageSensor,
    antenna => d.rangeLabel,
  };

  String describe(DroneModel d) => switch (this) {
    battery =>
      'High-density cells and smart power management keep ${d.name} in the '
          'air for up to ${d.flightMinutes} minutes, and it warns you to head '
          'home before power runs low.',
    gimbal =>
      'A motorized three-axis gimbal cancels vibration and wind, so every '
          '${d.videoQuality} clip stays steady and cinematic.',
    sensor =>
      'The ${d.imageSensor} sensor captures detailed stills with wide dynamic '
          'range, from bright skies to deep shadows.',
    antenna =>
      'Dual-band antennas hold a stable live HD feed and control link up to '
          '${d.rangeLabel} away.',
  };
}

/// A propeller hub in a product render, in fractions of the image size.
class DroneRotor {
  const DroneRotor(this.x, this.y, this.radius, [this.tiltDegrees = 0]);

  final double x;
  final double y;

  /// Blade radius as a fraction of the image width.
  final double radius;

  /// Rotation of the rotor plane on screen.
  final double tiltDegrees;
}

class DroneModel {
  const DroneModel({
    required this.name,
    required this.category,
    required this.version,
    required this.description,
    required this.image,
    required this.price,
    required this.flightMinutes,
    required this.videoQuality,
    required this.imageSensor,
    required this.rangeKm,
    required this.imageSize,
    required this.parts,
    required this.rotors,
    this.rotorFlatness = 0.2,
  });

  final String name;
  final String category;
  final String version;
  final String description;
  final String image;
  final int price;
  final int flightMinutes;
  final String videoQuality;
  final String imageSensor;
  final double rangeKm;

  /// Pixel size of [image]; parts are positioned as fractions of it.
  final Size imageSize;

  /// Where each part sits in [image], as fractions of its width/height.
  final Map<DronePart, Offset> parts;

  /// Propeller hubs that get spinning discs while the drone is flying.
  final List<DroneRotor> rotors;

  /// How squashed the rotor discs look from this camera angle (0–1).
  final double rotorFlatness;

  String get priceLabel {
    final digits = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '\$$buffer';
  }

  String get rangeLabel =>
      '${rangeKm == rangeKm.roundToDouble() ? rangeKm.toInt() : rangeKm} km';
}

/// Items in the cart, shared by the dashboard and detail screens.
final ValueNotifier<int> droneCartCount = ValueNotifier<int>(0);

const List<DroneModel> droneList = [
  DroneModel(
    name: 'Vantage X2',
    category: 'Cinema',
    version: '2.01',
    description:
        'Vantage X2 is built for aerial cinematography. A three-axis gimbal '
        'and a Super 35 sensor keep every pass smooth and sharp, while '
        'retractable arms give the camera a clear 360° view. Dual-operator '
        'control lets a pilot fly while a camera operator frames the shot.',
    image: './images/droneimages/drone1.png',
    price: 3299,
    flightMinutes: 28,
    videoQuality: '6K 60fps',
    imageSensor: '45MP',
    rangeKm: 12,
    imageSize: Size(1185, 745),
    parts: {
      DronePart.battery: Offset(0.5, 0.22),
      DronePart.gimbal: Offset(0.43, 0.55),
      DronePart.sensor: Offset(0.43, 0.72),
      DronePart.antenna: Offset(0.69, 0.5),
    },
    rotors: [
      DroneRotor(0.09, 0.12, 0.1),
      DroneRotor(0.34, 0.05, 0.18, -3),
      DroneRotor(0.84, 0.07, 0.14, 5),
      DroneRotor(0.71, 0.17, 0.23, 1),
    ],
    rotorFlatness: 0.14,
  ),
  DroneModel(
    name: 'Arc Air',
    category: 'Compact',
    version: '3.34',
    description:
        'Arc Air folds down to the size of a phone and weighs under 430 g, so '
        'it goes wherever you do. Smart return-to-home, obstacle sensing on '
        'three sides and one-tap quick shots make it easy to capture '
        'polished clips on your first flight.',
    image: './images/droneimages/drone2.png',
    price: 799,
    flightMinutes: 34,
    videoQuality: '4K 60fps',
    imageSensor: '12MP',
    rangeKm: 8,
    imageSize: Size(1896, 1032),
    parts: {
      DronePart.battery: Offset(0.42, 0.33),
      DronePart.gimbal: Offset(0.33, 0.65),
      DronePart.sensor: Offset(0.31, 0.72),
      DronePart.antenna: Offset(0.64, 0.82),
    },
    rotors: [
      DroneRotor(0.37, 0.09, 0.21, -6),
      DroneRotor(0.86, 0.17, 0.13, 5),
      DroneRotor(0.03, 0.38, 0.08),
      DroneRotor(0.61, 0.5, 0.22, -8),
    ],
  ),
  DroneModel(
    name: 'Arc Pro 2',
    category: 'Compact',
    version: '1.21',
    description:
        'Arc Pro 2 pairs a 1-inch sensor with an adjustable aperture for '
        'professional stills and 10-bit video. Its foldable frame fits in a '
        'small bag, and omnidirectional sensing keeps it safe in tight '
        'spaces and windy conditions.',
    image: './images/droneimages/drone3.png',
    price: 1499,
    flightMinutes: 31,
    videoQuality: '5.1K 50fps',
    imageSensor: '20MP',
    rangeKm: 10,
    imageSize: Size(1000, 540),
    parts: {
      DronePart.battery: Offset(0.55, 0.3),
      DronePart.gimbal: Offset(0.42, 0.5),
      DronePart.sensor: Offset(0.41, 0.57),
      DronePart.antenna: Offset(0.1, 0.55),
    },
    rotors: [
      DroneRotor(0.37, 0.16, 0.2, -6),
      DroneRotor(0.09, 0.24, 0.08),
      DroneRotor(0.87, 0.31, 0.09),
      DroneRotor(0.74, 0.45, 0.15, -4),
    ],
  ),
  DroneModel(
    name: 'Titan Agro',
    category: 'Industrial',
    version: '5.0',
    description:
        'Titan Agro maps and treats crops in a single flight. A multispectral '
        'camera spots stressed plants, and the precision spray module covers '
        'up to 20 acres an hour. RTK positioning keeps every pass accurate to '
        'within a few centimeters.',
    image: './images/droneimages/drone4.png',
    price: 5899,
    flightMinutes: 24,
    videoQuality: '4K 30fps',
    imageSensor: '20MP',
    rangeKm: 7,
    imageSize: Size(924, 563),
    parts: {
      DronePart.battery: Offset(0.4, 0.36),
      DronePart.gimbal: Offset(0.4, 0.56),
      DronePart.sensor: Offset(0.36, 0.68),
      DronePart.antenna: Offset(0.36, 0.2),
    },
    rotors: [
      DroneRotor(0.3, 0.21, 0.15, -5),
      DroneRotor(0.75, 0.27, 0.19, 12),
      DroneRotor(0.72, 0.66, 0.3, -5),
      DroneRotor(0.04, 0.36, 0.07),
    ],
    rotorFlatness: 0.28,
  ),
  DroneModel(
    name: 'Raptor FPV',
    category: 'Compact',
    version: '1.8',
    description:
        'Raptor FPV is a lightweight racer tuned for speed. A carbon frame and '
        'low-latency digital video put you in the cockpit, with manual, sport '
        'and cinematic flight modes for every kind of flight.',
    image: './images/droneimages/drone5.png',
    price: 649,
    flightMinutes: 18,
    videoQuality: '4K 120fps',
    imageSensor: '12MP',
    rangeKm: 6,
    imageSize: Size(668, 422),
    parts: {
      DronePart.battery: Offset(0.56, 0.62),
      DronePart.gimbal: Offset(0.38, 0.66),
      DronePart.sensor: Offset(0.42, 0.7),
      DronePart.antenna: Offset(0.46, 0.3),
    },
    rotors: [
      DroneRotor(0.47, 0.24, 0.27, 24),
      DroneRotor(0.09, 0.18, 0.09, 20),
      DroneRotor(0.55, 0.67, 0.27, 24),
    ],
    rotorFlatness: 0.3,
  ),
  DroneModel(
    name: 'Nimbus 4',
    category: 'Cinema',
    version: '4.0',
    description:
        'Nimbus 4 brings a mechanical shutter and a 1-inch sensor to a '
        'classic quadcopter frame. Forward and rear vision sensors, intelligent '
        'tracking and a stabilized gimbal make it a reliable partner for '
        'creators and survey teams alike.',
    image: './images/droneimages/drone6.png',
    price: 1599,
    flightMinutes: 30,
    videoQuality: '4K 60fps',
    imageSensor: '20MP',
    rangeKm: 7,
    imageSize: Size(660, 370),
    parts: {
      DronePart.battery: Offset(0.45, 0.27),
      DronePart.gimbal: Offset(0.53, 0.62),
      DronePart.sensor: Offset(0.62, 0.75),
      DronePart.antenna: Offset(0.3, 0.7),
    },
    rotors: [
      DroneRotor(0.15, 0.17, 0.11),
      DroneRotor(0.36, 0.04, 0.12),
      DroneRotor(0.93, 0.15, 0.07),
    ],
  ),
  DroneModel(
    name: 'Sentinel M2',
    category: 'Industrial',
    version: '2.6',
    description:
        'Sentinel M2 is a weather-sealed workhorse for inspection and public '
        'safety. Dual batteries, a downward and upward gimbal mount and IP43 '
        'protection keep it flying through rain, dust and long missions.',
    image: './images/droneimages/drone7.png',
    price: 6499,
    flightMinutes: 38,
    videoQuality: '4K 30fps',
    imageSensor: '24MP',
    rangeKm: 8,
    imageSize: Size(1168, 642),
    parts: {
      DronePart.battery: Offset(0.52, 0.55),
      DronePart.gimbal: Offset(0.39, 0.45),
      DronePart.sensor: Offset(0.35, 0.43),
      DronePart.antenna: Offset(0.88, 0.4),
    },
    rotors: [
      DroneRotor(0.11, 0.12, 0.07),
      DroneRotor(0.37, 0.18, 0.2, -3),
      DroneRotor(0.66, 0.06, 0.22, 8),
      DroneRotor(0.88, 0.15, 0.13, -4),
    ],
    rotorFlatness: 0.15,
  ),
  DroneModel(
    name: 'Swift VTOL',
    category: 'Delivery',
    version: '1.4',
    description:
        'Swift VTOL takes off like a quadcopter and cruises like a plane. That '
        'hybrid design gives it the range for long-distance deliveries and '
        'corridor mapping without needing a runway.',
    image: './images/droneimages/drone8.png',
    price: 8999,
    flightMinutes: 90,
    videoQuality: '4K 30fps',
    imageSensor: '24MP',
    rangeKm: 30,
    imageSize: Size(3000, 1961),
    parts: {
      DronePart.battery: Offset(0.45, 0.58),
      DronePart.gimbal: Offset(0.54, 0.64),
      DronePart.sensor: Offset(0.56, 0.64),
      DronePart.antenna: Offset(0.37, 0.55),
    },
    rotors: [
      DroneRotor(0.19, 0.46, 0.16, -6),
      DroneRotor(0.55, 0.42, 0.16, -2),
      DroneRotor(0.8, 0.5, 0.21, 2),
      DroneRotor(0.36, 0.56, 0.07),
    ],
    rotorFlatness: 0.18,
  ),
  DroneModel(
    name: 'Cargo Octo',
    category: 'Delivery',
    version: '3.2',
    description:
        'Cargo Octo carries parcels up to 5 kg on eight redundant rotors, so '
        'it keeps flying even if a motor fails. GPS guidance and obstacle '
        'avoidance land every package on the drop point.',
    image: './images/droneimages/drone9.png',
    price: 7499,
    flightMinutes: 26,
    videoQuality: '1080p 60fps',
    imageSensor: '12MP',
    rangeKm: 15,
    imageSize: Size(1500, 1125),
    parts: {
      DronePart.battery: Offset(0.5, 0.5),
      DronePart.gimbal: Offset(0.43, 0.62),
      DronePart.sensor: Offset(0.43, 0.64),
      DronePart.antenna: Offset(0.52, 0.4),
    },
    rotors: [
      DroneRotor(0.31, 0.22, 0.09),
      DroneRotor(0.65, 0.17, 0.09),
      DroneRotor(0.88, 0.37, 0.09),
      DroneRotor(0.85, 0.58, 0.08),
      DroneRotor(0.66, 0.7, 0.07),
      DroneRotor(0.25, 0.62, 0.08),
      DroneRotor(0.15, 0.43, 0.09),
    ],
    rotorFlatness: 0.35,
  ),
  DroneModel(
    name: 'Halo H6',
    category: 'Cinema',
    version: '6.1',
    description:
        'Halo H6 is a six-rotor camera drone with retractable landing gear and '
        'a 360° gimbal. The extra rotors add stability in wind and let it land '
        'safely on five, so your footage keeps rolling.',
    image: './images/droneimages/drone10.png',
    price: 1899,
    flightMinutes: 25,
    videoQuality: '4K 60fps',
    imageSensor: '20MP',
    rangeKm: 1.6,
    imageSize: Size(6541, 4578),
    parts: {
      DronePart.battery: Offset(0.5, 0.36),
      DronePart.gimbal: Offset(0.5, 0.56),
      DronePart.sensor: Offset(0.51, 0.7),
      DronePart.antenna: Offset(0.31, 0.75),
    },
    rotors: [
      DroneRotor(0.28, 0.23, 0.18, -8),
      DroneRotor(0.73, 0.23, 0.18, 8),
      DroneRotor(0.24, 0.39, 0.18, 6),
      DroneRotor(0.78, 0.38, 0.18, -6),
    ],
  ),
];
