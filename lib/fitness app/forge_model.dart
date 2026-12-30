import 'package:flutter/material.dart';

/// Fictional brand used across the showcase.
const String forgeBrand = 'FORGE';

enum ForgeGoal {
  muscle('Build muscle', 'Progressive strength blocks', Icons.fitness_center),
  burn('Burn fat', 'High-output conditioning', Icons.local_fire_department),
  endurance('Endurance', 'Engine and stamina work', Icons.directions_run);

  const ForgeGoal(this.label, this.blurb, this.icon);

  final String label;
  final String blurb;
  final IconData icon;
}

/// One interval in a session. Every block is timed so the live player can
/// run it hands-free; [target] tells the athlete what to aim for.
class Exercise {
  const Exercise({
    required this.name,
    required this.target,
    required this.muscle,
    required this.icon,
    this.work = 40,
    this.rest = 20,
  });

  final String name;
  final String target;
  final String muscle;
  final IconData icon;

  /// Seconds of work and the rest that follows it.
  final int work;
  final int rest;
}

class Program {
  const Program({
    required this.id,
    required this.title,
    required this.focus,
    required this.coach,
    required this.level,
    required this.weeks,
    required this.minutes,
    required this.kcal,
    required this.photo,
    required this.goals,
    required this.about,
    required this.exercises,
    this.focal = Alignment.center,
  });

  final String id;
  final String title;
  final String focus;
  final String coach;
  final String level;
  final int weeks;
  final int minutes;
  final int kcal;
  final String photo;
  final Set<ForgeGoal> goals;
  final String about;
  final List<Exercise> exercises;

  /// Where the subject sits in the photo, so crops keep them in frame.
  final Alignment focal;

  /// Length of one live session: every block's work and rest, minus the
  /// rest after the final block.
  int get sessionSeconds {
    var total = 0;
    for (final e in exercises) {
      total += e.work + e.rest;
    }
    return total - exercises.last.rest;
  }
}

const String _img = 'images/fitness';

const List<Program> programs = [
  Program(
    id: 'iron',
    title: 'Iron Foundation',
    focus: 'Strength',
    coach: 'Marcus Reed',
    level: 'Intermediate',
    weeks: 8,
    minutes: 45,
    kcal: 410,
    photo: '$_img/fit5.jpg',
    focal: Alignment(0.15, 0),
    goals: {ForgeGoal.muscle},
    about:
        'Eight weeks of heavy compound lifts built on one rule: add a little '
        'every week. Squat, hinge, press and pull with smart deloads.',
    exercises: [
      Exercise(
        name: 'Back Squat',
        target: '5 reps · RPE 8',
        muscle: 'Quads · Glutes',
        icon: Icons.accessibility_new_rounded,
        work: 45,
        rest: 30,
      ),
      Exercise(
        name: 'Romanian Deadlift',
        target: '8 reps',
        muscle: 'Hamstrings',
        icon: Icons.airline_seat_legroom_extra_rounded,
        work: 40,
      ),
      Exercise(
        name: 'Bench Press',
        target: '6 reps',
        muscle: 'Chest · Triceps',
        icon: Icons.fitness_center,
        work: 40,
        rest: 30,
      ),
      Exercise(
        name: 'Bent-over Row',
        target: '10 reps',
        muscle: 'Back',
        icon: Icons.rowing_rounded,
      ),
      Exercise(
        name: 'Farmer Carry',
        target: '40 yd',
        muscle: 'Grip · Core',
        icon: Icons.directions_walk_rounded,
        work: 30,
      ),
    ],
  ),
  Program(
    id: 'engine',
    title: 'Engine Room',
    focus: 'HIIT Conditioning',
    coach: 'Tasha Cole',
    level: 'All levels',
    weeks: 4,
    minutes: 28,
    kcal: 380,
    photo: '$_img/fit4.jpg',
    focal: Alignment(-0.1, 0),
    goals: {ForgeGoal.burn, ForgeGoal.endurance},
    about:
        'Short, savage intervals on ropes, bikes and bodyweight. Twenty-eight '
        'minutes that keep burning long after you leave the floor.',
    exercises: [
      Exercise(
        name: 'Battle Ropes',
        target: 'Max waves',
        muscle: 'Shoulders · Core',
        icon: Icons.waves_rounded,
        work: 30,
        rest: 15,
      ),
      Exercise(
        name: 'Burpees',
        target: '12 reps',
        muscle: 'Full body',
        icon: Icons.sports_gymnastics_rounded,
        work: 30,
        rest: 15,
      ),
      Exercise(
        name: 'Assault Bike',
        target: '20 cal',
        muscle: 'Legs · Lungs',
        icon: Icons.pedal_bike_rounded,
        work: 40,
      ),
      Exercise(
        name: 'Mountain Climbers',
        target: '40 reps',
        muscle: 'Core',
        icon: Icons.terrain_rounded,
        work: 30,
        rest: 15,
      ),
    ],
  ),
  Program(
    id: 'pull',
    title: 'Pull Power',
    focus: 'Upper Body',
    coach: 'Devon Brooks',
    level: 'Advanced',
    weeks: 6,
    minutes: 40,
    kcal: 320,
    photo: '$_img/fit2.jpg',
    goals: {ForgeGoal.muscle},
    about:
        'From first strict pull-up to weighted sets. A back-and-biceps block '
        'with grip work that carries over to every lift.',
    exercises: [
      Exercise(
        name: 'Strict Pull-up',
        target: '6 reps',
        muscle: 'Lats',
        icon: Icons.keyboard_double_arrow_up_rounded,
      ),
      Exercise(
        name: 'Chin-up Negatives',
        target: '5 × 4s lower',
        muscle: 'Biceps · Lats',
        icon: Icons.south_rounded,
      ),
      Exercise(
        name: 'Single-arm Row',
        target: '10 each side',
        muscle: 'Mid back',
        icon: Icons.rowing_rounded,
      ),
      Exercise(
        name: 'Dead Hang',
        target: 'Hold',
        muscle: 'Grip',
        icon: Icons.pan_tool_alt_rounded,
        work: 30,
      ),
    ],
  ),
  Program(
    id: 'explode',
    title: 'Explode',
    focus: 'Plyometric Power',
    coach: 'Tasha Cole',
    level: 'Intermediate',
    weeks: 6,
    minutes: 32,
    kcal: 360,
    photo: '$_img/fit6.jpg',
    focal: Alignment(0.1, -0.2),
    goals: {ForgeGoal.burn, ForgeGoal.muscle},
    about:
        'Jumps, bounds and med-ball throws to build fast-twitch power. Land '
        'soft, leave the floor fast.',
    exercises: [
      Exercise(
        name: 'Box Jump',
        target: '8 reps',
        muscle: 'Legs',
        icon: Icons.unfold_more_rounded,
        work: 30,
      ),
      Exercise(
        name: 'Broad Jump',
        target: '6 reps',
        muscle: 'Glutes',
        icon: Icons.trending_flat_rounded,
        work: 30,
      ),
      Exercise(
        name: 'Med-ball Slam',
        target: '12 reps',
        muscle: 'Core · Lats',
        icon: Icons.sports_volleyball_rounded,
      ),
      Exercise(
        name: 'Skater Bounds',
        target: '20 reps',
        muscle: 'Hips',
        icon: Icons.swap_horiz_rounded,
        work: 30,
      ),
    ],
  ),
  Program(
    id: 'sculpt',
    title: 'Dumbbell Sculpt',
    focus: 'Hypertrophy',
    coach: 'Marcus Reed',
    level: 'Beginner',
    weeks: 6,
    minutes: 38,
    kcal: 300,
    photo: '$_img/fit7.jpg',
    focal: Alignment(0.2, 0),
    goals: {ForgeGoal.muscle, ForgeGoal.burn},
    about:
        'Two dumbbells, a bench and controlled tempo. Classic bodybuilding '
        'splits made simple enough for a hotel gym.',
    exercises: [
      Exercise(
        name: 'Incline DB Press',
        target: '10 reps',
        muscle: 'Upper chest',
        icon: Icons.fitness_center,
      ),
      Exercise(
        name: 'Hammer Curl',
        target: '12 reps',
        muscle: 'Biceps',
        icon: Icons.sports_mma_rounded,
      ),
      Exercise(
        name: 'Lateral Raise',
        target: '15 reps',
        muscle: 'Shoulders',
        icon: Icons.open_in_full_rounded,
      ),
      Exercise(
        name: 'Goblet Squat',
        target: '12 reps',
        muscle: 'Quads',
        icon: Icons.accessibility_new_rounded,
      ),
    ],
  ),
  Program(
    id: 'tempo',
    title: 'Tempo Miles',
    focus: 'Endurance Run',
    coach: 'Ava Lin',
    level: 'All levels',
    weeks: 10,
    minutes: 35,
    kcal: 420,
    photo: '$_img/splash.jpg',
    focal: Alignment(0.1, -0.1),
    goals: {ForgeGoal.endurance, ForgeGoal.burn},
    about:
        'Treadmill intervals that teach pace. Build from easy miles to a '
        'confident 10K with tempo, threshold and recovery days.',
    exercises: [
      Exercise(
        name: 'Easy Warm-up',
        target: '5.5 mph',
        muscle: 'Aerobic',
        icon: Icons.directions_walk_rounded,
        work: 45,
        rest: 10,
      ),
      Exercise(
        name: 'Tempo Run',
        target: '7.5 mph',
        muscle: 'Threshold',
        icon: Icons.directions_run_rounded,
        work: 45,
      ),
      Exercise(
        name: 'Hill Push',
        target: '6% incline',
        muscle: 'Calves · Glutes',
        icon: Icons.landscape_rounded,
        work: 40,
      ),
      Exercise(
        name: 'Sprint Finish',
        target: '9.0 mph',
        muscle: 'Speed',
        icon: Icons.bolt_rounded,
        work: 30,
        rest: 10,
      ),
    ],
  ),
];

Program programById(String id) => programs.firstWhere((p) => p.id == id);

List<Program> programsFor(ForgeGoal goal) =>
    programs.where((p) => p.goals.contains(goal)).toList();

/// What a finished session adds to the day.
class SessionResult {
  const SessionResult({
    required this.program,
    required this.seconds,
    required this.kcal,
    required this.avgBpm,
    required this.peakBpm,
    required this.blocks,
  });

  final Program program;
  final int seconds;
  final int kcal;
  final int avgBpm;
  final int peakBpm;
  final int blocks;

  int get minutes => (seconds / 60).ceil();
}

/// Today's totals behind the three rings.
class DayStats {
  const DayStats({
    required this.kcal,
    required this.minutes,
    required this.steps,
  });

  final int kcal;
  final int minutes;
  final int steps;

  static const int kcalGoal = 600;
  static const int minutesGoal = 30;
  static const int stepsGoal = 10000;

  double get move => kcal / kcalGoal;
  double get train => minutes / minutesGoal;
  double get walk => steps / stepsGoal;

  DayStats add(SessionResult r) => DayStats(
    kcal: kcal + r.kcal,
    minutes: minutes + r.minutes,
    steps: steps + r.minutes * 120,
  );
}

class ForgeStore {
  const ForgeStore._();

  static const String athlete = 'Jordan Hayes';
  static const String initials = 'JH';

  /// Close to every goal, so one session closes all three rings.
  static const DayStats _morning = DayStats(
    kcal: 566,
    minutes: 27,
    steps: 9650,
  );

  /// Training minutes Monday → Sunday; the last entry is today.
  static const List<int> _week = [42, 0, 55, 38, 61, 24];

  static final ValueNotifier<ForgeGoal> goal = ValueNotifier(ForgeGoal.muscle);
  static final ValueNotifier<DayStats> today = ValueNotifier(_morning);
  static final ValueNotifier<List<SessionResult>> history = ValueNotifier(
    const [],
  );
  static final ValueNotifier<int> streak = ValueNotifier(11);

  static List<int> get week => [..._week, today.value.minutes];

  static void complete(SessionResult r) {
    final first = history.value.isEmpty;
    today.value = today.value.add(r);
    history.value = [r, ...history.value];
    if (first) streak.value += 1;
  }

  static void reset() {
    goal.value = ForgeGoal.muscle;
    today.value = _morning;
    history.value = const [];
    streak.value = 11;
  }
}
