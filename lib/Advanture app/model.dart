import 'package:flutter/material.dart';

const String trailBrand = 'Trailbound';

/// Activity filters, each drawn with one of the line icons in the
/// adventure asset folder.
enum TrailActivity {
  all('All', 'images/adventure/hill.png'),
  hiking('Hiking', 'images/adventure/mountain.png'),
  zipline('Zipline', 'images/adventure/fear.png'),
  offRoad('Off-road', 'images/adventure/offroad.png'),
  lakeside('Lakeside', 'images/adventure/beach.png'),
  desert('Desert', 'images/adventure/desert.png');

  const TrailActivity(this.label, this.icon);

  final String label;
  final String icon;
}

enum TrailLevel {
  easy('Easy', Color(0xFF3FA57E)),
  moderate('Moderate', Color(0xFFE0A030)),
  hard('Hard', Color(0xFFE5703F)),
  expert('Expert', Color(0xFFD1495B));

  const TrailLevel(this.label, this.color);

  final String label;
  final Color color;
}

class TrailHighlight {
  const TrailHighlight(this.icon, this.label);

  final IconData icon;
  final String label;
}

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.trail,
    required this.region,
    required this.park,
    required this.image,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.summitFt,
    required this.trailheadFt,
    required this.gainFt,
    required this.distanceMi,
    required this.days,
    required this.level,
    required this.activities,
    required this.about,
    required this.highlights,
    required this.profile,
    required this.tint,
    this.imageAlignment = Alignment.center,
  });

  final String id;
  final String name;
  final String trail;
  final String region;
  final String park;
  final String image;
  final int price;
  final double rating;
  final int reviews;
  final int summitFt;
  final int trailheadFt;
  final int gainFt;
  final double distanceMi;
  final int days;
  final TrailLevel level;
  final Set<TrailActivity> activities;
  final String about;
  final List<TrailHighlight> highlights;

  /// Trail elevation from trailhead to turnaround, 0 = start, 1 = high point.
  final List<double> profile;
  final Color tint;
  final Alignment imageAlignment;

  int get highPointFt => trailheadFt + gainFt;

  String get duration => days == 1 ? '1 day' : '$days days';

  bool matches(TrailActivity activity) =>
      activity == TrailActivity.all || activities.contains(activity);

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        region.toLowerCase().contains(q) ||
        trail.toLowerCase().contains(q) ||
        park.toLowerCase().contains(q);
  }
}

String formatFeet(int feet) {
  final s = feet.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

const List<Destination> destinations = [
  Destination(
    id: 'rainier',
    name: 'Mount Rainier',
    trail: 'Skyline Trail Loop',
    region: 'Washington',
    park: 'Mount Rainier National Park',
    image: 'images/adventure/mount.jpg',
    price: 189,
    rating: 4.9,
    reviews: 2184,
    summitFt: 14411,
    trailheadFt: 5420,
    gainFt: 1700,
    distanceMi: 5.5,
    days: 1,
    level: TrailLevel.moderate,
    activities: {TrailActivity.hiking, TrailActivity.lakeside},
    about:
        'Climb out of Paradise meadows on the Skyline Trail, past wildflower '
        'slopes and glacier views, to Panorama Point where the summit fills '
        'the sky. Your guide times the loop for the warm alpenglow on the '
        'way down, with a stop at Myrtle Falls.',
    highlights: [
      TrailHighlight(Icons.local_florist_outlined, 'Wildflower meadows'),
      TrailHighlight(Icons.water_drop_outlined, 'Myrtle Falls'),
      TrailHighlight(Icons.wb_twilight_outlined, 'Alpenglow return'),
      TrailHighlight(Icons.photo_camera_outlined, 'Panorama Point'),
    ],
    profile: [0, .08, .2, .34, .5, .66, .82, .95, 1, .9, .72, .5, .3, .12, .02],
    tint: Color(0xFFE9B9A2),
    imageAlignment: Alignment(0, 0.2),
  ),
  Destination(
    id: 'teton',
    name: 'Grand Teton',
    trail: 'Garnet Canyon',
    region: 'Wyoming',
    park: 'Grand Teton National Park',
    image: 'images/adventure/k2.jpg',
    price: 249,
    rating: 4.8,
    reviews: 1642,
    summitFt: 13775,
    trailheadFt: 6730,
    gainFt: 2900,
    distanceMi: 12.4,
    days: 1,
    level: TrailLevel.hard,
    activities: {TrailActivity.hiking, TrailActivity.zipline},
    about:
        'Switchback above Lupine Meadows into Garnet Canyon, where the granite '
        'walls close in and the Middle Teton glacier hangs overhead. Finish '
        'the day on the valley zipline with the whole range lit up behind you.',
    highlights: [
      TrailHighlight(Icons.landscape_outlined, 'Granite canyon'),
      TrailHighlight(Icons.ac_unit_rounded, 'Glacier views'),
      TrailHighlight(Icons.cable_rounded, 'Valley zipline'),
      TrailHighlight(Icons.pets_outlined, 'Wildlife spotting'),
    ],
    profile: [0, .1, .24, .36, .44, .58, .7, .8, .92, 1, .86, .6, .38, .16, 0],
    tint: Color(0xFFA9C4DA),
    imageAlignment: Alignment(0, -0.2),
  ),
  Destination(
    id: 'sneffels',
    name: 'Mount Sneffels',
    trail: 'Blue Lakes Trail',
    region: 'Colorado',
    park: 'Uncompahgre National Forest',
    image: 'images/adventure/Matterhorn.jpg',
    price: 219,
    rating: 4.9,
    reviews: 1187,
    summitFt: 14150,
    trailheadFt: 9350,
    gainFt: 2400,
    distanceMi: 8.6,
    days: 1,
    level: TrailLevel.moderate,
    activities: {
      TrailActivity.hiking,
      TrailActivity.lakeside,
      TrailActivity.offRoad,
    },
    about:
        'A 4x4 shuttle up Yankee Boy Basin drops you at the trailhead, then '
        'the path climbs through aspen and spruce to three glacier-blue lakes '
        'that mirror the peak on still mornings.',
    highlights: [
      TrailHighlight(Icons.directions_car_outlined, '4x4 shuttle'),
      TrailHighlight(Icons.water_outlined, 'Three alpine lakes'),
      TrailHighlight(Icons.park_outlined, 'Aspen groves'),
      TrailHighlight(Icons.photo_camera_outlined, 'Mirror reflections'),
    ],
    profile: [0, .06, .14, .3, .42, .5, .62, .78, .9, 1, .9, .64, .4, .18, .04],
    tint: Color(0xFF9CC7E6),
    imageAlignment: Alignment(0, -0.5),
  ),
  Destination(
    id: 'shasta',
    name: 'Mount Shasta',
    trail: 'Avalanche Gulch',
    region: 'California',
    park: 'Shasta-Trinity National Forest',
    image: 'images/adventure/fuji.jpg',
    price: 429,
    rating: 4.7,
    reviews: 864,
    summitFt: 14179,
    trailheadFt: 6950,
    gainFt: 7230,
    distanceMi: 11.2,
    days: 2,
    level: TrailLevel.expert,
    activities: {TrailActivity.hiking, TrailActivity.zipline},
    about:
        'A guided two-day climb with a night at Helen Lake high camp. Leave '
        'before sunrise with crampons and ice axe, step above the clouds at '
        'Red Banks, and stand on the summit as the shadow of the peak '
        'stretches across Northern California.',
    highlights: [
      TrailHighlight(Icons.nights_stay_outlined, 'High camp night'),
      TrailHighlight(Icons.cloud_outlined, 'Above the clouds'),
      TrailHighlight(Icons.hiking_rounded, 'Certified guides'),
      TrailHighlight(Icons.backpack_outlined, 'Gear included'),
    ],
    profile: [0, .12, .22, .3, .38, .44, .56, .68, .8, .9, 1, .82, .52, .24, 0],
    tint: Color(0xFFC9CDD3),
    imageAlignment: Alignment(0, -0.3),
  ),
  Destination(
    id: 'whitney',
    name: 'Mount Whitney',
    trail: 'Mount Whitney Trail',
    region: 'California',
    park: 'Inyo National Forest',
    image: 'images/adventure/nangaparbat.jpg',
    price: 359,
    rating: 4.8,
    reviews: 1975,
    summitFt: 14505,
    trailheadFt: 8360,
    gainFt: 6145,
    distanceMi: 22,
    days: 2,
    level: TrailLevel.hard,
    activities: {
      TrailActivity.hiking,
      TrailActivity.desert,
      TrailActivity.offRoad,
    },
    about:
        'Start with a sunset drive through the Alabama Hills desert, then take '
        'on the highest summit in the lower 48. Ninety-nine switchbacks lead '
        'to Trail Crest and a sea of granite spires along the Sierra crest.',
    highlights: [
      TrailHighlight(Icons.terrain_outlined, 'Highest in lower 48'),
      TrailHighlight(Icons.wb_sunny_outlined, 'Desert sunset drive'),
      TrailHighlight(Icons.route_outlined, '99 switchbacks'),
      TrailHighlight(Icons.verified_outlined, 'Permit handled'),
    ],
    profile: [
      0,
      .08,
      .16,
      .26,
      .34,
      .46,
      .58,
      .66,
      .78,
      .88,
      1,
      .8,
      .5,
      .22,
      0,
    ],
    tint: Color(0xFFE7A774),
    imageAlignment: Alignment(0, 0.1),
  ),
];

Destination destinationById(String id) =>
    destinations.firstWhere((d) => d.id == id);

class TrailBooking {
  const TrailBooking({
    required this.code,
    required this.destination,
    required this.date,
    required this.guests,
    required this.gear,
    required this.total,
  });

  final String code;
  final Destination destination;
  final DateTime date;
  final int guests;
  final bool gear;
  final int total;
}

class TrailStore {
  const TrailStore._();

  static const String travelerName = 'Ethan Cole';
  static const String travelerHome = 'Denver, CO';
  static const int gearPerGuest = 35;

  static final ValueNotifier<Set<String>> favorites = ValueNotifier({'teton'});
  static final ValueNotifier<List<TrailBooking>> bookings = ValueNotifier([]);

  /// Bottom navigation: 0 explore, 1 saved, 2 trips.
  static final ValueNotifier<int> tab = ValueNotifier(0);

  static bool isFavorite(String id) => favorites.value.contains(id);

  static void toggleFavorite(String id) {
    final next = {...favorites.value};
    if (!next.remove(id)) next.add(id);
    favorites.value = next;
  }

  static int totalFor(Destination d, int guests, bool gear) =>
      guests * (d.price + (gear ? gearPerGuest : 0));

  static TrailBooking book(
    Destination d,
    DateTime date,
    int guests,
    bool gear,
  ) {
    final code =
        'TRB-${(4800 + bookings.value.length * 137 + d.price) % 10000}';
    final booking = TrailBooking(
      code: code,
      destination: d,
      date: date,
      guests: guests,
      gear: gear,
      total: totalFor(d, guests, gear),
    );
    bookings.value = [booking, ...bookings.value];
    return booking;
  }

  static void reset() {
    favorites.value = {'teton'};
    bookings.value = [];
    tab.value = 0;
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
String formatTripDate(DateTime d) =>
    '${weekdayShort(d)}, ${monthShort(d)} ${d.day}';
