import 'package:flutter/material.dart';

import 'pm_style.dart';

const String _img = 'images/managementapp';

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.role,
    this.photo,
    this.tint = const Color(0xFFE8E2F7),
    this.online = false,
  });

  final String id;
  final String name;
  final String role;
  final String? photo;
  final Color tint;
  final bool online;

  String get first => name.split(' ').first;
  String get initials => name.split(' ').map((p) => p[0]).take(2).join();
}

const Member me = Member(
  id: 'kira',
  name: 'Kira Lane',
  role: 'Product Lead',
  photo: '$_img/team5.jpg',
  online: true,
);

const List<Member> members = [
  Member(
    id: 'noah',
    name: 'Noah Fischer',
    role: 'iOS Engineer',
    photo: '$_img/team1.jpg',
    online: true,
  ),
  Member(
    id: 'andre',
    name: 'Andre Coleman',
    role: 'Backend Engineer',
    photo: '$_img/team2.jpg',
  ),
  Member(
    id: 'sofia',
    name: 'Sofia Marquez',
    role: 'Product Designer',
    photo: '$_img/team3.jpg',
    online: true,
  ),
  Member(
    id: 'liam',
    name: 'Liam Carter',
    role: 'Frontend Engineer',
    photo: '$_img/team4.jpg',
  ),
  Member(
    id: 'grace',
    name: 'Grace Kim',
    role: 'QA Engineer',
    tint: Color(0xFFD9ECFF),
    online: true,
  ),
  Member(
    id: 'owen',
    name: 'Owen Price',
    role: 'Data Analyst',
    tint: Color(0xFFFFE2D1),
  ),
  Member(
    id: 'maya',
    name: 'Maya Patel',
    role: 'Marketing Manager',
    tint: Color(0xFFD1EDBF),
  ),
  Member(
    id: 'ella',
    name: 'Ella Brooks',
    role: 'Content Writer',
    tint: Color(0xFFFFD9E2),
  ),
  Member(
    id: 'ryan',
    name: 'Ryan Walsh',
    role: 'DevOps Engineer',
    tint: Color(0xFFCDEFEA),
  ),
];

Member memberById(String id) =>
    id == me.id ? me : members.firstWhere((m) => m.id == id);

class PlanTask {
  PlanTask({
    required this.id,
    required this.title,
    required this.minutes,
    required this.dueInDays,
    required this.assignee,
    this.done = false,
  });

  final String id;
  final String title;
  final int minutes;
  final int dueInDays;
  final String assignee;
  bool done;
}

class PmProject {
  PmProject({
    required this.id,
    required this.client,
    required this.name,
    required this.color,
    required this.accent,
    required this.icon,
    required this.dueInDays,
    required this.overview,
    required this.team,
    required this.finishedBefore,
    required this.trackedSeconds,
    required this.tasks,
  });

  final String id;
  final String client;
  final String name;

  /// The pastel the daily plan opens on (the original used soft green).
  final Color color;

  /// A deeper tone of [color] for icons, bars and highlights.
  final Color accent;
  final IconData icon;
  final int dueInDays;
  final String overview;
  final List<String> team;

  /// Tasks closed in earlier sprints, so "Task Finished" reads like a history.
  final int finishedBefore;
  int trackedSeconds;
  final List<PlanTask> tasks;

  int get done => tasks.where((t) => t.done).length;
  double get progress => tasks.isEmpty ? 0 : done / tasks.length;
  int get remainingMinutes =>
      tasks.where((t) => !t.done).fold(0, (s, t) => s + t.minutes);
  bool get complete => tasks.isNotEmpty && done == tasks.length;
  int get finished => finishedBefore + done;
}

List<PmProject> _seed() => [
  PmProject(
    id: 'blogs',
    client: 'Northwind Media',
    name: 'Blogs and social posts',
    color: const Color(0xFFFFE2D1),
    accent: const Color(0xFFE0703F),
    icon: Icons.edit_note_rounded,
    dueInDays: 5,
    overview:
        'A month of always-on content for the spring launch: long-form blog '
        'posts, a social calendar and short videos that share one voice and '
        'point every reader to the new pricing page.',
    team: ['ella', 'maya', 'sofia', 'owen', 'noah', 'grace'],
    finishedBefore: 9,
    trackedSeconds: 2 * 3600 + 40 * 60,
    tasks: [
      PlanTask(
        id: 'b1',
        title: 'Draft March content calendar',
        minutes: 60,
        dueInDays: -1,
        assignee: 'ella',
        done: true,
      ),
      PlanTask(
        id: 'b2',
        title: 'Write launch blog post',
        minutes: 90,
        dueInDays: 0,
        assignee: 'ella',
      ),
      PlanTask(
        id: 'b3',
        title: 'Design six social tiles',
        minutes: 120,
        dueInDays: 1,
        assignee: 'sofia',
      ),
      PlanTask(
        id: 'b4',
        title: 'Schedule LinkedIn posts',
        minutes: 30,
        dueInDays: 3,
        assignee: 'maya',
      ),
      PlanTask(
        id: 'b5',
        title: 'Pull February analytics recap',
        minutes: 45,
        dueInDays: -2,
        assignee: 'owen',
        done: true,
      ),
    ],
  ),
  PmProject(
    id: 'campaign',
    client: 'Bluefield Co.',
    name: 'New Campaign Review',
    color: const Color(0xFFE4DEFF),
    accent: const Color(0xFF7259F0),
    icon: Icons.campaign_rounded,
    dueInDays: 7,
    overview:
        'Review the summer campaign before it goes to the client: check every '
        'headline against the brief, tighten the budget split and line up the '
        'landing pages so the numbers can be traced end to end.',
    team: ['maya', 'owen', 'sofia', 'liam', 'ella'],
    finishedBefore: 6,
    trackedSeconds: 5 * 3600 + 5 * 60,
    tasks: [
      PlanTask(
        id: 'c1',
        title: 'Audit ad headlines against brief',
        minutes: 120,
        dueInDays: 2,
        assignee: 'maya',
      ),
      PlanTask(
        id: 'c2',
        title: 'Rebalance channel budget',
        minutes: 90,
        dueInDays: 4,
        assignee: 'owen',
      ),
      PlanTask(
        id: 'c3',
        title: 'Landing page QA pass',
        minutes: 150,
        dueInDays: 5,
        assignee: 'liam',
      ),
      PlanTask(
        id: 'c4',
        title: 'Collect stakeholder notes',
        minutes: 60,
        dueInDays: -1,
        assignee: 'maya',
        done: true,
      ),
      PlanTask(
        id: 'c5',
        title: 'Prepare review deck',
        minutes: 60,
        dueInDays: 6,
        assignee: 'sofia',
      ),
    ],
  ),
  PmProject(
    id: 'messaging',
    client: 'Summit Mobile',
    name: 'Messaging ID',
    color: const Color(0xFFD1EDBF),
    accent: const Color(0xFF3F9A4C),
    icon: Icons.forum_rounded,
    dueInDays: 2,
    overview:
        'A secure sign-in for the Summit messaging app: people verify once '
        'with their phone number, pick a handle and can reach friends without '
        'sharing contact details. Short, private and fast on every device.',
    team: ['noah', 'andre', 'sofia', 'liam', 'grace', 'ryan', 'owen'],
    finishedBefore: 13,
    trackedSeconds: 3 * 3600 + 12 * 60,
    tasks: [
      PlanTask(
        id: 'm1',
        title: 'Handle picker screens',
        minutes: 90,
        dueInDays: -2,
        assignee: 'sofia',
        done: true,
      ),
      PlanTask(
        id: 'm2',
        title: 'Phone verification API',
        minutes: 120,
        dueInDays: -1,
        assignee: 'andre',
        done: true,
      ),
      PlanTask(
        id: 'm3',
        title: 'Rate limit one-time codes',
        minutes: 60,
        dueInDays: -1,
        assignee: 'ryan',
        done: true,
      ),
      PlanTask(
        id: 'm4',
        title: 'Onboarding copy review',
        minutes: 30,
        dueInDays: -1,
        assignee: 'kira',
        done: true,
      ),
      PlanTask(
        id: 'm5',
        title: 'iOS sign-in flow',
        minutes: 180,
        dueInDays: 0,
        assignee: 'noah',
      ),
      PlanTask(
        id: 'm6',
        title: 'Regression test pass',
        minutes: 120,
        dueInDays: 0,
        assignee: 'grace',
      ),
    ],
  ),
  PmProject(
    id: 'hospital',
    client: 'Cedar Health',
    name: 'Website for Hospital',
    color: const Color(0xFFD3E8FF),
    accent: const Color(0xFF2F74D6),
    icon: Icons.local_hospital_rounded,
    dueInDays: 4,
    overview:
        'A calmer website for a community hospital: find a doctor in two taps, '
        'book visits online and read clear care guides. Built to meet '
        'accessibility standards from the first screen.',
    team: ['liam', 'sofia', 'grace', 'ella'],
    finishedBefore: 11,
    trackedSeconds: 6 * 3600 + 30 * 60,
    tasks: [
      PlanTask(
        id: 'h1',
        title: 'Find-a-doctor search',
        minutes: 150,
        dueInDays: 1,
        assignee: 'liam',
      ),
      PlanTask(
        id: 'h2',
        title: 'Accessibility audit',
        minutes: 120,
        dueInDays: 3,
        assignee: 'grace',
      ),
      PlanTask(
        id: 'h3',
        title: 'Care guide templates',
        minutes: 90,
        dueInDays: -3,
        assignee: 'sofia',
        done: true,
      ),
      PlanTask(
        id: 'h4',
        title: 'Write visit FAQs',
        minutes: 60,
        dueInDays: 2,
        assignee: 'ella',
      ),
    ],
  ),
  PmProject(
    id: 'maps',
    client: 'Trailhead Labs',
    name: 'Map integration',
    color: const Color(0xFFFFD9E2),
    accent: const Color(0xFFD9496F),
    icon: Icons.map_rounded,
    dueInDays: 0,
    overview:
        'Live trail maps inside the Trailhead app: offline tiles, elevation '
        'along the route and a share sheet that sends a pinned spot to a '
        'friend. Ships with the spring hiking season.',
    team: ['noah', 'andre', 'ryan'],
    finishedBefore: 7,
    trackedSeconds: 4 * 3600 + 18 * 60,
    tasks: [
      PlanTask(
        id: 'p1',
        title: 'Offline tile caching',
        minutes: 60,
        dueInDays: 0,
        assignee: 'andre',
      ),
      PlanTask(
        id: 'p2',
        title: 'Elevation chart',
        minutes: 45,
        dueInDays: 0,
        assignee: 'noah',
      ),
      PlanTask(
        id: 'p3',
        title: 'Map style tokens',
        minutes: 60,
        dueInDays: -1,
        assignee: 'ryan',
        done: true,
      ),
    ],
  ),
  PmProject(
    id: 'api',
    client: 'Harbor Logistics',
    name: 'Rest API',
    color: const Color(0xFFCDEFEA),
    accent: const Color(0xFF14968A),
    icon: Icons.hub_rounded,
    dueInDays: 6,
    overview:
        'A versioned REST API for shipment tracking: clean resource names, '
        'paged results and webhooks for every status change, so partners can '
        'stop polling and build on events.',
    team: ['andre', 'ryan', 'grace', 'owen'],
    finishedBefore: 15,
    trackedSeconds: 8 * 3600 + 45 * 60,
    tasks: [
      PlanTask(
        id: 'a1',
        title: 'Shipment status webhooks',
        minutes: 180,
        dueInDays: 2,
        assignee: 'andre',
      ),
      PlanTask(
        id: 'a2',
        title: 'Pagination for /shipments',
        minutes: 90,
        dueInDays: 1,
        assignee: 'andre',
      ),
      PlanTask(
        id: 'a3',
        title: 'OpenAPI reference',
        minutes: 120,
        dueInDays: 4,
        assignee: 'ryan',
      ),
      PlanTask(
        id: 'a4',
        title: 'Load test v2 endpoints',
        minutes: 90,
        dueInDays: -1,
        assignee: 'grace',
        done: true,
      ),
    ],
  ),
];

class PmNote {
  const PmNote({
    required this.id,
    required this.who,
    required this.text,
    required this.ago,
    this.projectId,
  });

  final String id;
  final String who;
  final String text;
  final String ago;
  final String? projectId;
}

const List<PmNote> notes = [
  PmNote(
    id: 'n1',
    who: 'andre',
    text: 'shipped the phone verification API',
    ago: '12m',
    projectId: 'messaging',
  ),
  PmNote(
    id: 'n2',
    who: 'grace',
    text: 'needs a build for the regression pass',
    ago: '40m',
    projectId: 'messaging',
  ),
  PmNote(
    id: 'n3',
    who: 'ryan',
    text: 'finished the map style tokens',
    ago: '1h',
    projectId: 'maps',
  ),
  PmNote(
    id: 'n4',
    who: 'maya',
    text: 'left notes on the campaign brief',
    ago: '3h',
    projectId: 'campaign',
  ),
];

/// App state: projects, notifications and the running timer.
class PmStore {
  PmStore._();

  static final ValueNotifier<List<PmProject>> projects = ValueNotifier(_seed());
  static final ValueNotifier<Set<String>> read = ValueNotifier({});

  /// The project whose timer is running, and when it started.
  static final ValueNotifier<String?> tracking = ValueNotifier(null);
  static DateTime? _since;

  /// Ids of tasks or projects that just changed, for a one-time glow.
  static final ValueNotifier<Set<String>> fresh = ValueNotifier({});

  static int _ids = 0;

  static PmProject byId(String id) =>
      projects.value.firstWhere((p) => p.id == id);

  static void _touch() => projects.value = List.of(projects.value);

  static void toggle(String projectId, String taskId) {
    final t = byId(projectId).tasks.firstWhere((t) => t.id == taskId);
    t.done = !t.done;
    _touch();
  }

  static void completeAll(String projectId) {
    for (final t in byId(projectId).tasks) {
      t.done = true;
    }
    _touch();
  }

  static PlanTask add({
    required String projectId,
    required String title,
    required int dueInDays,
    required String assignee,
    int minutes = 60,
  }) {
    final task = PlanTask(
      id: 'new${++_ids}',
      title: title,
      minutes: minutes,
      dueInDays: dueInDays,
      assignee: assignee,
    );
    byId(projectId).tasks.add(task);
    fresh.value = {...fresh.value, task.id, projectId};
    _touch();
    return task;
  }

  static void seen(String id) {
    if (!fresh.value.contains(id)) return;
    fresh.value = {...fresh.value}..remove(id);
  }

  /// Open tasks due today across every project.
  static List<(PmProject, PlanTask)> today() => [
    for (final p in projects.value)
      for (final t in p.tasks)
        if (!t.done && t.dueInDays <= 0) (p, t),
  ];

  static List<(PmProject, PlanTask)> forMember(String id) => [
    for (final p in projects.value)
      for (final t in p.tasks)
        if (t.assignee == id) (p, t),
  ];

  static int unread() => notes.where((n) => !read.value.contains(n.id)).length;

  static void markRead(String id) => read.value = {...read.value, id};

  static void markAllRead() => read.value = {for (final n in notes) n.id};

  static void startStop(String projectId) {
    final running = tracking.value;
    if (running != null) {
      byId(running).trackedSeconds += elapsed();
      _since = null;
      tracking.value = null;
      _touch();
      if (running == projectId) return;
    }
    _since = PmClock.now();
    tracking.value = projectId;
  }

  /// Seconds since the running timer started.
  static int elapsed() =>
      _since == null ? 0 : PmClock.now().difference(_since!).inSeconds;

  static int trackedNow(PmProject p) =>
      p.trackedSeconds + (tracking.value == p.id ? elapsed() : 0);

  static void reset() {
    projects.value = _seed();
    read.value = {};
    fresh.value = {};
    tracking.value = null;
    _since = null;
    _ids = 0;
  }
}

/// A round photo, or initials on a soft tint when there is no photo.
class Avatar extends StatelessWidget {
  const Avatar(this.member, {super.key, this.radius = 25, this.dot = false});

  final Member member;
  final double radius;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final face = member.photo != null
        ? CircleAvatar(
            radius: radius,
            backgroundColor: PmPalette.chip,
            backgroundImage: AssetImage(member.photo!),
          )
        : CircleAvatar(
            radius: radius,
            backgroundColor: member.tint,
            child: Text(
              member.initials,
              style: TextStyle(
                fontSize: radius * 0.62,
                fontWeight: FontWeight.w700,
                color: PmPalette.title,
              ),
            ),
          );
    if (!dot || !member.online) return face;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        face,
        Positioned(
          right: radius * 0.04,
          bottom: radius * 0.04,
          child: Container(
            width: radius * 0.46,
            height: radius * 0.46,
            decoration: BoxDecoration(
              color: PmPalette.online,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

/// Overlapping faces for small spaces.
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.ids, {super.key, this.radius = 11, this.max = 3});

  final List<String> ids;
  final double radius;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = ids.take(max).toList();
    final step = radius * 1.35;
    final extra = ids.length - shown.length;
    final count = shown.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      width: step * (count - 1) + radius * 2 + 2,
      height: radius * 2 + 2,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * step,
              child: CircleAvatar(
                radius: radius + 1,
                backgroundColor: Colors.white,
                child: Avatar(memberById(shown[i]), radius: radius),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: shown.length * step,
              child: CircleAvatar(
                radius: radius + 1,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: radius,
                  backgroundColor: PmPalette.chip,
                  child: Text(
                    '+$extra',
                    style: TextStyle(
                      fontSize: radius * 0.72,
                      fontWeight: FontWeight.w600,
                      color: PmPalette.body,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
