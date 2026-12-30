import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'beauty_style.dart';
import 'product_model.dart';

class _Option {
  const _Option(this.icon, this.label, this.detail, this.scores);

  final IconData icon;
  final String label;
  final String detail;
  final Map<SkinType, int> scores;
}

class _Question {
  const _Question(this.title, this.subtitle, this.options);

  final String title;
  final String subtitle;
  final List<_Option> options;
}

const _questions = [
  _Question(
    'How does your skin feel a few hours after cleansing?',
    'Think of a normal day, without any products on.',
    [
      _Option(
        Icons.water_drop_outlined,
        'Tight or flaky',
        'It feels like it needs moisture',
        {SkinType.dry: 3},
      ),
      _Option(
        Icons.light_mode_outlined,
        'Shiny all over',
        'Oil shows up quickly',
        {SkinType.oily: 3},
      ),
      _Option(
        Icons.contrast_rounded,
        'Oily T-zone, dry cheeks',
        'A bit of both',
        {SkinType.combination: 3},
      ),
      _Option(
        Icons.sentiment_satisfied_alt_rounded,
        'Comfortable',
        'Neither tight nor oily',
        {SkinType.normal: 3},
      ),
    ],
  ),
  _Question(
    'When do you notice shine during the day?',
    'Pick the one that sounds most like you.',
    [
      _Option(
        Icons.do_not_disturb_on_outlined,
        'Almost never',
        'My skin stays matte',
        {SkinType.dry: 2, SkinType.normal: 1},
      ),
      _Option(
        Icons.face_outlined,
        'Nose and forehead',
        'Only around the T-zone',
        {SkinType.combination: 2},
      ),
      _Option(
        Icons.wb_sunny_outlined,
        'Everywhere by midday',
        'I reach for blotting paper',
        {SkinType.oily: 2},
      ),
      _Option(Icons.schedule_rounded, 'Now and then', 'A little on warm days', {
        SkinType.normal: 2,
      }),
    ],
  ),
  _Question(
    'How does your skin react to new products?',
    'Redness, stinging or breakouts all count.',
    [
      _Option(
        Icons.local_fire_department_outlined,
        'Often red or itchy',
        'I have to patch test everything',
        {SkinType.sensitive: 6},
      ),
      _Option(
        Icons.bolt_outlined,
        'Sometimes it stings',
        'Strong actives can be too much',
        {SkinType.sensitive: 2},
      ),
      _Option(
        Icons.bubble_chart_outlined,
        'I break out easily',
        'Heavy creams clog my pores',
        {SkinType.oily: 1, SkinType.combination: 1},
      ),
      _Option(
        Icons.verified_outlined,
        'Rarely any reaction',
        'My skin handles most things',
        {SkinType.normal: 1},
      ),
    ],
  ),
];

/// Three questions → a short "analyzing" beat → the reveal.
///
/// The result is saved to [BeautyStore.skin] as soon as it is revealed, so
/// the catalog, match scores and profile all update behind the sheet.
/// Pops with `true` when the shopper taps "Shop for my skin".
class SkinQuizScreen extends StatefulWidget {
  const SkinQuizScreen({super.key});

  @override
  State<SkinQuizScreen> createState() => _SkinQuizScreenState();
}

class _SkinQuizScreenState extends State<SkinQuizScreen> {
  final List<int?> _answers = List.filled(_questions.length, null);
  int _step = 0;
  bool _forward = true;
  Timer? _advance;
  SkinType? _result;

  bool get _analyzing => _step == _questions.length;
  bool get _done => _step > _questions.length;

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _choose(int option) {
    setState(() => _answers[_step] = option);
    _advance?.cancel();
    final reduced = BeautyMotion.reduced(context);
    _advance = Timer(
      reduced ? Duration.zero : const Duration(milliseconds: 460),
      () => _go(_step + 1),
    );
  }

  void _go(int step) {
    if (!mounted) return;
    setState(() {
      _forward = step > _step;
      _step = step;
    });
    if (_analyzing) {
      final reduced = BeautyMotion.reduced(context);
      _advance = Timer(
        reduced ? Duration.zero : const Duration(milliseconds: 2100),
        _reveal,
      );
    }
  }

  void _reveal() {
    if (!mounted) return;
    final scores = {for (final t in SkinType.values) t: 0};
    for (var q = 0; q < _questions.length; q++) {
      final a = _answers[q];
      if (a == null) continue;
      _questions[q].options[a].scores.forEach(
        (type, v) => scores[type] = scores[type]! + v,
      );
    }
    // Highest score wins; ties fall back to the enum order (normal first).
    final result = SkinType.values.reduce(
      (best, t) => scores[t]! > scores[best]! ? t : best,
    );
    BeautyStore.skin.value = result;
    setState(() {
      _result = result;
      _forward = true;
      _step = _questions.length + 1;
    });
  }

  void _back() {
    _advance?.cancel();
    if (_step == 0 || _done) {
      Navigator.of(context).maybePop(_done);
    } else if (!_analyzing) {
      _go(_step - 1);
    }
  }

  void _retake() {
    setState(() {
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
      _forward = false;
      _step = 0;
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = _done || _analyzing
        ? 1.0
        : (_step + (_answers[_step] != null ? 1 : 0)) / _questions.length;
    return Scaffold(
      backgroundColor: BeautyPalette.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              child: Row(
                children: [
                  BeautyIconButton(
                    key: const ValueKey('quiz-back'),
                    icon: _step == 0 || _done
                        ? Icons.close_rounded
                        : Icons.arrow_back_rounded,
                    semanticLabel: _step == 0 || _done ? 'Close' : 'Back',
                    onTap: _analyzing ? null : _back,
                  ),
                  const Expanded(
                    child: Text(
                      'Skin Quiz',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: BeautyPalette.ink,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: AnimatedSwitcher(
                      duration: BeautyMotion.quick,
                      child: Text(
                        _done
                            ? ''
                            : _analyzing
                            ? '…'
                            : '${_step + 1}/${_questions.length}',
                        key: ValueKey(_step),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: BeautyPalette.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: _ProgressBar(value: progress),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 520),
                switchInCurve: BeautyMotion.emphasized,
                switchOutCurve: Curves.easeIn,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(_step);
                  final dir = _forward ? 1.0 : -1.0;
                  return FadeTransition(
                    opacity: CurvedAnimation(
                      parent: animation,
                      curve: incoming
                          ? const Interval(0.3, 1)
                          : const Interval(0.55, 1),
                    ),
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset((incoming ? 0.22 : -0.22) * dir, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _done
                      ? _ResultView(
                          skin: _result!,
                          onShop: () => Navigator.of(context).pop(true),
                          onRetake: _retake,
                        )
                      : _analyzing
                      ? const _AnalyzingView()
                      : _QuestionView(
                          index: _step,
                          question: _questions[_step],
                          selected: _answers[_step],
                          onChoose: _choose,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: BeautyPalette.field,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: BeautyMotion.reduced(context)
            ? Duration.zero
            : const Duration(milliseconds: 600),
        curve: BeautyMotion.emphasized,
        builder: (context, v, _) => FractionallySizedBox(
          widthFactor: v.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              gradient: BeautyPalette.roseGradient,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: BeautyPalette.rose.withValues(alpha: 0.35),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.index,
    required this.question,
    required this.selected,
    required this.onChoose,
  });

  final int index;
  final _Question question;
  final int? selected;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 26, 18, 24),
      children: [
        Text(
          'QUESTION ${index + 1}',
          style: const TextStyle(
            fontSize: 12,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w800,
            color: BeautyPalette.roseDeep,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          question.title,
          key: const ValueKey('quiz-question'),
          style: const TextStyle(
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: BeautyPalette.ink,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          question.subtitle,
          style: const TextStyle(fontSize: 14, color: BeautyPalette.muted),
        ),
        const SizedBox(height: 22),
        for (final (i, o) in question.options.indexed)
          BeautyEntrance(
            delay: Duration(milliseconds: 160 + 70 * i),
            child: _OptionCard(
              key: ValueKey('quiz-option-$i'),
              option: o,
              selected: selected == i,
              dimmed: selected != null && selected != i,
              onTap: () => onChoose(i),
            ),
          ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final _Option option;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        selected: selected,
        child: BeautyPressable(
          onTap: onTap,
          scale: 0.97,
          child: AnimatedOpacity(
            duration: BeautyMotion.medium,
            opacity: dimmed ? 0.55 : 1,
            child: AnimatedContainer(
              duration: BeautyMotion.medium,
              curve: BeautyMotion.emphasized,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              decoration: BoxDecoration(
                color: selected ? BeautyPalette.blush : BeautyPalette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? BeautyPalette.rose : BeautyPalette.line,
                  width: selected ? 1.6 : 1,
                ),
                boxShadow: [
                  if (selected)
                    BoxShadow(
                      color: BeautyPalette.rose.withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                ],
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: BeautyMotion.medium,
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : BeautyPalette.blush,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      option.icon,
                      size: 22,
                      color: BeautyPalette.roseDeep,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.label,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: BeautyPalette.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          option.detail,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: BeautyPalette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 380),
                    curve: BeautyMotion.pop,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        gradient: BeautyPalette.roseGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsing rings and rotating status lines while the "analysis" runs.
class _AnalyzingView extends StatefulWidget {
  const _AnalyzingView();

  @override
  State<_AnalyzingView> createState() => _AnalyzingViewState();
}

class _AnalyzingViewState extends State<_AnalyzingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  static const _lines = [
    'Reading your answers…',
    'Mapping your skin profile…',
    'Matching products for you…',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (BeautyMotion.reduced(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final line = math.min(
          (_c.value * _lines.length).floor(),
          _lines.length - 1,
        );
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(
                painter: _ScanPainter(_c.value),
                child: const Center(
                  child: CircleAvatar(
                    radius: 58,
                    backgroundColor: BeautyPalette.blush,
                    backgroundImage: beautyAvatar,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 24,
              child: AnimatedSwitcher(
                duration: BeautyMotion.medium,
                transitionBuilder: (child, a) {
                  // Outgoing line clears out before the next one rises in,
                  // so the two never sit on top of each other.
                  final incoming = child.key == ValueKey(line);
                  return FadeTransition(
                    opacity: CurvedAnimation(
                      parent: a,
                      curve: incoming
                          ? const Interval(0.45, 1)
                          : const Interval(0.6, 1),
                    ),
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(0, incoming ? 0.6 : -0.6),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _lines[line],
                  key: ValueKey(line),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: BeautyPalette.ink,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This only takes a moment',
              style: TextStyle(fontSize: 13, color: BeautyPalette.muted),
            ),
          ],
        );
      },
    );
  }
}

class _ScanPainter extends CustomPainter {
  _ScanPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    // Three ripples expanding out of the portrait.
    for (var i = 0; i < 3; i++) {
      final p = (t * 2 + i / 3) % 1;
      canvas.drawCircle(
        c,
        64 + 44 * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = BeautyPalette.rose.withValues(alpha: 0.45 * (1 - p)),
      );
    }
    // Rotating scan arc.
    final r = Rect.fromCircle(center: c, radius: 72);
    canvas.drawArc(
      r,
      t * math.pi * 4,
      math.pi * 0.7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          transform: GradientRotation(t * math.pi * 4),
          colors: [BeautyPalette.rose.withValues(alpha: 0), BeautyPalette.rose],
          stops: const [0, 0.35],
        ).createShader(r),
    );
    // Progress ring.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 86),
      -math.pi / 2,
      math.pi * 2 * Curves.easeInOut.transform(t),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = BeautyPalette.mauve.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant _ScanPainter old) => old.t != t;
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.skin,
    required this.onShop,
    required this.onRetake,
  });

  final SkinType skin;
  final VoidCallback onShop;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final picks =
        beautyProducts.where((p) => p.skinTypes.contains(skin)).toList()
          ..sort((a, b) => b.rating.compareTo(a.rating));
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 26, 18, 24),
      children: [
        Center(
          child: BeautyEntrance(
            scaleFrom: 0.4,
            offset: 0,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                gradient: BeautyPalette.roseGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: BeautyPalette.rose.withValues(alpha: 0.4),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.spa_rounded,
                size: 50,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const BeautyEntrance(
          delay: Duration(milliseconds: 160),
          child: Text(
            'YOUR SKIN TYPE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w800,
              color: BeautyPalette.muted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        BeautyEntrance(
          delay: const Duration(milliseconds: 240),
          scaleFrom: 0.85,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (r) => BeautyPalette.roseGradient.createShader(r),
            child: Text(
              '${skin.label} Skin',
              key: const ValueKey('quiz-result'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        BeautyEntrance(
          delay: const Duration(milliseconds: 320),
          child: Text(
            skin.summary,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.55,
              color: Color(0xFF6E6170),
            ),
          ),
        ),
        const SizedBox(height: 26),
        const BeautyEntrance(
          delay: Duration(milliseconds: 400),
          child: Text(
            'Top picks for you',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: BeautyPalette.ink,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 176,
          child: Row(
            children: [
              for (final (i, p) in picks.take(3).indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: BeautyEntrance(
                    delay: Duration(milliseconds: 480 + 90 * i),
                    offset: 30,
                    child: _PickCard(product: p, skin: skin, index: i),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        BeautyEntrance(
          delay: const Duration(milliseconds: 760),
          child: BeautyPressable(
            key: const ValueKey('quiz-shop'),
            onTap: onShop,
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: BeautyPalette.roseGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: BeautyPalette.rose.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Text(
                'Shop for my skin',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            key: const ValueKey('quiz-retake'),
            onPressed: onRetake,
            child: const Text(
              'Retake quiz',
              style: TextStyle(
                color: BeautyPalette.roseDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.product,
    required this.skin,
    required this.index,
  });

  final ProductModel product;
  final SkinType skin;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      decoration: BoxDecoration(
        color: product.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Expanded(
            child: BeautySheen(
              phase: index * 0.12,
              period: const Duration(milliseconds: 3200),
              child: beautyImage(product.image),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BeautyPalette.ink,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${product.matchFor(skin)}% match',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: BeautyPalette.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the quiz; resolves `true` if the shopper chose to shop the result.
Future<bool> openSkinQuiz(BuildContext context) async {
  final shop = await Navigator.of(context)
      .push<bool>(beautyRoute(const SkinQuizScreen()));
  return shop ?? false;
}

/// Small entry point used in the catalog.
class SkinQuizPrompt extends StatelessWidget {
  const SkinQuizPrompt({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BeautyPressable(
      key: const ValueKey('beauty-quiz-prompt'),
      onTap: onTap,
      scale: 0.97,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              size: 14,
              color: BeautyPalette.roseDeep,
            ),
            SizedBox(width: 5),
            Text(
              'Skin quiz',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: BeautyPalette.roseDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
