import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'money_style.dart';

/// Fictional brand used across the showcase.
const String moneyBrand = 'Kestrel';

enum SpendCategory {
  groceries('Groceries', Icons.shopping_basket_rounded, Color(0xFF3FE0A5)),
  dining('Dining', Icons.restaurant_rounded, Color(0xFFFFC25C)),
  transport('Transport', Icons.directions_transit_rounded, Color(0xFF52B6FF)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFFFF6B7D)),
  bills('Bills', Icons.receipt_long_rounded, Color(0xFF9B85FF)),
  fun('Entertainment', Icons.movie_rounded, Color(0xFFFF9F5A)),
  income('Income', Icons.south_west_rounded, Color(0xFF3FE0A5)),
  savings('Savings', Icons.savings_rounded, Color(0xFFFFC25C));

  const SpendCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Categories that count as spending in statistics.
  static const List<SpendCategory> spending = [
    groceries,
    dining,
    transport,
    shopping,
    bills,
    fun,
  ];
}

class Txn {
  const Txn({
    required this.id,
    required this.merchant,
    required this.note,
    required this.amount,
    required this.category,
    required this.daysAgo,
    required this.account,
    this.time = '9:41 AM',
  });

  final String id;
  final String merchant;
  final String note;

  /// Negative for money out.
  final double amount;
  final SpendCategory category;
  final int daysAgo;
  final String account;
  final String time;
}

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.mask,
    required this.icon,
    required this.apy,
  });

  final String id;
  final String name;
  final String mask;
  final String icon;
  final double apy;
}

const String _img = 'images/moneymanagement';

const List<Account> accounts = [
  Account(
    id: 'checking',
    name: 'Checking',
    mask: '•••• 2310',
    icon: '$_img/withdraw.png',
    apy: 0.01,
  ),
  Account(
    id: 'savings',
    name: 'High-Yield Savings',
    mask: '•••• 9046',
    icon: '$_img/jar.png',
    apy: 4.25,
  ),
];

Account accountById(String id) => accounts.firstWhere((a) => a.id == id);

/// A payment card in the wallet stack.
class WalletCard {
  const WalletCard({
    required this.id,
    required this.label,
    required this.kind,
    required this.last4,
    required this.expiry,
    required this.cvv,
    required this.colors,
    required this.accent,
    this.limit,
  });

  final String id;
  final String label;
  final String kind;
  final String last4;
  final String expiry;
  final String cvv;
  final List<Color> colors;
  final Color accent;

  /// Credit line; null for debit cards.
  final double? limit;
}

const List<WalletCard> walletCards = [
  WalletCard(
    id: 'debit',
    label: 'Everyday',
    kind: 'Debit',
    last4: '4821',
    expiry: '08/29',
    cvv: '412',
    colors: [Color(0xFF8A6BFF), Color(0xFF3E1FC4)],
    accent: MoneyPalette.violetSoft,
  ),
  WalletCard(
    id: 'credit',
    label: 'Reserve',
    kind: 'Credit',
    last4: '7730',
    expiry: '03/30',
    cvv: '908',
    colors: [Color(0xFF2B2A3A), Color(0xFF0E0D16)],
    accent: MoneyPalette.amber,
    limit: 8000,
  ),
  WalletCard(
    id: 'virtual',
    label: 'Online',
    kind: 'Virtual',
    last4: '1194',
    expiry: '11/27',
    cvv: '256',
    colors: [Color(0xFF1FB58A), Color(0xFF0B5E66)],
    accent: MoneyPalette.mint,
  ),
];

class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.icon,
    required this.target,
    required this.saved,
    required this.color,
    required this.due,
  });

  final String id;
  final String title;
  final IconData icon;
  final double target;
  final double saved;
  final Color color;
  final String due;

  double get progress => (saved / target).clamp(0.0, 1.0);
  bool get reached => saved >= target;

  Goal copyWith({double? saved}) => Goal(
    id: id,
    title: title,
    icon: icon,
    target: target,
    saved: saved ?? this.saved,
    color: color,
    due: due,
  );
}

const List<Goal> _goals = [
  Goal(
    id: 'roadtrip',
    title: 'Yellowstone road trip',
    icon: Icons.landscape_rounded,
    target: 2400,
    saved: 1650,
    color: MoneyPalette.amber,
    due: 'Jun 2027',
  ),
  Goal(
    id: 'laptop',
    title: 'New laptop',
    icon: Icons.laptop_mac_rounded,
    target: 1800,
    saved: 1720,
    color: MoneyPalette.sky,
    due: 'Feb 2027',
  ),
  Goal(
    id: 'emergency',
    title: 'Emergency fund',
    icon: Icons.health_and_safety_rounded,
    target: 10000,
    saved: 6200,
    color: MoneyPalette.mint,
    due: 'Dec 2027',
  ),
];

/// Monthly spending budgets.
const Map<SpendCategory, double> budgets = {
  SpendCategory.groceries: 600,
  SpendCategory.dining: 300,
  SpendCategory.transport: 180,
  SpendCategory.shopping: 400,
  SpendCategory.bills: 1900,
  SpendCategory.fun: 120,
};

const List<Txn> _seed = [
  Txn(
    id: 't1',
    merchant: 'Northwind Coffee',
    note: 'Oat latte · Pastry',
    amount: -8.75,
    category: SpendCategory.dining,
    daysAgo: 0,
    account: 'checking',
    time: '8:12 AM',
  ),
  Txn(
    id: 't2',
    merchant: 'Metro Transit',
    note: 'Monthly pass',
    amount: -98.00,
    category: SpendCategory.transport,
    daysAgo: 0,
    account: 'checking',
    time: '7:40 AM',
  ),
  Txn(
    id: 't3',
    merchant: 'Brightline Grocers',
    note: 'Weekly shop',
    amount: -142.36,
    category: SpendCategory.groceries,
    daysAgo: 1,
    account: 'checking',
    time: '6:05 PM',
  ),
  Txn(
    id: 't4',
    merchant: 'Cinema Nine',
    note: 'Two tickets',
    amount: -31.50,
    category: SpendCategory.fun,
    daysAgo: 1,
    account: 'checking',
    time: '8:30 PM',
  ),
  Txn(
    id: 't5',
    merchant: 'Atlas Studio',
    note: 'Payroll deposit',
    amount: 3240.00,
    category: SpendCategory.income,
    daysAgo: 2,
    account: 'checking',
    time: '6:00 AM',
  ),
  Txn(
    id: 't6',
    merchant: 'Harbor Residences',
    note: 'Monthly rent',
    amount: -1650.00,
    category: SpendCategory.bills,
    daysAgo: 3,
    account: 'checking',
    time: '9:00 AM',
  ),
  Txn(
    id: 't7',
    merchant: 'Streamly',
    note: 'Premium plan',
    amount: -15.99,
    category: SpendCategory.fun,
    daysAgo: 4,
    account: 'checking',
    time: '12:00 AM',
  ),
  Txn(
    id: 't8',
    merchant: 'Canvas & Co.',
    note: 'Winter jacket',
    amount: -189.00,
    category: SpendCategory.shopping,
    daysAgo: 5,
    account: 'checking',
    time: '2:44 PM',
  ),
  Txn(
    id: 't9',
    merchant: 'Pine Street Pizza',
    note: 'Dinner for four',
    amount: -64.20,
    category: SpendCategory.dining,
    daysAgo: 6,
    account: 'checking',
    time: '7:52 PM',
  ),
  Txn(
    id: 't10',
    merchant: 'Lakeside Power',
    note: 'Electric bill',
    amount: -86.40,
    category: SpendCategory.bills,
    daysAgo: 8,
    account: 'checking',
    time: '10:15 AM',
  ),
  Txn(
    id: 't11',
    merchant: 'Brightline Grocers',
    note: 'Top-up shop',
    amount: -58.12,
    category: SpendCategory.groceries,
    daysAgo: 9,
    account: 'checking',
    time: '5:31 PM',
  ),
  Txn(
    id: 't12',
    merchant: 'RideNow',
    note: 'Airport ride',
    amount: -42.80,
    category: SpendCategory.transport,
    daysAgo: 11,
    account: 'checking',
    time: '5:10 AM',
  ),
  Txn(
    id: 't13',
    merchant: 'Freelance invoice',
    note: 'Logo project',
    amount: 650.00,
    category: SpendCategory.income,
    daysAgo: 12,
    account: 'checking',
    time: '3:20 PM',
  ),
  Txn(
    id: 't14',
    merchant: 'Corner Books',
    note: 'Two novels',
    amount: -36.40,
    category: SpendCategory.shopping,
    daysAgo: 14,
    account: 'checking',
    time: '1:12 PM',
  ),
  Txn(
    id: 't15',
    merchant: 'Brightline Grocers',
    note: 'Weekly shop',
    amount: -128.94,
    category: SpendCategory.groceries,
    daysAgo: 16,
    account: 'checking',
    time: '6:40 PM',
  ),
  Txn(
    id: 't16',
    merchant: 'Signal Mobile',
    note: 'Phone plan',
    amount: -55.00,
    category: SpendCategory.bills,
    daysAgo: 18,
    account: 'checking',
    time: '9:00 AM',
  ),
  Txn(
    id: 't17',
    merchant: 'Atlas Studio',
    note: 'Payroll deposit',
    amount: 3240.00,
    category: SpendCategory.income,
    daysAgo: 17,
    account: 'checking',
    time: '6:00 AM',
  ),
  Txn(
    id: 't18',
    merchant: 'Taqueria Sol',
    note: 'Lunch',
    amount: -18.60,
    category: SpendCategory.dining,
    daysAgo: 20,
    account: 'checking',
    time: '12:35 PM',
  ),
  Txn(
    id: 't19',
    merchant: 'Brightline Grocers',
    note: 'Weekly shop',
    amount: -136.07,
    category: SpendCategory.groceries,
    daysAgo: 23,
    account: 'checking',
    time: '6:12 PM',
  ),
  Txn(
    id: 't20',
    merchant: 'Fuel Stop',
    note: 'Gas',
    amount: -48.30,
    category: SpendCategory.transport,
    daysAgo: 25,
    account: 'checking',
    time: '8:02 AM',
  ),
  Txn(
    id: 't21',
    merchant: 'Canvas & Co.',
    note: 'Running shoes',
    amount: -112.00,
    category: SpendCategory.shopping,
    daysAgo: 27,
    account: 'checking',
    time: '4:18 PM',
  ),
  Txn(
    id: 't22',
    merchant: 'Monthly interest',
    note: '4.25% APY',
    amount: 43.18,
    category: SpendCategory.income,
    daysAgo: 1,
    account: 'savings',
    time: '12:00 AM',
  ),
  Txn(
    id: 't23',
    merchant: 'From Checking',
    note: 'Auto-save',
    amount: 500.00,
    category: SpendCategory.savings,
    daysAgo: 2,
    account: 'savings',
    time: '6:05 AM',
  ),
  Txn(
    id: 't24',
    merchant: 'From Checking',
    note: 'Auto-save',
    amount: 500.00,
    category: SpendCategory.savings,
    daysAgo: 17,
    account: 'savings',
    time: '6:05 AM',
  ),
  Txn(
    id: 't25',
    merchant: 'Monthly interest',
    note: '4.25% APY',
    amount: 41.02,
    category: SpendCategory.income,
    daysAgo: 31,
    account: 'savings',
    time: '12:00 AM',
  ),
];

enum Period {
  day('D', 'Today', 1, 24),
  week('W', 'This week', 7, 7),
  month('M', 'This month', 30, 30),
  year('Y', 'This year', 365, 12);

  const Period(this.short, this.label, this.days, this.points);

  final String short;
  final String label;
  final int days;

  /// Points in the balance chart.
  final int points;
}

/// Spending per month, oldest first; the last month is the current one.
List<String> get monthLabels {
  final now = DateTime.now();
  return [for (var i = 5; i >= 0; i--) _months[(now.month - 1 - i) % 12]];
}

const List<double> _pastMonthSpend = [2710, 2490, 2925, 2580, 3105];

class MoneyStore {
  const MoneyStore._();

  static const String holder = 'Andrew Tait';

  static final ValueNotifier<Map<String, double>> balances = ValueNotifier(
    _startBalances,
  );
  static final ValueNotifier<List<Txn>> txns = ValueNotifier(_seed);
  static final ValueNotifier<List<Goal>> goals = ValueNotifier(_goals);
  static final ValueNotifier<Set<String>> frozen = ValueNotifier(const {});

  static const Map<String, double> _startBalances = {
    'checking': 2178.74,
    'savings': 12480.00,
    'credit': 642.18,
  };

  static double balance(String account) => balances.value[account] ?? 0;

  static double get netWorth =>
      balance('checking') + balance('savings') - balance('credit');

  static List<Txn> history(String account, Period p) => [
    for (final t in txns.value)
      if (t.account == account && t.daysAgo < p.days) t,
  ];

  /// This month's spending by category, largest first.
  static List<(SpendCategory, double)> spendByCategory() {
    final totals = <SpendCategory, double>{};
    for (final t in txns.value) {
      if (t.account != 'checking' || t.amount >= 0 || t.daysAgo >= 30) {
        continue;
      }
      if (!SpendCategory.spending.contains(t.category)) continue;
      totals[t.category] = (totals[t.category] ?? 0) - t.amount;
    }
    final list = [for (final e in totals.entries) (e.key, e.value)];
    list.sort((a, b) => b.$2.compareTo(a.$2));
    return list;
  }

  static double get monthSpend =>
      spendByCategory().fold(0.0, (sum, e) => sum + e.$2);

  static List<double> get monthlySpend => [..._pastMonthSpend, monthSpend];

  /// A believable balance history ending at today's balance. Seeded per
  /// account and period so every run draws the same line.
  static List<double> series(String account, Period p) {
    final end = balance(account);
    final rnd = math.Random(account.length * 131 + p.index * 7919);
    final n = p.points;
    final swing = switch (p) {
      Period.day => 0.012,
      Period.week => 0.05,
      Period.month => 0.16,
      Period.year => 0.32,
    };
    final out = List<double>.filled(n, end);
    var v = end;
    for (var i = n - 2; i >= 0; i--) {
      // Walk backwards with a mild upward trend so the line rises overall.
      v -= end * swing / n * (rnd.nextDouble() * 2.2 - 0.7);
      out[i] = math.max(end * 0.25, v);
    }
    return out;
  }

  /// Moves [amount] from checking into a goal and logs both sides.
  static void addToGoal(String goalId, double amount) {
    final list = goals.value;
    final i = list.indexWhere((g) => g.id == goalId);
    if (i < 0) return;
    final g = list[i];
    goals.value = [
      for (final x in list)
        x.id == goalId ? g.copyWith(saved: g.saved + amount) : x,
    ];
    balances.value = {
      ...balances.value,
      'checking': balance('checking') - amount,
    };
    txns.value = [
      Txn(
        id: 'g${txns.value.length}',
        merchant: 'To ${g.title}',
        note: 'Goal deposit',
        amount: -amount,
        category: SpendCategory.savings,
        daysAgo: 0,
        account: 'checking',
        time: 'Just now',
      ),
      ...txns.value,
    ];
  }

  /// Posts a transaction and moves the account balance with it.
  static void post({
    required String account,
    required String merchant,
    required String note,
    required double amount,
    required SpendCategory category,
  }) {
    balances.value = {...balances.value, account: balance(account) + amount};
    txns.value = [
      Txn(
        id: 'p${txns.value.length}',
        merchant: merchant,
        note: note,
        amount: amount,
        category: category,
        daysAgo: 0,
        account: account,
        time: 'Just now',
      ),
      ...txns.value,
    ];
  }

  static void toggleFreeze(String cardId) {
    final s = {...frozen.value};
    if (!s.remove(cardId)) s.add(cardId);
    frozen.value = s;
  }

  static void reset() {
    balances.value = _startBalances;
    txns.value = _seed;
    goals.value = _goals;
    frozen.value = const {};
  }
}

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Today", "Yesterday" or "Mon, Dec 29".
String dayLabel(int daysAgo) {
  if (daysAgo == 0) return 'Today';
  if (daysAgo == 1) return 'Yesterday';
  final d = DateTime.now().subtract(Duration(days: daysAgo));
  return '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';
}
