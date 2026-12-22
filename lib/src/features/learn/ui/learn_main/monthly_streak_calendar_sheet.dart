import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/streak_fire_ring.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/streak_flame_icon.dart';
import 'package:my_reviewer/src/features/learn/utils/streak_calculator.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class MonthlyStreakCalendarSheet extends StatefulWidget {
  const MonthlyStreakCalendarSheet({
    super.key,
    required this.initialSelectedDay,
  });

  final String initialSelectedDay;

  static Future<void> show(BuildContext context, {String? initialSelectedDay}) {
    final resolvedDay = initialSelectedDay ?? QuizDay.today();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) =>
          MonthlyStreakCalendarSheet(initialSelectedDay: resolvedDay),
    );
  }

  @override
  State<MonthlyStreakCalendarSheet> createState() =>
      _MonthlyStreakCalendarSheetState();
}

class _MonthlyStreakCalendarSheetState
    extends State<MonthlyStreakCalendarSheet> {
  final QuizActivityRepository _activityRepo = getIt<QuizActivityRepository>();

  late DateTime _displayedMonth;
  late String _selectedDay;
  late Stream<List<DailyQuizActivity>> _monthActivityStream;

  @override
  void initState() {
    super.initState();
    final initialDate = QuizDay.parse(widget.initialSelectedDay);
    _displayedMonth = DateTime(initialDate.year, initialDate.month, 1);
    _selectedDay = widget.initialSelectedDay;
    _monthActivityStream = _buildMonthStream(_displayedMonth);
  }

  Stream<List<DailyQuizActivity>> _buildMonthStream(DateTime month) {
    final totalDays = _daysInMonth(month);
    final fromDay = _formatDay(DateTime(month.year, month.month, 1));
    final toDay = _formatDay(DateTime(month.year, month.month, totalDays));
    return _activityRepo.watchDailyActivity(fromDay: fromDay, toDay: toDay);
  }

  void _changeMonth(int deltaMonths) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + deltaMonths,
        1,
      );
      _monthActivityStream = _buildMonthStream(_displayedMonth);
    });
  }

  String _formatDay(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int _daysInMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 0).day;

  bool get _canGoNextMonth {
    final now = QuizDay.parse(QuizDay.today());
    return _displayedMonth.year < now.year ||
        (_displayedMonth.year == now.year && _displayedMonth.month < now.month);
  }

  @override
  Widget build(BuildContext context) {
    final dailyGoal = context.select<SettingsController, int>(
      (c) => c.dailyGoal,
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.main.progress;

    final totalDays = _daysInMonth(_displayedMonth);
    final toDay = _formatDay(
      DateTime(_displayedMonth.year, _displayedMonth.month, totalDays),
    );
    final today = QuizDay.today();
    final monthLabel = DateFormat.yMMMM().format(_displayedMonth);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return StreamBuilder<List<DailyQuizActivity>>(
          stream: _monthActivityStream,
          builder: (context, snapshot) {
            final activities = snapshot.data ?? const <DailyQuizActivity>[];
            final byDay = {for (final a in activities) a.day: a};

            final goalDaysCount = dailyGoal <= 0
                ? 0
                : activities.where((a) => a.answered >= dailyGoal).length;
            final totalPracticed = activities.fold<int>(
              0,
              (sum, a) => sum + a.answered,
            );
            final monthStreak = StreakCalculator.calculateFromActivities(
              activities,
              dailyGoal: dailyGoal,
              today: toDay.compareTo(today) < 0 ? toDay : today,
            );

            final firstWeekday = DateTime(
              _displayedMonth.year,
              _displayedMonth.month,
              1,
            ).weekday; // 1 = Mon .. 7 = Sun
            final leadingBlanks = firstWeekday - 1;
            final cellCount = leadingBlanks + totalDays;

            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppPadding.all,
                0,
                AppPadding.all,
                AppPadding.all,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: t.common.actions.close,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        monthLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: strings.previousMonth,
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => _changeMonth(-1),
                    ),
                    IconButton(
                      tooltip: strings.nextMonth,
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: _canGoNextMonth ? () => _changeMonth(1) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MonthMetricTile(
                        label: strings.goalDaysLabel,
                        value: '$goalDaysCount',
                        leading: StreakFlameIcon(
                          isLit: goalDaysCount > 0,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MonthMetricTile(
                        label: strings.practicedLabel,
                        value: '$totalPracticed',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MonthMetricTile(
                        label: strings.bestRunLabel,
                        value: '${monthStreak.bestStreak}d',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (final label in strings.weekdays)
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 4,
                    mainAxisExtent: 44,
                  ),
                  itemCount: cellCount,
                  itemBuilder: (context, index) {
                    if (index < leadingBlanks) {
                      return const SizedBox.shrink();
                    }

                    final dayNumber = index - leadingBlanks + 1;
                    final dayKey = _formatDay(
                      DateTime(
                        _displayedMonth.year,
                        _displayedMonth.month,
                        dayNumber,
                      ),
                    );
                    final activity =
                        byDay[dayKey] ?? DailyQuizActivity.empty(dayKey);
                    final isFuture = dayKey.compareTo(today) > 0;
                    final isSelected = dayKey == _selectedDay;
                    final isToday = dayKey == today;
                    final progress = dailyGoal <= 0
                        ? 0.0
                        : (activity.answered / dailyGoal).clamp(0.0, 1.0);
                    final goalMet =
                        !isFuture &&
                        dailyGoal > 0 &&
                        activity.answered >= dailyGoal;

                    return Opacity(
                      key: ValueKey(dayKey),
                      opacity: isFuture ? 0.38 : 1.0,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: isFuture
                            ? null
                            : () => setState(() => _selectedDay = dayKey),
                        child: Container(
                          decoration: isSelected
                              ? BoxDecoration(
                                  color: colorScheme.secondaryContainer,
                                  shape: BoxShape.circle,
                                )
                              : null,
                          alignment: Alignment.center,
                          child: StreakFireRing(
                            progress: progress,
                            hasActiveStreak: goalMet,
                            size: 32,
                            strokeWidth: 3,
                            innerPadding: 4,
                            child: Text(
                              '$dayNumber',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: isToday || goalMet || isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? colorScheme.onSecondaryContainer
                                    : isToday
                                    ? colorScheme.primary
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 24),
                _SelectedDayDetails(
                  day: _selectedDay,
                  activity:
                      byDay[_selectedDay] ??
                      DailyQuizActivity.empty(_selectedDay),
                  dailyGoal: dailyGoal,
                  activityRepo: _activityRepo,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MonthMetricTile extends StatelessWidget {
  const _MonthMetricTile({
    required this.label,
    required this.value,
    this.leading,
  });

  final String label;
  final String value;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 4)],
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedDayDetails extends StatefulWidget {
  const _SelectedDayDetails({
    required this.day,
    required this.activity,
    required this.dailyGoal,
    required this.activityRepo,
  });

  final String day;
  final DailyQuizActivity activity;
  final int dailyGoal;
  final QuizActivityRepository activityRepo;

  @override
  State<_SelectedDayDetails> createState() => _SelectedDayDetailsState();
}

class _SelectedDayDetailsState extends State<_SelectedDayDetails> {
  late Stream<List<AttemptDayEntry>> _attemptsStream;

  @override
  void initState() {
    super.initState();
    _attemptsStream = widget.activityRepo.watchAttemptsOnDay(widget.day);
  }

  @override
  void didUpdateWidget(covariant _SelectedDayDetails oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day ||
        oldWidget.activityRepo != widget.activityRepo) {
      _attemptsStream = widget.activityRepo.watchAttemptsOnDay(widget.day);
    }
  }

  String _formatDuration(int timeMs) {
    final totalSeconds = (timeMs / 1000).round();
    if (totalSeconds < 60) {
      return '${math.max(1, totalSeconds)}s';
    }
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return seconds == 0 ? '${minutes}m' : '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.main.progress;
    final formattedDate = DateFormat.yMMMd().format(QuizDay.parse(widget.day));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                formattedDate,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              strings.answeredSummary(
                answered: widget.activity.answered,
                goal: widget.dailyGoal,
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        StreamBuilder<List<AttemptDayEntry>>(
          stream: _attemptsStream,
          builder: (context, snapshot) {
            final entries = snapshot.data ?? const <AttemptDayEntry>[];
            if (entries.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  strings.noActivityOnDay,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }

            return Column(
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      tileColor: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        entry.attempt.mode == AttemptMode.flashcards
                            ? Icons.style_outlined
                            : Icons.quiz_outlined,
                      ),
                      title: Text(
                        entry.deck?.name ?? t.learn.flashcards.defaultTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        entry.attempt.mode == AttemptMode.flashcards
                            ? strings.flashcardSessionCount(
                                count: entry.answered,
                              )
                            : strings.quizSessionScore(
                                correct: entry.correct,
                                total: entry.scoredCount,
                              ),
                      ),
                      trailing: entry.timeMs > 0
                          ? Text(
                              _formatDuration(entry.timeMs),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
