import 'package:flutter/material.dart';

import 'todo_style.dart';

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.role,
    required this.photo,
  });

  final String id;
  final String name;
  final String role;
  final String photo;

  String get first => name.split(' ').first;
}

const Member me = Member(
  id: 'adam',
  name: 'Adam Smith',
  role: 'Product Designer',
  photo: 'images/todoapp/avatar1.jpg',
);

const List<Member> team = [
  Member(
    id: 'marcus',
    name: 'Marcus Reed',
    role: 'Engineering Lead',
    photo: 'images/todoapp/avatar2.jpg',
  ),
  Member(
    id: 'elena',
    name: 'Elena Ruiz',
    role: 'UX Researcher',
    photo: 'images/todoapp/avatar3.jpg',
  ),
  Member(
    id: 'daniel',
    name: 'Daniel Hayes',
    role: 'Frontend Engineer',
    photo: 'images/todoapp/avatar4.jpg',
  ),
  Member(
    id: 'jordan',
    name: 'Jordan Lee',
    role: 'Project Manager',
    photo: 'images/todoapp/avatar5.jpg',
  ),
];

Member memberById(String id) =>
    id == me.id ? me : team.firstWhere((m) => m.id == id);

/// The accent tabs a task can wear.
class TodoColor {
  const TodoColor(this.name, this.color);

  final String name;
  final Color color;
}

const TodoColor amber = TodoColor('Amber', Color(0xFFF5B301));
const TodoColor ocean = TodoColor('Ocean', Color(0xFF2F8BEA));
const TodoColor indigo = TodoColor('Indigo', Color(0xFF4553B5));
const TodoColor rose = TodoColor('Rose', Color(0xFFE5477E));
const TodoColor teal = TodoColor('Teal', Color(0xFF2A9D8F));
const List<TodoColor> todoColors = [amber, ocean, indigo, rose, teal];

class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    required this.color,
    required this.day,
    required this.start,
    required this.steps,
    this.done = const {},
    this.members = const [],
  });

  final String id;
  final String title;
  final Color color;

  /// 0 for Monday … 6 for Sunday of the current week.
  final int day;

  /// Minutes after midnight.
  final int start;
  final List<String> steps;
  final Set<int> done;
  final List<String> members;

  int get doneCount => done.length;
  double get progress => steps.isEmpty ? 0 : done.length / steps.length;
  bool get complete => steps.isNotEmpty && done.length == steps.length;

  TodoItem copyWith({int? day, Set<int>? done}) => TodoItem(
    id: id,
    title: title,
    color: color,
    day: day ?? this.day,
    start: start,
    steps: steps,
    done: done ?? this.done,
    members: members,
  );
}

List<TodoItem> _seed() => [
  const TodoItem(
    id: 'kickoff',
    title: 'Sprint Kickoff',
    color: Color(0xFFE5477E),
    day: 0,
    start: 9 * 60 + 30,
    steps: [
      'Review the backlog',
      'Set the sprint goal',
      'Assign owners',
      'Share the calendar',
    ],
    done: {0, 1, 2, 3},
    members: ['jordan', 'marcus', 'elena'],
  ),
  const TodoItem(
    id: 'inbox',
    title: 'Inbox and Follow-ups',
    color: Color(0xFF2A9D8F),
    day: 0,
    start: 16 * 60,
    steps: ['Reply to vendors', 'File invoices', 'Clear flagged threads'],
    done: {0, 1},
    members: ['jordan'],
  ),
  const TodoItem(
    id: 'training',
    title: 'Morning Training with Anna',
    color: Color(0xFF4553B5),
    day: 1,
    start: 7 * 60,
    steps: [
      'Warm-up mobility',
      'Interval run',
      'Core circuit',
      'Stretch and cool down',
    ],
    done: {0, 1, 2, 3},
    members: ['daniel'],
  ),
  const TodoItem(
    id: 'feedback',
    title: 'Client Feedback Review',
    color: Color(0xFF2F8BEA),
    day: 1,
    start: 13 * 60,
    steps: [
      'Group comments by screen',
      'Tag must-fix items',
      'Estimate changes',
      'Send the summary',
    ],
    done: {0, 1, 2},
    members: ['elena', 'jordan'],
  ),
  const TodoItem(
    id: 'redesign',
    title: 'Redesign Main Page',
    color: Color(0xFFF5B301),
    day: 2,
    start: 11 * 60,
    steps: [
      'Audit the current layout',
      'Collect stakeholder notes',
      'Wireframe the hero section',
      'Pick the type scale',
      'Build component variants',
      'Prototype interactions',
      'Share for review',
    ],
    done: {0, 1, 2},
    members: ['marcus', 'elena', 'daniel'],
  ),
  const TodoItem(
    id: 'medical',
    title: 'UI/UX Medical Dashboard',
    color: Color(0xFF2F8BEA),
    day: 2,
    start: 14 * 60 + 30,
    steps: [
      'Map patient journeys',
      'Define vitals widgets',
      'Design chart cards',
      'Accessibility pass',
      'Dark mode tokens',
      'Hand off specs',
    ],
    done: {0, 1},
    members: ['elena', 'daniel', 'jordan'],
  ),
  const TodoItem(
    id: 'car',
    title: 'Call Nikita About Buying Car',
    color: Color(0xFF2A9D8F),
    day: 2,
    start: 17 * 60 + 30,
    steps: [
      'Compare three trims',
      'Check financing rates',
      'Book a test drive',
    ],
    members: ['marcus'],
  ),
  const TodoItem(
    id: 'audit',
    title: 'Design System Audit',
    color: Color(0xFFF5B301),
    day: 3,
    start: 10 * 60,
    steps: [
      'List unused tokens',
      'Merge button styles',
      'Check contrast ratios',
      'Update icon set',
      'Publish changelog',
    ],
    members: ['daniel', 'marcus'],
  ),
  const TodoItem(
    id: 'meeting',
    title: 'Team Meeting',
    color: Color(0xFFE5477E),
    day: 3,
    start: 15 * 60,
    steps: [
      'Prepare the agenda',
      'Collect updates',
      'Demo the new flows',
      'Capture action items',
    ],
    done: {0},
    members: ['jordan', 'marcus', 'elena', 'daniel'],
  ),
  const TodoItem(
    id: 'handoff',
    title: 'Prototype Handoff',
    color: Color(0xFF2F8BEA),
    day: 4,
    start: 12 * 60,
    steps: [
      'Record a walkthrough',
      'Annotate edge cases',
      'Export assets',
      'Pair with engineering',
    ],
    members: ['daniel', 'marcus'],
  ),
  const TodoItem(
    id: 'retro',
    title: 'Weekly Retro',
    color: Color(0xFFE5477E),
    day: 4,
    start: 16 * 60,
    steps: ['Gather wins', 'Name one blocker', 'Pick a team experiment'],
    members: ['jordan', 'elena', 'marcus'],
  ),
  const TodoItem(
    id: 'run',
    title: 'Long Run in the Park',
    color: Color(0xFF4553B5),
    day: 5,
    start: 8 * 60,
    steps: ['Fill water bottles', '8 mile loop', 'Foam roll'],
  ),
  const TodoItem(
    id: 'market',
    title: 'Farmers Market',
    color: Color(0xFF2A9D8F),
    day: 5,
    start: 11 * 60,
    steps: ['Fresh berries', 'Sourdough loaf', 'Local honey', 'Flowers'],
  ),
  const TodoItem(
    id: 'plan',
    title: 'Plan the Week Ahead',
    color: Color(0xFFF5B301),
    day: 6,
    start: 18 * 60,
    steps: [
      'Review the calendar',
      'Pick three priorities',
      'Block focus time',
      'Tidy the desk',
    ],
  ),
];

/// The app's single source of truth.
class TodoStore {
  const TodoStore._();

  /// The cards in the home Projects carousel, in order.
  static const List<String> featured = [
    'redesign',
    'medical',
    'meeting',
    'training',
    'car',
  ];

  static final ValueNotifier<List<TodoItem>> items = ValueNotifier(_seed());

  /// The day both screens' pills point at; shared so they match mid-flight.
  static final ValueNotifier<int> day = ValueNotifier(todayIndex());

  /// The id of a task that should glow once, like one just added.
  static final ValueNotifier<String?> fresh = ValueNotifier(null);
  static final ValueNotifier<bool> hideDone = ValueNotifier(false);
  static final ValueNotifier<bool> reminders = ValueNotifier(true);
  static final ValueNotifier<bool> sounds = ValueNotifier(true);
  static final ValueNotifier<Set<String>> nudged = ValueNotifier(const {});

  static int _ids = 0;

  static TodoItem? byId(String id) {
    for (final i in items.value) {
      if (i.id == id) return i;
    }
    return null;
  }

  static List<TodoItem> forDay(int day) =>
      items.value.where((i) => i.day == day).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  static List<TodoItem> featuredItems() => [
    for (final id in featured) ?byId(id),
  ];

  static List<TodoItem> search(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return featuredItems();
    return items.value
        .where(
          (i) =>
              i.title.toLowerCase().contains(s) ||
              i.steps.any((x) => x.toLowerCase().contains(s)),
        )
        .toList()
      ..sort(
        (a, b) => (a.day * 1440 + a.start).compareTo(b.day * 1440 + b.start),
      );
  }

  static void _replace(TodoItem next) {
    items.value = [for (final i in items.value) i.id == next.id ? next : i];
  }

  static void toggleStep(String id, int step) {
    final i = byId(id);
    if (i == null) return;
    final done = {...i.done};
    if (!done.remove(step)) done.add(step);
    _replace(i.copyWith(done: done));
  }

  /// Completes every step, or reopens a finished task.
  static void toggleAll(String id) {
    final i = byId(id);
    if (i == null) return;
    _replace(
      i.copyWith(
        done: i.complete ? {} : {for (var s = 0; s < i.steps.length; s++) s},
      ),
    );
  }

  static void move(String id, int day) {
    final i = byId(id);
    if (i == null) return;
    _replace(i.copyWith(day: day.clamp(0, 6)));
  }

  /// Removes a task and returns what [restore] needs to undo it.
  static (TodoItem, int)? remove(String id) {
    final list = [...items.value];
    final index = list.indexWhere((i) => i.id == id);
    if (index < 0) return null;
    final removed = list.removeAt(index);
    items.value = list;
    return (removed, index);
  }

  static void restore((TodoItem, int) undo) {
    final list = [...items.value];
    list.insert(undo.$2.clamp(0, list.length), undo.$1);
    items.value = list;
  }

  static TodoItem add({
    required String title,
    required Color color,
    required int day,
    required int start,
    required List<String> steps,
    required List<String> members,
  }) {
    final item = TodoItem(
      id: 'new${++_ids}',
      title: title.trim(),
      color: color,
      day: day,
      start: start,
      steps: steps.isEmpty ? const ['Get it done'] : steps,
      members: members,
    );
    items.value = [...items.value, item];
    fresh.value = item.id;
    return item;
  }

  static void seen(String id) {
    if (fresh.value == id) fresh.value = null;
  }

  static void nudge(String memberId) {
    nudged.value = {...nudged.value, memberId};
  }

  static double dayProgress(int day) => _progress(forDay(day));

  static double weekProgress() => _progress(items.value);

  static double _progress(List<TodoItem> list) {
    var total = 0;
    var done = 0;
    for (final i in list) {
      total += i.steps.length;
      done += i.done.length;
    }
    return total == 0 ? 0 : done / total;
  }

  static int stepsDone() =>
      items.value.fold(0, (sum, i) => sum + i.done.length);

  static int stepsTotal() =>
      items.value.fold(0, (sum, i) => sum + i.steps.length);

  static int tasksDone() => items.value.where((i) => i.complete).length;

  static List<TodoItem> forMember(String id) =>
      items.value.where((i) => i.members.contains(id)).toList()..sort(
        (a, b) => (a.day * 1440 + a.start).compareTo(b.day * 1440 + b.start),
      );

  static void reset() {
    items.value = _seed();
    day.value = todayIndex();
    fresh.value = null;
    hideDone.value = false;
    reminders.value = true;
    sounds.value = true;
    nudged.value = const {};
    _ids = 0;
  }
}

/// A round photo with an optional white ring.
class TdAvatar extends StatelessWidget {
  const TdAvatar(this.member, {super.key, this.size = 30, this.ring = 2});

  final Member member;
  final double size;
  final double ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: ClipOval(
        child: Image.asset(
          member.photo,
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          errorBuilder: (context, error, stack) => ColoredBox(
            color: TdPalette.chip,
            child: Center(
              child: Text(
                member.name[0],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: TdPalette.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The original overlapping trio of faces.
class TdAvatarStack extends StatelessWidget {
  const TdAvatarStack(this.ids, {super.key, this.size = 30, this.max = 3});

  final List<String> ids;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = ids.take(max).toList();
    final extra = ids.length - shown.length;
    final step = size * 0.56;
    final count = shown.length + (extra > 0 ? 1 : 0);
    if (count == 0) {
      return SizedBox(
        height: size,
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Just you',
            style: TextStyle(fontSize: 12, color: TdPalette.meta),
          ),
        ),
      );
    }
    return SizedBox(
      height: size,
      width: size + step * (count - 1),
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: step * i,
              child: TdAvatar(memberById(shown[i]), size: size),
            ),
          if (extra > 0)
            Positioned(
              left: step * shown.length,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TdPalette.ink,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
