import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'weather_data.dart';
import 'weather_effects.dart';
import 'weather_style.dart';
import 'weather_widgets.dart';

/// Hero tag shared by the intro artwork and the forecast card artwork.
const String weatherHeroTag = 'weather-hero-icon';

/// Forecast screen. Selecting an hour re-skins the whole screen: sky
/// gradient, live effects, temperature, artwork, gauges and chart marker.
class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen>
    with SingleTickerProviderStateMixin {
  static const _tabs = ['Today', 'Tomorrow', 'Next 7 Days'];
  static const double _hourCardExtent = 78;

  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: WeatherMotion.ambientLoop,
  );
  final ScrollController _hourScroll = ScrollController();

  int _tab = 0;
  int _direction = 1;
  final List<int> _selected = [0, 0];
  int _refreshCount = 0;

  List<HourForecast> get _hours =>
      _tab == 1 ? WeatherSampleData.tomorrow : WeatherSampleData.today;

  /// The 7-day tab keeps showing today's selected hour up top.
  HourForecast get _current =>
      _tab == 1 ? _hours[_selected[1]] : WeatherSampleData.today[_selected[0]];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WeatherMotion.reduced(context)) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    _hourScroll.dispose();
    super.dispose();
  }

  void _selectHour(int index) {
    final slot = _tab == 1 ? 1 : 0;
    if (_selected[slot] == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selected[slot] = index);
    _centerHour(index);
  }

  void _centerHour(int index) {
    if (!_hourScroll.hasClients) return;
    final viewport = _hourScroll.position.viewportDimension;
    final target = (index * _hourCardExtent - (viewport - 70) / 2).clamp(
      0.0,
      _hourScroll.position.maxScrollExtent,
    );
    _hourScroll.animateTo(
      target,
      duration: const Duration(milliseconds: 520),
      curve: WeatherMotion.emphasized,
    );
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    HapticFeedback.selectionClick();
    setState(() {
      _direction = index > _tab ? 1 : -1;
      _tab = index;
    });
  }

  void _refresh() {
    HapticFeedback.lightImpact();
    setState(() => _refreshCount++);
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return Scaffold(
      backgroundColor: WeatherPalette.base,
      body: Stack(
        children: [
          Positioned.fill(
            child: WeatherSky(
              condition: current.condition,
              night: current.isNight,
              ambient: _ambient,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 18),
                    _buildHeroCard(current),
                    const SizedBox(height: 14),
                    WeatherEntrance(
                      delay: const Duration(milliseconds: 380),
                      child: _buildMetrics(current),
                    ),
                    const SizedBox(height: 20),
                    WeatherEntrance(
                      delay: const Duration(milliseconds: 480),
                      child: WeatherSegments(
                        tabs: _tabs,
                        active: _tab,
                        onChanged: _selectTab,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTabContent(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final now = DateTime.now();
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', //
      'Friday', 'Saturday', 'Sunday',
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final date =
        '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    return WeatherEntrance(
      offsetY: -12,
      child: Row(
        children: [
          _GlassIconButton(
            key: const ValueKey('weather-back'),
            icon: Icons.arrow_back_rounded,
            label: 'Back',
            onTap: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: WeatherPalette.sun,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        WeatherSampleData.city,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: WeatherPalette.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: WeatherPalette.textMuted,
                  ),
                ),
              ],
            ),
          ),
          AnimatedRotation(
            turns: _refreshCount.toDouble(),
            duration: const Duration(milliseconds: 700),
            curve: WeatherMotion.emphasized,
            child: _GlassIconButton(
              key: const ValueKey('weather-refresh'),
              icon: Icons.refresh_rounded,
              label: 'Refresh forecast',
              onTap: _refresh,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(HourForecast current) {
    final today = WeatherSampleData.week.first;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
      decoration: WeatherPalette.glass(radius: 30, alpha: 0.09),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ConditionChip(condition: current.condition),
                const SizedBox(height: 4),
                // Temperature counts up on arrival and between hours.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: current.temp.toDouble()),
                  duration: const Duration(milliseconds: 1000),
                  curve: WeatherMotion.emphasized,
                  builder: (context, v, _) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${v.round()}',
                          key: const ValueKey('weather-current-temp'),
                          style: const TextStyle(
                            fontSize: 84,
                            height: 1.05,
                            fontWeight: FontWeight.w300,
                            color: WeatherPalette.textPrimary,
                            letterSpacing: -3,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            '°F',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: WeatherPalette.sun,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  'Feels like ${current.feelsLike}°  ·  '
                  'H ${today.max}°  L ${today.min}°',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: WeatherPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 150,
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                SunGlow(
                  strength: current.condition.sunGlow,
                  clock: _ambient,
                  size: 190,
                ),
                AnimatedBuilder(
                  animation: _ambient,
                  builder: (context, child) => Transform.translate(
                    // Two gentle bobs per ambient loop.
                    offset: Offset(
                      0,
                      math.sin(_ambient.value * 2 * math.pi * 2) * 5,
                    ),
                    child: child,
                  ),
                  child: Hero(
                    tag: weatherHeroTag,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 560),
                      switchInCurve: WeatherMotion.pop,
                      switchOutCurve: WeatherMotion.accelerate,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween(
                              begin: 0.55,
                              end: 1.0,
                            ).animate(animation),
                            child: RotationTransition(
                              turns: Tween(
                                begin: -0.08,
                                end: 0.0,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(current.condition),
                        child: weatherImage(current.condition.asset, size: 142),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetrics(HourForecast current) {
    return Row(
      children: [
        Expanded(
          child: WindTile(mph: current.windMph, degrees: current.windDeg),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GaugeTile(
            label: 'Humidity',
            value: current.humidity,
            color: WeatherPalette.cool,
            icon: Icons.water_drop_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GaugeTile(
            label: 'Rain',
            value: current.rainChance,
            color: WeatherPalette.rain,
            icon: Icons.umbrella_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 460),
      reverseDuration: const Duration(milliseconds: 240),
      switchInCurve: WeatherMotion.emphasized,
      switchOutCurve: WeatherMotion.accelerate,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey('weather-tab-content-$_tab');
        final opacity = CurvedAnimation(
          parent: animation,
          curve: incoming ? const Interval(0.25, 1) : const Interval(0.5, 1),
        );
        return IgnorePointer(
          ignoring: !incoming,
          child: FadeTransition(
            opacity: opacity,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset((incoming ? 0.18 : -0.18) * _direction, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey('weather-tab-content-$_tab'),
        child: _tab == 2 ? _buildWeek() : _buildHourly(),
      ),
    );
  }

  Widget _buildHourly() {
    final hours = _hours;
    final selected = _selected[_tab == 1 ? 1 : 0];
    return Column(
      children: [
        SizedBox(
          height: 124,
          child: ListView.builder(
            controller: _hourScroll,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            itemCount: hours.length,
            itemExtent: _hourCardExtent,
            itemBuilder: (context, i) => Align(
              alignment: Alignment.centerLeft,
              child: WeatherEntrance(
                delay: Duration(milliseconds: 120 + 55 * i),
                offsetY: 26,
                child: HourCard(
                  key: ValueKey('weather-hour-$i'),
                  hour: hours[i],
                  selected: i == selected,
                  onTap: () => _selectHour(i),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        WeatherEntrance(
          delay: const Duration(milliseconds: 260),
          child: Container(
            height: 156,
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
            decoration: WeatherPalette.glass(radius: 24, alpha: 0.06),
            child: TemperatureChart(
              // Re-draws when the data set changes or on refresh.
              key: ValueKey('weather-chart-$_tab-$_refreshCount'),
              hours: hours,
              selected: selected,
            ),
          ),
        ),
        const SizedBox(height: 12),
        WeatherEntrance(
          delay: const Duration(milliseconds: 340),
          child: SunPathCard(hourLabel: hours[selected].time),
        ),
      ],
    );
  }

  Widget _buildWeek() {
    final days = WeatherSampleData.week;
    final weekMin = days.map((d) => d.min).reduce(math.min);
    final weekMax = days.map((d) => d.max).reduce(math.max);
    return Container(
      key: const ValueKey('weather-week'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: WeatherPalette.glass(radius: 24, alpha: 0.06),
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++)
            WeatherEntrance(
              delay: Duration(milliseconds: 120 + 60 * i),
              offsetY: 14,
              child: DayRow(
                day: days[i],
                weekMin: weekMin,
                weekMax: weekMax,
                index: i,
              ),
            ),
        ],
      ),
    );
  }
}

class _ConditionChip extends StatelessWidget {
  const _ConditionChip({required this.condition});

  final WeatherCondition condition;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: WeatherMotion.standard,
      switchInCurve: WeatherMotion.emphasized,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.6),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Container(
        key: ValueKey(condition),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: WeatherPalette.sun.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: WeatherPalette.sun.withValues(alpha: 0.35)),
        ),
        child: Text(
          condition.label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: WeatherPalette.sun,
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: WeatherPressable(
        semanticLabel: label,
        onTap: onTap,
        scaleDown: 0.9,
        child: Container(
          width: 44,
          height: 44,
          decoration: WeatherPalette.glass(radius: 15, alpha: 0.1),
          child: Icon(icon, color: WeatherPalette.textPrimary, size: 21),
        ),
      ),
    );
  }
}
