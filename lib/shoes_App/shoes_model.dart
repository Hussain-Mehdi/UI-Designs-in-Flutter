import 'package:flutter/material.dart';

import 'shoes_style.dart';

enum ShoeCategory {
  athletic('Athletic'),
  casual('Casual'),
  running('Running'),
  sneakers('Sneakers');

  const ShoeCategory(this.label);
  final String label;
}

class Shoe {
  const Shoe({
    required this.id,
    required this.name,
    required this.tagline,
    required this.price,
    required this.asset,
    required this.categories,
    required this.title,
    required this.description,
    this.matrix,
  });

  final String id;
  final String name;
  final String tagline;
  final double price;
  final String asset;
  final Set<ShoeCategory> categories;

  /// Long product title shown in capitals on the detail page.
  final String title;
  final String description;

  /// Optional colorway recolor of the base photo.
  final List<double>? matrix;
}

const String _img = 'images/shoesapp';

final List<Shoe> shoes = [
  const Shoe(
    id: 'pulse',
    name: 'Pulse',
    tagline: 'Find your wings with off-road run',
    price: 125,
    asset: '$_img/pulse.png',
    categories: {ShoeCategory.athletic, ShoeCategory.running},
    title: 'PULSE RUN 2 OCEAN BLUE EMBER MEN RUNNING SHOES PR-2417',
    description:
        'A cushioned daily trainer with a flex-grooved sole that bends with '
        'every stride. Breathable mesh keeps long summer miles cool and the '
        'caged midfoot locks you in without pressure points.',
  ),
  const Shoe(
    id: 'cosmic',
    name: 'Cosmic',
    tagline: 'Explosive first step on hardwood',
    price: 185,
    asset: '$_img/flight.png',
    categories: {ShoeCategory.athletic, ShoeCategory.sneakers},
    title: 'COSMIC FLIGHT 31 EMBER ONYX MEN BASKETBALL SHOES CF-3105',
    description:
        'Built for quick first steps. A woven upper wraps the foot like a '
        'sock, a full-length plate snaps you out of cuts, and the herringbone '
        'outsole grips clean on any court.',
  ),
  const Shoe(
    id: 'summit',
    name: 'Summit',
    tagline: 'Clean leather from court to city',
    price: 120,
    asset: '$_img/court.png',
    categories: {ShoeCategory.casual, ShoeCategory.sneakers},
    title: 'SUMMIT COURT HI CHALK WHITE MEN LIFESTYLE SHOES SC-1120',
    description:
        'A high-top in full-grain leather with a sculpted heel cage. Padded '
        'at the collar, cupsoled for all-day wear and clean enough for '
        'anything on the weekend calendar.',
  ),
  const Shoe(
    id: 'drift',
    name: 'Drift',
    tagline: 'Soft knit that moves with you',
    price: 160,
    asset: '$_img/knit.png',
    categories: {ShoeCategory.casual, ShoeCategory.sneakers},
    title: 'DRIFT KNIT MID STATIC GREY MEN LIFESTYLE SHOES DK-0960',
    description:
        'A heathered knit sock bonded to a molded heel shell. Light, warm and '
        'stretchy, with a foam midsole that soaks up city sidewalks.',
  ),
  Shoe(
    id: 'nova',
    name: 'Nova',
    tagline: 'Tempo days, lighter feet',
    price: 135,
    asset: '$_img/pulse.png',
    categories: {ShoeCategory.running, ShoeCategory.athletic},
    matrix: hueMatrix(62),
    title: 'NOVA RUN 2 GRAPE LIME MEN RUNNING SHOES NR-2462',
    description:
        'The same flexible platform tuned for faster days, with a firmer '
        'forefoot and a bright grape upper that is easy to spot at dawn.',
  ),
  Shoe(
    id: 'blaze',
    name: 'Blaze',
    tagline: 'Race-day pop for the last mile',
    price: 140,
    asset: '$_img/pulse.png',
    categories: {ShoeCategory.running},
    matrix: hueMatrix(160),
    title: 'BLAZE RUN 2 CRIMSON AQUA MEN RUNNING SHOES BR-2416',
    description:
        'A lighter build of our everyday trainer with a snappier rocker for '
        'race pace and a crimson upper finished with aqua laces.',
  ),
  Shoe(
    id: 'harbor',
    name: 'Harbor',
    tagline: 'Royal blue court classic',
    price: 175,
    asset: '$_img/flight.png',
    categories: {ShoeCategory.sneakers, ShoeCategory.athletic},
    matrix: hueMatrix(218),
    title: 'HARBOR FLIGHT 31 ROYAL ONYX MEN BASKETBALL SHOES HF-3118',
    description:
        'Our woven court shoe in a royal colorway, with the same plate, '
        'lockdown and grippy outsole for pickup games and league nights.',
  ),
  Shoe(
    id: 'dune',
    name: 'Dune',
    tagline: 'Warm sand tones for every day',
    price: 165,
    asset: '$_img/knit.png',
    categories: {ShoeCategory.casual},
    matrix: tintMatrix(const Color(0xFFF0DDB8)),
    title: 'DUNE KNIT MID SAND MEN LIFESTYLE SHOES DK-0965',
    description:
        'The knit mid in a soft sand colorway. Pull-on easy, cushioned '
        'underfoot and neutral enough to pair with anything.',
  ),
];

Shoe shoeById(String id) => shoes.firstWhere((s) => s.id == id);

List<Shoe> shoesIn(ShoeCategory c) => [
  for (final s in shoes)
    if (s.categories.contains(c)) s,
];

/// The product photo, recolored for its colorway.
class ShoePhoto extends StatelessWidget {
  const ShoePhoto({super.key, required this.shoe, this.width, this.height});

  final Shoe shoe;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      shoe.asset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
    final m = shoe.matrix;
    return m == null
        ? img
        : ColorFiltered(colorFilter: ColorFilter.matrix(m), child: img);
  }
}

class CartLine {
  const CartLine({required this.shoeId, this.qty = 1});

  final String shoeId;
  final int qty;

  Shoe get shoe => shoeById(shoeId);
  double get total => shoe.price * qty;
}

class ShoeStore {
  const ShoeStore._();

  static final ValueNotifier<List<CartLine>> cart = ValueNotifier(const []);
  static final ValueNotifier<Set<String>> liked = ValueNotifier(const {});

  static int get count => cart.value.fold(0, (s, l) => s + l.qty);
  static double get total => cart.value.fold(0.0, (s, l) => s + l.total);

  static void add(String id) {
    final list = cart.value;
    final i = list.indexWhere((l) => l.shoeId == id);
    cart.value = i < 0
        ? [...list, CartLine(shoeId: id)]
        : [
            for (final l in list)
              l.shoeId == id ? CartLine(shoeId: id, qty: l.qty + 1) : l,
          ];
  }

  static void setQty(String id, int qty) {
    cart.value = [
      for (final l in cart.value)
        if (l.shoeId != id) l else if (qty > 0) CartLine(shoeId: id, qty: qty),
    ];
  }

  static void toggleLike(String id) {
    final s = {...liked.value};
    if (!s.remove(id)) s.add(id);
    liked.value = s;
  }

  static void clear() => cart.value = const [];

  static void reset() {
    cart.value = const [];
    liked.value = const {};
  }
}
