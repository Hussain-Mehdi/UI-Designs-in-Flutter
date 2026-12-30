import 'package:flutter/widgets.dart';

enum SkinType {
  normal,
  dry,
  oily,
  combination,
  sensitive;

  String get label => switch (this) {
    normal => 'Normal',
    dry => 'Dry',
    oily => 'Oily',
    combination => 'Combination',
    sensitive => 'Sensitive',
  };

  String get summary => switch (this) {
    normal =>
      'Balanced and comfortable, with few concerns. Keep it that way with '
          'gentle hydration and daily SPF.',
    dry =>
      'Your skin craves moisture and can feel tight. Look for rich creams, '
          'ceramides and hyaluronic acid.',
    oily =>
      'Your skin makes extra oil, so shine shows up fast. Lightweight gels '
          'and gentle exfoliants keep it fresh.',
    combination =>
      'An oily T-zone with drier cheeks. Balance both with light hydration '
          'and targeted care.',
    sensitive =>
      'Easily irritated by new products. Choose calming, fragrance-free '
          'formulas with soothing botanicals.',
  };

  /// Hydration, oil balance and sensitivity for the profile's skin report.
  (double, double, double) get report => switch (this) {
    normal => (0.82, 0.46, 0.18),
    dry => (0.41, 0.22, 0.34),
    oily => (0.68, 0.86, 0.24),
    combination => (0.63, 0.67, 0.27),
    sensitive => (0.58, 0.38, 0.79),
  };
}

enum SortOrder {
  popular('Most popular'),
  rating('Top rated'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low');

  const SortOrder(this.label);
  final String label;
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.brand,
    required this.name,
    required this.category,
    required this.image,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.tint,
    required this.skinTypes,
    required this.ingredients,
    required this.description,
    required this.howToUse,
    this.sizes = const ['30 ml', '50 ml'],
    this.popularity = 0,
  });

  final String id;
  final String brand;
  final String name;
  final String category;
  final String image;

  /// Price of the first size; larger sizes scale from it.
  final double price;
  final double rating;
  final int reviews;

  /// Pastel card colour picked to sit well with the packaging.
  final Color tint;
  final Set<SkinType> skinTypes;
  final List<String> ingredients;
  final String description;
  final List<String> howToUse;
  final List<String> sizes;
  final int popularity;

  double priceFor(int sizeIndex) => price * (1 + sizeIndex * 0.55);

  /// How well this suits [type], 0–100, stable per product.
  int matchFor(SkinType type) {
    final seed = id.codeUnits.fold<int>(0, (a, b) => a + b);
    return skinTypes.contains(type) ? 88 + seed % 11 : 52 + seed % 17;
  }
}

String formatPrice(double v) => '\$${v.toStringAsFixed(2)}';

const _img = './images/beautyproductimages';

const List<ProductModel> beautyProducts = [
  ProductModel(
    id: 'nutrition',
    brand: 'Aurelle',
    name: 'Daily Skin Nutrition',
    category: 'Moisturizer',
    image: '$_img/skin1.png',
    price: 38,
    rating: 4.8,
    reviews: 2140,
    popularity: 10,
    tint: Color(0xFFFDEBDD),
    skinTypes: {SkinType.normal, SkinType.dry, SkinType.sensitive},
    ingredients: ['Squalane', 'Niacinamide', 'Oat Lipids', 'Vitamin E'],
    description:
        'A silky, fast-absorbing lotion that feeds skin with plant lipids '
        'and niacinamide. Skin feels soft, calm and glowing from morning to '
        'night, without any greasy finish.',
    howToUse: [
      'Smooth 2 pumps over clean face and neck.',
      'Press in gently with your palms.',
      'Use morning and night, before SPF in the day.',
    ],
  ),
  ProductModel(
    id: 'roller',
    brand: 'Pure Ritual',
    name: 'Micro Facial Roller',
    category: 'Tool',
    image: '$_img/skin2.png',
    price: 29,
    rating: 4.6,
    reviews: 860,
    popularity: 6,
    tint: Color(0xFFE6EEF8),
    skinTypes: {SkinType.normal, SkinType.oily, SkinType.combination},
    ingredients: ['Titanium Micro-tips', 'Ergonomic Handle'],
    sizes: ['0.25 mm', '0.5 mm'],
    description:
        'Fine titanium micro-tips help serums absorb deeper and boost '
        'radiance. Lightweight and easy to clean, it turns your evening '
        'routine into a two-minute facial.',
    howToUse: [
      'Cleanse and disinfect the roller.',
      'Roll each area 4 to 5 times in each direction.',
      'Follow with your favourite serum.',
    ],
  ),
  ProductModel(
    id: 'day-cream',
    brand: 'Velour',
    name: 'Nourishing Day Cream',
    category: 'Moisturizer',
    image: '$_img/skin3.png',
    price: 46,
    rating: 4.7,
    reviews: 1530,
    popularity: 9,
    tint: Color(0xFFEDE6F8),
    skinTypes: {SkinType.normal, SkinType.dry, SkinType.combination},
    ingredients: ['Shea Butter', 'Ceramides', 'Peptides', 'Rose Water'],
    description:
        'A rich yet breathable cream that locks in moisture for 24 hours. '
        'Ceramides strengthen the skin barrier while peptides smooth the '
        'look of fine lines.',
    howToUse: [
      'Warm a pea-sized amount between your fingertips.',
      'Massage upward over face and neck.',
      'Apply every morning after serum.',
    ],
  ),
  ProductModel(
    id: 'phyto',
    brand: 'Solène',
    name: 'Phyto Renewal Gel',
    category: 'Gel Cream',
    image: '$_img/skin5.png',
    price: 52,
    rating: 4.5,
    reviews: 740,
    popularity: 5,
    tint: Color(0xFFE3F3EC),
    skinTypes: {SkinType.normal, SkinType.oily, SkinType.combination},
    ingredients: ['Rosemary', 'Thyme Extract', 'Zinc PCA', 'Aloe'],
    description:
        'A cooling night gel with botanical extracts that rebalance oil, '
        'refine pores and wake you up to a fresher, more even complexion.',
    howToUse: [
      'Apply a thin layer in the evening.',
      'Focus on oily zones like the T-zone.',
      'Avoid the eye area.',
    ],
  ),
  ProductModel(
    id: 'pearl',
    brand: 'Lumi',
    name: 'Pearl Soft Roll-On',
    category: 'Body Care',
    image: '$_img/skin6.png',
    price: 9.5,
    rating: 4.4,
    reviews: 3210,
    popularity: 8,
    tint: Color(0xFFFCE1F0),
    skinTypes: {SkinType.normal, SkinType.sensitive},
    ingredients: ['Pearl Extract', 'Glycerin', 'Vitamin B3'],
    sizes: ['50 ml', '2 × 50 ml'],
    description:
        'Gentle 48-hour freshness with pearl extract that leaves underarm '
        'skin smooth and even. Alcohol-free and kind to sensitive skin.',
    howToUse: [
      'Apply to clean, dry skin.',
      'Let it dry for a minute before dressing.',
    ],
  ),
  ProductModel(
    id: 'hyaluronic',
    brand: 'Botanica Lab',
    name: 'Hyaluronic Serum 200',
    category: 'Serum',
    image: '$_img/skin7.png',
    price: 34,
    rating: 4.9,
    reviews: 4870,
    popularity: 12,
    tint: Color(0xFFF7EBDD),
    skinTypes: {
      SkinType.normal,
      SkinType.dry,
      SkinType.oily,
      SkinType.combination,
      SkinType.sensitive,
    },
    ingredients: ['Hyaluronic Acid', 'Panthenol', 'Green Tea', 'Aloe'],
    description:
        'Multi-weight hyaluronic acid draws moisture into every layer of the '
        'skin for an instant plump, dewy look. Our best seller, loved by '
        'every skin type.',
    howToUse: [
      'Apply 3 drops to damp skin.',
      'Pat in, then seal with moisturizer.',
      'Use morning and night.',
    ],
  ),
  ProductModel(
    id: 'night',
    brand: 'Nuvé',
    name: 'Cell Renew Night Crème',
    category: 'Night Cream',
    image: '$_img/skin8.png',
    price: 41,
    rating: 4.6,
    reviews: 1190,
    popularity: 7,
    tint: Color(0xFFF9E4EA),
    skinTypes: {SkinType.normal, SkinType.dry},
    ingredients: ['Glycolic Acid', 'Jojoba Oil', 'Chamomile', 'Retinyl'],
    description:
        'Gentle glycolic acid resurfaces while you sleep, and jojoba oil '
        'cushions skin overnight, so you wake up smoother and brighter.',
    howToUse: [
      'Use in the evening on clean skin.',
      'Start 3 nights a week, then build up.',
      'Always wear SPF the next day.',
    ],
  ),
  ProductModel(
    id: 'hand',
    brand: 'Maré',
    name: 'Mineral Hand Cream',
    category: 'Hand Care',
    image: '$_img/skin9.png',
    price: 24,
    rating: 4.7,
    reviews: 980,
    popularity: 4,
    tint: Color(0xFFE2EEF6),
    skinTypes: {SkinType.normal, SkinType.dry, SkinType.sensitive},
    ingredients: ['Sea Minerals', 'Shea Butter', 'Calendula'],
    sizes: ['50 ml', '100 ml'],
    description:
        'A sea-mineral cream that melts into dry hands, soothing and '
        'protecting without leaving them sticky.',
    howToUse: [
      'Massage into hands whenever they feel dry.',
      'Apply a thicker layer overnight.',
    ],
  ),
  ProductModel(
    id: 'refiner',
    brand: 'Noir Derm',
    name: 'Regular Refiner 21',
    category: 'Exfoliant',
    image: '$_img/skin10.png',
    price: 58,
    rating: 4.5,
    reviews: 620,
    popularity: 3,
    tint: Color(0xFFFAF3D6),
    skinTypes: {SkinType.oily, SkinType.combination},
    ingredients: ['Salicylic Acid', 'Lactic Acid', 'Willow Bark'],
    description:
        'A daily liquid exfoliant that clears pores and evens texture. '
        'Perfect for oily and combination skin that needs a reset.',
    howToUse: [
      'Sweep over face with a cotton pad.',
      'Do not rinse; follow with serum.',
      'Use once a day, preferably at night.',
    ],
  ),
  ProductModel(
    id: 'gel',
    brand: 'Atelier',
    name: 'Smoothing Clay Gel',
    category: 'Mask',
    image: '$_img/skin11.png',
    price: 22,
    rating: 4.3,
    reviews: 410,
    popularity: 2,
    tint: Color(0xFFF3ECE2),
    skinTypes: {SkinType.oily, SkinType.normal},
    ingredients: ['Kaolin Clay', 'Bamboo Charcoal', 'Tea Tree'],
    description:
        'A light gel-clay mask that soaks up excess oil and leaves skin '
        'matte, smooth and refreshed in ten minutes.',
    howToUse: [
      'Spread an even layer over clean skin.',
      'Leave on for 10 minutes.',
      'Rinse with warm water.',
    ],
  ),
];

/// One line in the bag: a product in a given size.
class BagLine {
  const BagLine(this.product, this.sizeIndex, this.quantity);

  final ProductModel product;
  final int sizeIndex;
  final int quantity;

  String get key => bagKey(product, sizeIndex);
  double get total => product.priceFor(sizeIndex) * quantity;
}

String bagKey(ProductModel p, int sizeIndex) => '${p.id}|$sizeIndex';

/// Shared bag + wishlist state for the catalog.
class BeautyStore {
  BeautyStore._();

  /// Bag lines keyed by [bagKey], value = quantity.
  static final ValueNotifier<Map<String, int>> bag = ValueNotifier({});
  static final ValueNotifier<Set<String>> wishlist = ValueNotifier({});

  /// Skin type saved on the profile (set by the quiz); drives the catalog
  /// filter, match scores and the skin report.
  static final ValueNotifier<SkinType> skin = ValueNotifier(SkinType.normal);

  static SkinType get mySkin => skin.value;

  static int get bagCount => bag.value.values.fold(0, (a, b) => a + b);

  static void add(ProductModel p, {int sizeIndex = 0, int quantity = 1}) {
    final key = bagKey(p, sizeIndex);
    final next = Map<String, int>.of(bag.value);
    next[key] = (next[key] ?? 0) + quantity;
    bag.value = next;
  }

  static void setQuantity(String key, int quantity) {
    final next = Map<String, int>.of(bag.value);
    if (quantity <= 0) {
      next.remove(key);
    } else {
      next[key] = quantity;
    }
    bag.value = next;
  }

  static List<BagLine> get lines => [
    for (final e in bag.value.entries)
      BagLine(
        beautyProducts.firstWhere((p) => p.id == e.key.split('|').first),
        int.parse(e.key.split('|').last),
        e.value,
      ),
  ];

  static double get subtotal => lines.fold(0, (sum, l) => sum + l.total);

  static bool isWished(ProductModel p) => wishlist.value.contains(p.id);

  static bool toggleWish(ProductModel p) {
    final next = Set<String>.of(wishlist.value);
    final added = next.add(p.id);
    if (!added) next.remove(p.id);
    wishlist.value = next;
    return added;
  }

  static void reset() {
    bag.value = {};
    wishlist.value = {};
    skin.value = SkinType.normal;
  }
}
