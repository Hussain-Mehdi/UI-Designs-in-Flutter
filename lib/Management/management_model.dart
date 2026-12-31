import 'package:flutter/material.dart';

import 'management_style.dart';

class Person {
  const Person({
    required this.id,
    required this.name,
    required this.role,
    this.photo,
    this.color = MgmtPalette.navy,
  });

  final String id;
  final String name;
  final String role;
  final String? photo;
  final Color color;

  String get first => name.split(' ').first;
  String get initials => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0])
      .join();
}

const String _img = 'images/managementapp';

const Person me = Person(
  id: 'jennifer',
  name: 'Jennifer Hayes',
  role: 'Product Manager',
  photo: '$_img/team3.jpg',
);

const List<Person> people = [
  me,
  Person(
    id: 'ethan',
    name: 'Ethan Brooks',
    role: 'Product Designer',
    photo: '$_img/team1.jpg',
  ),
  Person(
    id: 'richard',
    name: 'Richard Backman',
    role: 'Software Engineer',
    photo: '$_img/team2.jpg',
  ),
  Person(
    id: 'lucas',
    name: 'Lucas Bennett',
    role: 'Backend Engineer',
    photo: '$_img/team4.jpg',
  ),
  Person(
    id: 'marcus',
    name: 'Marcus Reed',
    role: 'Mobile Engineer',
    photo: '$_img/team5.jpg',
  ),
  Person(
    id: 'olivia',
    name: 'Olivia Grant',
    role: 'QA Lead',
    color: Color(0xFF2E7D6B),
  ),
  Person(
    id: 'ava',
    name: 'Ava Collins',
    role: 'Marketing Lead',
    color: Color(0xFFB4577A),
  ),
];

Person personById(String id) => people.firstWhere((p) => p.id == id);

class Task {
  const Task(this.id, this.title, {this.done = false, this.owner = 'jennifer'});

  final String id;
  final String title;
  final bool done;
  final String owner;

  Task copyWith({bool? done}) =>
      Task(id, title, done: done ?? this.done, owner: owner);
}

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.icon,
    required this.dueInDays,
    required this.team,
    required this.tasks,
    required this.summary,
  });

  final String id;
  final String name;
  final IconData icon;
  final int dueInDays;
  final List<String> team;
  final List<Task> tasks;
  final String summary;

  DateTime get due => dateOnly(MgmtClock.now()).add(Duration(days: dueInDays));

  int get doneCount => tasks.where((t) => t.done).length;
  double get progress => tasks.isEmpty ? 0 : doneCount / tasks.length;
  bool get complete => tasks.every((t) => t.done);

  String get status => complete
      ? 'Complete'
      : doneCount == 0
      ? 'Started'
      : 'Project on Process';

  Project withTasks(List<Task> tasks) => Project(
    id: id,
    name: name,
    icon: icon,
    dueInDays: dueInDays,
    team: team,
    tasks: tasks,
    summary: summary,
  );
}

const List<Project> _seedProjects = [
  Project(
    id: 'mobile',
    name: 'Mobile App',
    icon: Icons.phone_iphone_rounded,
    dueInDays: 12,
    team: ['marcus', 'richard', 'olivia', 'ethan'],
    summary: 'Ship the new booking flow and offline mode for iOS and Android.',
    tasks: [
      Task('m1', 'Booking flow screens', done: true, owner: 'ethan'),
      Task('m2', 'Offline sync engine', done: true, owner: 'richard'),
      Task('m3', 'Push notification opt-in', owner: 'marcus'),
      Task('m4', 'QA pass on release build', owner: 'olivia'),
      Task('m5', 'App Store screenshots', owner: 'ethan'),
    ],
  ),
  Project(
    id: 'dashboard',
    name: 'Dashboard',
    icon: Icons.space_dashboard_rounded,
    dueInDays: 24,
    team: ['lucas', 'richard', 'ethan'],
    summary: 'A live operations dashboard for the support and sales teams.',
    tasks: [
      Task('d1', 'Metrics API', done: true, owner: 'lucas'),
      Task('d2', 'Chart components', done: true, owner: 'richard'),
      Task('d3', 'Role-based access', done: true, owner: 'lucas'),
      Task('d4', 'Usability test', owner: 'ethan'),
    ],
  ),
  Project(
    id: 'banner',
    name: 'Banner',
    icon: Icons.campaign_rounded,
    dueInDays: 6,
    team: ['ava', 'ethan'],
    summary: 'Spring campaign banners for web, email and social.',
    tasks: [
      Task('b1', 'Campaign brief', done: true, owner: 'ava'),
      Task('b2', 'Hero artwork', owner: 'ethan'),
      Task('b3', 'Copy review', owner: 'ava'),
    ],
  ),
  Project(
    id: 'uiux',
    name: 'UI/UX',
    icon: Icons.brush_rounded,
    dueInDays: 18,
    team: ['ethan', 'marcus', 'olivia'],
    summary: 'Refresh the design system: tokens, components and motion.',
    tasks: [
      Task('u1', 'Color and type tokens', done: true, owner: 'ethan'),
      Task('u2', 'Component audit', owner: 'ethan'),
      Task('u3', 'Motion guidelines', owner: 'marcus'),
      Task('u4', 'Accessibility review', owner: 'olivia'),
    ],
  ),
  Project(
    id: 'ecommerce',
    name: 'E-commerce Application',
    icon: Icons.shopping_bag_rounded,
    dueInDays: 40,
    team: ['richard', 'lucas', 'marcus'],
    summary: 'Storefront, cart and checkout for the retail partner launch.',
    tasks: [
      Task('e1', 'Product catalog', done: true, owner: 'lucas'),
      Task('e2', 'Cart and checkout', owner: 'richard'),
      Task('e3', 'Payments sandbox', owner: 'lucas'),
      Task('e4', 'Order tracking', owner: 'marcus'),
    ],
  ),
  Project(
    id: 'ai',
    name: 'Artificial Intelligence',
    icon: Icons.auto_awesome_rounded,
    dueInDays: 3,
    team: ['lucas', 'olivia'],
    summary: 'Smart ticket routing for the help desk.',
    tasks: [
      Task('a1', 'Training data cleanup', done: true, owner: 'lucas'),
      Task('a2', 'Routing model', done: true, owner: 'lucas'),
      Task('a3', 'Accuracy review', done: true, owner: 'olivia'),
    ],
  ),
  Project(
    id: 'food',
    name: 'Food Delivery',
    icon: Icons.restaurant_rounded,
    dueInDays: 55,
    team: ['marcus', 'ava'],
    summary: 'A pilot delivery app for three neighborhood kitchens.',
    tasks: [
      Task('f1', 'Kitchen interviews', owner: 'ava'),
      Task('f2', 'Menu browsing prototype', owner: 'marcus'),
      Task('f3', 'Courier tracking spike', owner: 'marcus'),
    ],
  ),
];

enum MeetingKind { video, room }

class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    required this.dayOffset,
    required this.hour,
    required this.minute,
    required this.minutes,
    required this.attendees,
    this.projectId,
    this.kind = MeetingKind.video,
    this.agenda = const [],
  });

  final String id;
  final String title;
  final int dayOffset;
  final int hour;
  final int minute;
  final int minutes;
  final List<String> attendees;
  final String? projectId;
  final MeetingKind kind;
  final List<String> agenda;

  DateTime get start {
    final d = dateOnly(MgmtClock.now()).add(Duration(days: dayOffset));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  DateTime get end => start.add(Duration(minutes: minutes));

  bool isLive(DateTime now) => !now.isBefore(start) && now.isBefore(end);
  bool isOver(DateTime now) => !now.isBefore(end);

  String get place =>
      kind == MeetingKind.video ? 'Video call' : 'Room 4B, Floor 12';
}

const List<Meeting> _seedMeetings = [
  Meeting(
    id: 'standup',
    title: 'Daily stand-up',
    dayOffset: 0,
    hour: 9,
    minute: 30,
    minutes: 15,
    attendees: ['jennifer', 'ethan', 'richard', 'marcus', 'olivia'],
    agenda: ['Yesterday and today', 'Blockers'],
  ),
  Meeting(
    id: 'design',
    title: 'Design review',
    dayOffset: 0,
    hour: 11,
    minute: 0,
    minutes: 45,
    attendees: ['jennifer', 'ethan', 'marcus'],
    projectId: 'uiux',
    agenda: ['Component audit findings', 'Motion guidelines draft'],
  ),
  Meeting(
    id: 'sprint',
    title: 'Sprint planning',
    dayOffset: 0,
    hour: 14,
    minute: 0,
    minutes: 60,
    attendees: ['jennifer', 'richard', 'lucas', 'marcus', 'olivia'],
    projectId: 'mobile',
    kind: MeetingKind.room,
    agenda: ['Review velocity', 'Pick sprint goals', 'Estimate stories'],
  ),
  Meeting(
    id: 'client',
    title: 'Client check-in',
    dayOffset: 0,
    hour: 16,
    minute: 30,
    minutes: 30,
    attendees: ['jennifer', 'ava', 'richard'],
    projectId: 'ecommerce',
    agenda: ['Launch timeline', 'Payments sandbox demo'],
  ),
  Meeting(
    id: 'roadmap',
    title: 'Roadmap sync',
    dayOffset: 1,
    hour: 10,
    minute: 0,
    minutes: 45,
    attendees: ['jennifer', 'marcus', 'lucas'],
    agenda: ['Q1 priorities', 'Hiring plan'],
  ),
  Meeting(
    id: 'oneone',
    title: '1:1 with Ethan',
    dayOffset: 1,
    hour: 15,
    minute: 0,
    minutes: 30,
    attendees: ['jennifer', 'ethan'],
    kind: MeetingKind.room,
    agenda: ['Career goals', 'Feedback'],
  ),
  Meeting(
    id: 'kickoff',
    title: 'Banner campaign kickoff',
    dayOffset: 2,
    hour: 13,
    minute: 0,
    minutes: 45,
    attendees: ['jennifer', 'ava', 'ethan'],
    projectId: 'banner',
    agenda: ['Brief walkthrough', 'Channel plan'],
  ),
  Meeting(
    id: 'retro',
    title: 'Sprint retro',
    dayOffset: 4,
    hour: 11,
    minute: 0,
    minutes: 45,
    attendees: ['jennifer', 'richard', 'lucas', 'marcus', 'olivia', 'ethan'],
    projectId: 'mobile',
    agenda: ['What went well', 'What to change'],
  ),
];

class Note {
  const Note(this.id, this.personId, this.text, this.ago);

  final String id;
  final String personId;
  final String text;
  final String ago;
}

const List<Note> notes = [
  Note('n1', 'ethan', 'commented on the UI/UX component audit', '5m'),
  Note('n2', 'marcus', 'invited you to Roadmap sync tomorrow', '22m'),
  Note('n3', 'olivia', 'finished the accuracy review for AI routing', '1h'),
  Note('n4', 'ava', 'shared the Banner campaign brief', '3h'),
];

class Folder {
  const Folder(this.id, this.name, this.files, this.team, this.items);

  final String id;
  final String name;
  final int files;
  final List<String> team;
  final List<String> items;
}

const List<Folder> folders = [
  Folder(
    'design',
    'Design Share',
    48,
    ['ethan', 'marcus', 'olivia'],
    ['Booking flow v3.fig', 'Icon set.svg', 'Onboarding motion.mp4'],
  ),
  Folder(
    'wire',
    'Wireframes',
    21,
    ['ethan', 'richard'],
    ['Checkout wireframe.pdf', 'Dashboard layout.png'],
  ),
  Folder(
    'notes',
    'Meeting Notes',
    64,
    ['jennifer', 'ava', 'lucas'],
    [
      'Sprint planning notes.doc',
      'Client check-in recap.doc',
      'Roadmap draft.doc',
    ],
  ),
  Folder(
    'icons',
    'Icon Kit',
    12,
    ['ethan'],
    ['Line icons.zip', 'Filled icons.zip'],
  ),
];

/// App state shared by the tabs.
class MgmtStore {
  const MgmtStore._();

  static final ValueNotifier<List<Project>> projects = ValueNotifier(
    _seedProjects,
  );
  static final ValueNotifier<List<Meeting>> meetings = ValueNotifier(
    _seedMeetings,
  );
  static final ValueNotifier<Set<String>> reminders = ValueNotifier(const {});
  static final ValueNotifier<Set<String>> read = ValueNotifier(const {});

  /// The meeting most recently scheduled, so lists can highlight it.
  static final ValueNotifier<String?> fresh = ValueNotifier(null);

  static Project project(String id) =>
      projects.value.firstWhere((p) => p.id == id);

  static void toggleTask(String projectId, String taskId) {
    projects.value = [
      for (final p in projects.value)
        p.id == projectId
            ? p.withTasks([
                for (final t in p.tasks)
                  t.id == taskId ? t.copyWith(done: !t.done) : t,
              ])
            : p,
    ];
  }

  static void complete(String projectId) {
    projects.value = [
      for (final p in projects.value)
        p.id == projectId
            ? p.withTasks([for (final t in p.tasks) t.copyWith(done: true)])
            : p,
    ];
  }

  static List<Meeting> on(DateTime day) {
    final list = [
      for (final m in meetings.value)
        if (sameDay(m.start, day)) m,
    ]..sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  static List<Meeting> forProject(String id) => [
    for (final m in meetings.value)
      if (m.projectId == id && !m.isOver(MgmtClock.now())) m,
  ]..sort((a, b) => a.start.compareTo(b.start));

  /// The next meeting that hasn't ended, today or later.
  static Meeting? next() {
    final now = MgmtClock.now();
    final list = [
      for (final m in meetings.value)
        if (!m.isOver(now)) m,
    ]..sort((a, b) => a.start.compareTo(b.start));
    return list.isEmpty ? null : list.first;
  }

  static void add(Meeting m) {
    meetings.value = [...meetings.value, m];
    fresh.value = m.id;
  }

  static void toggleReminder(String id) {
    final s = {...reminders.value};
    if (!s.remove(id)) s.add(id);
    reminders.value = s;
  }

  static int get unread =>
      notes.where((n) => !read.value.contains(n.id)).length;

  static void markRead(String id) => read.value = {...read.value, id};
  static void markAllRead() => read.value = {for (final n in notes) n.id};

  static void reset() {
    projects.value = _seedProjects;
    meetings.value = _seedMeetings;
    reminders.value = const {};
    read.value = const {};
    fresh.value = null;
  }
}

/// A round avatar: the person's photo, or initials on their color.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.person, this.size = 36, this.ring});

  final Person person;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final photo = person.photo;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring == null ? 0 : 2),
      decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
      child: ClipOval(
        child: photo != null
            ? Image.asset(
                photo,
                fit: BoxFit.cover,
                cacheWidth: (size * dpr).round(),
              )
            : ColoredBox(
                color: person.color,
                child: Center(
                  child: Text(
                    person.initials,
                    style: TextStyle(
                      fontSize: size * 0.36,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Overlapping avatars with a "+n" chip past [max].
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.ids,
    this.size = 26,
    this.max = 3,
    this.ring = Colors.white,
  });

  final List<String> ids;
  final double size;
  final int max;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    final shown = ids.take(max).toList();
    final extra = ids.length - shown.length;
    final step = size * 0.68;
    final count = shown.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      width: step * (count - 1) + size,
      height: size,
      child: Stack(
        children: [
          for (final (i, id) in shown.indexed)
            Positioned(
              left: step * i,
              child: Avatar(person: personById(id), size: size, ring: ring),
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
                  color: MgmtPalette.tileDeep,
                  border: Border.all(color: ring, width: 2),
                ),
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w700,
                    color: MgmtPalette.navy,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
