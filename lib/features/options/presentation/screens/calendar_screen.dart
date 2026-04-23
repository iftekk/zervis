import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../tasks/domain/models/task_model.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/widgets/task_form_sheet.dart';
import '../providers/calendar_provider.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  bool _activitiesExpanded = true;

  void _showTaskSheet(BuildContext context, [TaskModel? task]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskFormSheet(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewedMonth = ref.watch(viewedMonthProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final allTasks = ref.watch(taskProvider);
    
    final tasksForSelected = allTasks.where((t) =>
            t.date.year == selectedDate.year &&
            t.date.month == selectedDate.month &&
            t.date.day == selectedDate.day).toList();
            
    final datesWithTasks = allTasks
        .map((t) => DateTime(t.date.year, t.date.month, t.date.day))
        .toSet();
        
    final today = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                children: [
                  TextSpan(text: 'ZERVIS ', style: TextStyle(color: Colors.white)),
                  TextSpan(text: 'AI', style: TextStyle(color: AppColors.accentPurple)),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accentPurple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.tune_outlined, color: AppColors.accentPurple, size: 24),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
                onPressed: () {
                  ref.read(viewedMonthProvider.notifier).state = DateTime(
                    viewedMonth.year,
                    viewedMonth.month - 1,
                  );
                },
              ),
              Text(
                DateFormat('MMMM yyyy').format(viewedMonth),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white, size: 28),
                onPressed: () {
                  ref.read(viewedMonthProvider.notifier).state = DateTime(
                    viewedMonth.year,
                    viewedMonth.month + 1,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Day of week headers
          Row(
            children: const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),

          // Calendar grid
          _buildCalendarGrid(viewedMonth, selectedDate, today, datesWithTasks),
          const SizedBox(height: 28),

          // Schedule header
          Text(
            'Schedule for ${DateFormat('MMM d, yyyy').format(selectedDate)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // PP/HP/MP badges
          Row(
            children: [
              _buildMiniBadge(Icons.check_circle_outline, const Color(0xFF22C55E), '0', 'PP'),
              const SizedBox(width: 10),
              _buildMiniBadge(Icons.favorite, const Color(0xFFEF4444), '0', 'HP'),
              const SizedBox(width: 10),
              _buildMiniBadge(Icons.fitness_center, const Color(0xFF8B5CF6), '0', 'MP'),
            ],
          ),
          const SizedBox(height: 20),

          // General Activities section
          _buildActivitiesSection(tasksForSelected),
          const SizedBox(height: 20),

          // Add task button
          GestureDetector(
            onTap: () => _showTaskSheet(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.accentPurple.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentPurple.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.add, color: AppColors.accentPurple, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Add Task',
                    style: TextStyle(
                      color: AppColors.accentPurple,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(
    DateTime viewedMonth,
    DateTime selectedDate,
    DateTime today,
    Set<DateTime> datesWithTasks,
  ) {
    final firstDay = DateTime(viewedMonth.year, viewedMonth.month, 1);
    final lastDay = DateTime(viewedMonth.year, viewedMonth.month + 1, 0);
    final startWeekday = firstDay.weekday % 7; // Sunday = 0

    // Previous month days
    final prevMonth = DateTime(viewedMonth.year, viewedMonth.month, 0);
    final List<_CalendarDay> days = [];

    // Fill leading days from previous month
    for (int i = startWeekday - 1; i >= 0; i--) {
      final d = DateTime(prevMonth.year, prevMonth.month, prevMonth.day - i);
      days.add(_CalendarDay(date: d, isCurrentMonth: false));
    }

    // Current month days
    for (int i = 1; i <= lastDay.day; i++) {
      final d = DateTime(viewedMonth.year, viewedMonth.month, i);
      days.add(_CalendarDay(date: d, isCurrentMonth: true));
    }

    // Fill trailing days
    final remaining = 7 - (days.length % 7);
    if (remaining < 7) {
      for (int i = 1; i <= remaining; i++) {
        final d = DateTime(viewedMonth.year, viewedMonth.month + 1, i);
        days.add(_CalendarDay(date: d, isCurrentMonth: false));
      }
    }

    // Build rows
    final rows = <Widget>[];
    for (int i = 0; i < days.length; i += 7) {
      final week = days.sublist(i, i + 7);
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: week.map((day) {
              final isToday = day.date.year == today.year &&
                  day.date.month == today.month &&
                  day.date.day == today.day;
              final isSelected = day.date.year == selectedDate.year &&
                  day.date.month == selectedDate.month &&
                  day.date.day == selectedDate.day;
              final hasTask = datesWithTasks.contains(
                DateTime(day.date.year, day.date.month, day.date.day),
              );

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    ref.read(selectedDateProvider.notifier).state = day.date;
                  },
                  child: Container(
                    height: 46,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentPurple.withOpacity(0.25)
                          : isToday
                              ? Colors.white.withOpacity(0.06)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.accentPurple.withOpacity(0.4))
                          : isSelected
                              ? Border.all(color: AppColors.accentPurple)
                              : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${day.date.day}',
                          style: TextStyle(
                            color: !day.isCurrentMonth
                                ? AppColors.textTertiary.withOpacity(0.4)
                                : isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.85),
                            fontSize: 15,
                            fontWeight: isToday || isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        if (hasTask)
                          Container(
                            margin: const EdgeInsets.only(top: 3),
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Colors.yellow,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildMiniBadge(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color.withOpacity(0.7), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitiesSection(List<TaskModel> tasks) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _activitiesExpanded = !_activitiesExpanded),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.task_alt, color: Color(0xFF22C55E), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'General Activities',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${tasks.length} task${tasks.length != 1 ? 's' : ''}',
                          style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _activitiesExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary, size: 24),
                  ),
                ],
              ),
            ),
          ),

          // Task list
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _activitiesExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: tasks.isEmpty
                ? const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      'No tasks for this date',
                      style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
                    ),
                  )
                : Column(
                    children: tasks.map((task) => _buildTaskTile(task)).toList(),
                  ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(TaskModel task) {
    final dayStr = DateFormat('MMM').format(task.date);
    final dayNum = task.date.day.toString();
    final isCompleted = task.status == TaskStatus.completed;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.withOpacity(0.2),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (_) => ref.read(taskProvider.notifier).deleteTask(task.id),
      child: GestureDetector(
        onTap: () => _showTaskSheet(context, task),
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accentPurple.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.accentPurple.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              // Date badge
              Column(
                children: [
                  Text(
                    dayStr,
                    style: const TextStyle(
                      color: AppColors.accentPurple,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    dayNum,
                    style: const TextStyle(
                      color: AppColors.accentPurple,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),

              // Task details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.time ?? "No time"} • ${task.estMinutes} mins',
                      style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
                    ),
                  ],
                ),
              ),

              // Status toggle
              GestureDetector(
                onTap: () => ref.read(taskProvider.notifier).toggleTaskStatus(task.id),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFF22C55E)
                        : Colors.yellow,
                    shape: BoxShape.circle,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarDay {
  final DateTime date;
  final bool isCurrentMonth;

  _CalendarDay({required this.date, required this.isCurrentMonth});
}
