import 'dart:math' as math;

import '../../progress/presentation/account_badge.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ads.dart';
import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/polish.dart';
import '../../progress/application/progress_service.dart';
import '../domain/stats.dart';

final statsProvider = FutureProvider<StudyStats>((ref) async {
  // Recompute whenever progress changes (a session was saved). The screen
  // also refreshes it when the app comes back, so "today" rolls over.
  await ref.watch(progressProvider.future);
  final rows = await ref.read(databaseProvider).completedFocusSessions();
  return StudyStats.compute([
    for (final r in rows)
      CompletedFocus(endedAt: r.endedAt, minutes: r.creditedMinutes),
  ], ref.read(clockProvider)());
});

/// Recomputes the stats when the app comes back to the front, so a day that
/// ended while it sat in the background shows as a new day.
class _RefreshOnResume extends ConsumerStatefulWidget {
  const _RefreshOnResume({required this.child});
  final Widget child;

  @override
  ConsumerState<_RefreshOnResume> createState() => _RefreshOnResumeState();
}

class _RefreshOnResumeState extends ConsumerState<_RefreshOnResume> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: () => ref.invalidate(statsProvider));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _RefreshOnResume(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final stats = ref.watch(statsProvider);
    final today = ref.read(clockProvider)();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabStats),
        actions: [
          IconButton(
            tooltip: l.leaderboard,
            onPressed: () => context.push('/leaderboard'),
            icon: const Text('🏆', style: TextStyle(fontSize: 22)),
          ),
          const AccountBadge(),
          const SizedBox(width: 12),
        ],
      ),
      body: stats.when(
        loading: () => Center(child: Text(l.loading)),
        error: (_, _) => Center(child: Text(l.errorGeneric)),
        data: (s) => ListView(
          // Room for the translucent tab bar drawn over the body.
          padding:
              const EdgeInsets.fromLTRB(16, 8, 16, 16) +
              EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          children: [
            _StreakHero(stats: s),
            const SizedBox(height: 12),
            _TileGrid(stats: s),
            const SizedBox(height: 20),
            if (s.sessionCount == 0)
              const _EmptyState()
            else ...[
              _Section(
                title: l.last7Days,
                child: _WeekChart(values: s.last7Days, today: today),
              ),
              _Section(
                title: l.statsCalendar,
                child: _Calendar(stats: s, today: today),
              ),
              _Section(
                title: l.statsHours,
                child: _HourChart(values: s.byHour),
              ),
            ],
            // At the very end, out of the way.
            const AdBanner(padding: EdgeInsets.only(top: 16)),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ hero

class _StreakHero extends StatelessWidget {
  const _StreakHero({required this.stats});
  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final studiedToday = stats.todayMinutes > 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(AppColors.sage, Colors.white, 0.15)!,
            AppColors.sage,
            Color.lerp(AppColors.sage, Colors.black, 0.2)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.sage.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          _Flame(lit: stats.currentStreak > 0),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.statsStreak.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    fontSize: 12,
                  ),
                ),
                CountUp(
                  value: stats.currentStreak,
                  format: l.days,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.statsStreakHint(stats.longestStreak),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    studiedToday ? l.statsStreakToday : l.statsKeepGoing,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
}

/// A drawn flame that flickers gently when the streak is alive.
class _Flame extends StatefulWidget {
  const _Flame({required this.lit});
  final bool lit;

  @override
  State<_Flame> createState() => _FlameState();
}

class _FlameState extends State<_Flame> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.lit && !reduceMotion(context)) {
      _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: 0.14),
    ),
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          CustomPaint(painter: _FlamePainter(widget.lit, _c.value)),
    ),
  );
}

class _FlamePainter extends CustomPainter {
  _FlamePainter(this.lit, this.t);
  final bool lit;
  final double t;

  Path _flame(Offset base, double w, double h, double sway) => Path()
    ..moveTo(base.dx, base.dy)
    ..cubicTo(
      base.dx - w,
      base.dy - h * 0.1,
      base.dx - w * 0.7,
      base.dy - h * 0.65,
      base.dx + sway,
      base.dy - h,
    )
    ..cubicTo(
      base.dx + w * 0.35,
      base.dy - h * 0.6,
      base.dx + w * 1.05,
      base.dy - h * 0.35,
      base.dx,
      base.dy,
    )
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset(size.width / 2, size.height * 0.8);
    final sway = (t - 0.5) * 5;
    final outer = _flame(
      base,
      size.width * 0.3,
      size.height * (0.6 + 0.04 * t),
      sway,
    );
    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: lit
              ? const [Color(0xFFE0533D), Color(0xFFF29A3D), Color(0xFFF7C948)]
              : [Colors.white38, Colors.white24, Colors.white10],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    if (lit) {
      final inner = _flame(
        base,
        size.width * 0.15,
        size.height * (0.32 + 0.04 * (1 - t)),
        -sway * 0.6,
      );
      canvas.drawPath(inner, Paint()..color = const Color(0xFFFFF1C2));
    }
  }

  @override
  bool shouldRepaint(_FlamePainter o) => o.t != t || o.lit != lit;
}

// ------------------------------------------------------------------ tiles

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.stats});
  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = stats;
    final tiles = [
      (Icons.wb_sunny_outlined, l.statsToday, s.todayMinutes, l.minutesShort),
      (Icons.date_range_outlined, l.statsWeek, s.weekMinutes, l.minutesShort),
      (
        Icons.hourglass_bottom_rounded,
        l.statsTotal,
        s.totalMinutes,
        l.minutesShort,
      ),
      (
        Icons.check_circle_outline_rounded,
        l.statsSessions,
        s.sessionCount,
        (int v) => '$v',
      ),
      (
        Icons.emoji_events_outlined,
        l.statsBestDay,
        s.bestDayMinutes,
        l.minutesShort,
      ),
      (
        Icons.show_chart_rounded,
        l.statsAverage,
        s.averagePerActiveDay,
        l.minutesShort,
      ),
    ];
    // The three that matter most as tiles; the rest as one quiet line.
    final muted = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.6);
    return Column(
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.98,
          children: [
            for (final (icon, label, value, format) in tiles.take(3))
              _Tile(icon: icon, label: label, value: value, format: format),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (i, (_, label, value, format)) in tiles.skip(3).indexed)
              Expanded(
                child: Container(
                  decoration: i == 0
                      ? null
                      : BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: muted.withValues(alpha: 0.2),
                            ),
                          ),
                        ),
                  child: Column(
                    children: [
                      Text(
                        format(value),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.value,
    required this.format,
  });
  final IconData icon;
  final String label;
  final int value;
  final String Function(int) format;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: '$label: ${format(value)}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: cs.primary),
            ),
            const Spacer(),
            FittedBox(
              child: CountUp(
                value: value,
                format: format,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ sections

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// The value of the touched mark, shown above a chart.
class _Readout extends StatelessWidget {
  const _Readout(this.text);
  final String? text;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 26,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: text == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(text),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.inverseSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                text!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onInverseSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    ),
  );
}

String _weekdayShort(DateTime d, String lang) => DateFormat.E(lang).format(d);

// ------------------------------------------------------------------ week

class _WeekChart extends StatefulWidget {
  const _WeekChart({required this.values, required this.today});
  final List<int> values;
  final DateTime today;

  @override
  State<_WeekChart> createState() => _WeekChartState();
}

class _WeekChartState extends State<_WeekChart> {
  int? _sel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final v = widget.values;
    final max = math.max(1, v.fold<int>(0, math.max));
    final active = v.where((x) => x > 0).toList();
    final avg = active.isEmpty
        ? 0.0
        : active.reduce((a, b) => a + b) / active.length;
    DateTime day(int i) => DateTime(
      widget.today.year,
      widget.today.month,
      widget.today.day - (v.length - 1 - i),
    );
    const plotH = 130.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Readout(
          _sel == null
              ? null
              : l.statsDayValue(
                  _weekdayShort(day(_sel!), context.lang),
                  v[_sel!],
                ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: plotH,
          child: Stack(
            children: [
              // Average: a dashed guide, labelled at the right.
              if (avg > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: plotH * avg / max - 1,
                  child: CustomPaint(
                    painter: _Dash(cs.onSurfaceVariant.withValues(alpha: 0.45)),
                    size: const Size.fromHeight(1),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < v.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (_) =>
                            setState(() => _sel = _sel == i ? null : i),
                        child: Semantics(
                          label: l.statsDayValue(
                            _weekdayShort(day(i), context.lang),
                            v[i],
                          ),
                          button: true,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: reduceMotion(context) ? 1 : 0,
                                end: 1,
                              ),
                              duration: Duration(milliseconds: 500 + i * 70),
                              curve: Curves.easeOutCubic,
                              builder: (context, t, _) => Container(
                                width: 22,
                                height: math.max(
                                  3,
                                  (plotH - 4) * v[i] / max * t,
                                ),
                                decoration: BoxDecoration(
                                  color: i == v.length - 1 || i == _sel
                                      ? cs.primary
                                      : cs.primary.withValues(alpha: 0.38),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                    bottom: Radius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Container(height: 1, color: cs.outlineVariant),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < v.length; i++)
              Expanded(
                child: Text(
                  _weekdayShort(day(i), context.lang),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: i == v.length - 1
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        if (avg > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              CustomPaint(
                painter: _Dash(cs.onSurfaceVariant.withValues(alpha: 0.6)),
                size: const Size(18, 1),
              ),
              const SizedBox(width: 6),
              Text(
                '${l.statsAverage}: ${l.minutesShort(avg.round())}',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Dash extends CustomPainter {
  _Dash(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset(math.min(x + 4, size.width), 0), p);
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.color != color;
}

// ------------------------------------------------------------------ calendar

/// 12 weeks as columns, Monday on top: one sage hue, light to dark.
class _Calendar extends StatefulWidget {
  const _Calendar({required this.stats, required this.today});
  final StudyStats stats;
  final DateTime today;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  int? _sel;

  static Color shade(ColorScheme cs, int minutes, int max) {
    if (minutes <= 0) return cs.onSurface.withValues(alpha: 0.06);
    final level = (minutes / max * 4).ceil().clamp(1, 4);
    return cs.primary.withValues(
      alpha: const [0.0, 0.3, 0.52, 0.76, 1.0][level],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final lang = context.lang;
    final heat = widget.stats.heatmap;
    final start = widget.stats.heatmapStart!;
    final max = math.max(1, heat.fold<int>(0, math.max));
    DateTime dayAt(int i) => DateTime(start.year, start.month, start.day + i);
    const weeks = StudyStats.heatmapWeeks;
    final label = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: cs.onSurfaceVariant, fontSize: 10);
    return LayoutBuilder(
      builder: (context, box) {
        const dayCol = 28.0, gap = 3.0;
        final cell = math.min(
          22.0,
          (box.maxWidth - dayCol - gap * (weeks - 1)) / weeks,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Readout(
              _sel == null
                  ? null
                  : l.statsDayValue(
                      DateFormat.MMMd(lang).format(dayAt(_sel!)),
                      math.max(0, heat[_sel!]),
                    ),
            ),
            const SizedBox(height: 6),
            // Month names over the first week that starts in each month.
            Row(
              children: [
                const SizedBox(width: dayCol),
                for (var w = 0; w < weeks; w++)
                  SizedBox(
                    width: cell + (w == weeks - 1 ? 0 : gap),
                    child:
                        (w == 0 ||
                            dayAt(w * 7).month != dayAt((w - 1) * 7).month)
                        ? Text(
                            DateFormat.MMM(lang).format(dayAt(w * 7)),
                            style: label,
                            overflow: TextOverflow.visible,
                            softWrap: false,
                          )
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (var d = 0; d < 7; d++)
              Padding(
                padding: EdgeInsets.only(bottom: d == 6 ? 0 : gap),
                child: Row(
                  children: [
                    SizedBox(
                      width: dayCol,
                      child: d.isEven
                          ? Text(_weekdayShort(dayAt(d), lang), style: label)
                          : null,
                    ),
                    for (var w = 0; w < weeks; w++)
                      () {
                        final i = w * 7 + d;
                        final m = heat[i];
                        final isToday = DateUtils.isSameDay(
                          dayAt(i),
                          widget.today,
                        );
                        return Padding(
                          padding: EdgeInsets.only(
                            right: w == weeks - 1 ? 0 : gap,
                          ),
                          child: GestureDetector(
                            onTapDown: m < 0
                                ? null
                                : (_) => setState(
                                    () => _sel = _sel == i ? null : i,
                                  ),
                            child: Container(
                              width: cell,
                              height: cell,
                              decoration: BoxDecoration(
                                color: m < 0
                                    ? Colors.transparent
                                    : shade(cs, m, max),
                                borderRadius: BorderRadius.circular(4),
                                border: isToday || i == _sel
                                    ? Border.all(
                                        color: cs.onSurface.withValues(
                                          alpha: 0.7,
                                        ),
                                        width: 1.5,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }(),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(l.statsLess, style: label),
                const SizedBox(width: 6),
                for (final m in [0, 1, max ~/ 2, max * 3 ~/ 4, max])
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      color: shade(cs, m, max),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                const SizedBox(width: 3),
                Text(l.statsMore, style: label),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ------------------------------------------------------------------ hours

class _HourChart extends StatefulWidget {
  const _HourChart({required this.values});
  final List<int> values;

  @override
  State<_HourChart> createState() => _HourChartState();
}

class _HourChartState extends State<_HourChart> {
  int? _sel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final v = widget.values;
    final max = math.max(1, v.fold<int>(0, math.max));
    final peak = v.indexOf(v.fold<int>(0, math.max));
    const plotH = 90.0;
    final label = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: cs.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Readout(_sel == null ? null : l.statsHourValue(_sel!, v[_sel!])),
        const SizedBox(height: 6),
        SizedBox(
          height: plotH,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var h = 0; h < 24; h++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) =>
                        setState(() => _sel = _sel == h ? null : h),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        height: math.max(2, (plotH - 2) * v[h] / max),
                        decoration: BoxDecoration(
                          color: h == peak || h == _sel
                              ? AppColors.terracotta
                              : cs.primary.withValues(alpha: 0.4),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(height: 1, color: cs.outlineVariant),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final h in [0, 6, 12, 18])
              Expanded(
                child: Text('${h.toString().padLeft(2, '0')}:00', style: label),
              ),
          ],
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ empty

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Image.asset(
            'assets/worlds/zoo/ambient/cat.png',
            height: 110,
            errorBuilder: (_, _, _) => const SizedBox(),
          ),
          const SizedBox(height: 16),
          Text(
            l.statsEmptyTitle,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            l.statsEmptyBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
