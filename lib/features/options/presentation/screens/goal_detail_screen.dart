import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/goal_model.dart';
import '../providers/goals_provider.dart';
import 'create_goal_sheet.dart';
import '../../../tasks/domain/models/task_model.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/widgets/task_form_sheet.dart';

class GoalDetailScreen extends ConsumerStatefulWidget {
  final String goalId;

  const GoalDetailScreen({super.key, required this.goalId});

  @override
  ConsumerState<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends ConsumerState<GoalDetailScreen> {
  final _progressController = TextEditingController();

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Goal? _getGoal() {
    final goals = ref.watch(goalsProvider);
    try {
      return goals.firstWhere((g) => g.id == widget.goalId);
    } catch (_) {
      return null;
    }
  }

  Color _levelColor(GoalLevel level) {
    switch (level) {
      case GoalLevel.basic:
        return const Color(0xFF22C55E);
      case GoalLevel.midLevel:
        return const Color(0xFF3B82F6);
      case GoalLevel.ultimate:
        return AppColors.accentPurple;
    }
    return const Color(0xFF22C55E);
  }

  void _addProgress() {
    final text = _progressController.text.trim();
    if (text.isEmpty) return;

    final update = GoalUpdate(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      date: DateTime.now(),
      isAiNote: false,
    );
    ref.read(goalsProvider.notifier).addUpdate(widget.goalId, update);
    _progressController.clear();
  }

  void _showTaskSheet(BuildContext context, [TaskModel? task]) {
    // If adding new task, we pre-fill the goal ID
    final initialTask = task ?? TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: '',
      date: DateTime.now(),
      relatedGoalId: widget.goalId,
    );
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskFormSheet(task: initialTask),
    );
  }

  void _editGoal(Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateGoalSheet(existingGoal: goal),
    );
  }

  void _deleteGoal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16162E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Goal', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to delete this goal?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textTertiary)),
          ),
          TextButton(
            onPressed: () {
              ref.read(goalsProvider.notifier).deleteGoal(widget.goalId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goal = _getGoal();
    if (goal == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(
          child: Text('Goal not found', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    final allGlobalTasks = ref.watch(taskProvider);
    final relatedTasks = allGlobalTasks.where((t) => t.relatedGoalId == widget.goalId).toList();
    final color = _levelColor(goal.level);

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
          // Goal header
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  goal.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Edit button
              GestureDetector(
                onTap: () => _editGoal(goal),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
              // Delete button
              GestureDetector(
                onTap: _deleteGoal,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.withOpacity(0.2)),
                  ),
                  child: Icon(Icons.delete_outline, color: Colors.red.withOpacity(0.7), size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Level badge
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.4)),
              ),
              child: Text(
                goal.level.label,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Description
          if (goal.description.isNotEmpty)
            Text(
              goal.description,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.5),
            ),
          if (goal.description.isNotEmpty) const SizedBox(height: 14),

          // Tags
          if (goal.types.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: goal.types.map((type) {
                // Generate auto-tags from type
                final tags = _generateTags(type);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: tags.map((tag) => _buildTag(tag)).toList(),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Target Date
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF16162E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: AppColors.accentPurple, size: 18),
                const SizedBox(width: 10),
                const Text('Target Date: ', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                Text(
                  DateFormat('M/d/yyyy').format(goal.targetDate),
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Goal Story section
          _buildSectionHeader(Icons.auto_awesome, AppColors.accentPurple, 'Goal Story'),
          const SizedBox(height: 12),

          // Updates list
          ...goal.updates.map((update) => _buildUpdateCard(update)),
          const SizedBox(height: 12),

          // Add progress input
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF16162E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
            ),
            child: TextField(
              controller: _progressController,
              maxLines: 2,
              maxLength: 400,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Add progress or context... (max 400 chars)',
                hintStyle: TextStyle(color: AppColors.textTertiary.withOpacity(0.5), fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
                counterStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: _addProgress,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.accentPurple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accentPurple.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.add, color: AppColors.accentPurple, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Add Progress',
                      style: TextStyle(color: AppColors.accentPurple, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Goal Tasks section
          _buildSectionHeader(Icons.check_circle_outline, const Color(0xFF22C55E), 'Goal Tasks'),
          const SizedBox(height: 12),

          // Tasks list
          if (relatedTasks.isEmpty)
             const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('No tasks linked to this goal', style: TextStyle(color: AppColors.textTertiary))),
             )
          else
            ...relatedTasks.map((task) => _buildTaskTile(task)),
          
          const SizedBox(height: 16),

          // Add task button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _showTaskSheet(context),
              icon: const Icon(Icons.add, color: AppColors.accentPurple),
              label: const Text('Link New Task', style: TextStyle(color: AppColors.accentPurple, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.accentPurple.withOpacity(0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  List<String> _generateTags(String type) {
    final base = type.replaceAll(' ', '_');
    return [type, '#${base}_Growth', '#Goal_Setting'];
  }

  Widget _buildTag(String tag) {
    final isHashtag = tag.startsWith('#');
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isHashtag
            ? AppColors.accentPurple.withOpacity(0.12)
            : Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHashtag
              ? AppColors.accentPurple.withOpacity(0.3)
              : Colors.white10,
        ),
      ),
      child: Text(
        tag,
        style: TextStyle(
          color: isHashtag ? AppColors.accentPurple : Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, Color color, String title) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateCard(GoalUpdate update) {
    final dateStr = DateFormat('M/d/yyyy').format(update.date);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: update.isAiNote
              ? AppColors.accentPurple.withOpacity(0.2)
              : Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                update.isAiNote ? Icons.auto_awesome : Icons.circle,
                color: update.isAiNote ? AppColors.accentPurple : const Color(0xFF22C55E),
                size: update.isAiNote ? 16 : 8,
              ),
              const SizedBox(width: 8),
              Text(
                dateStr,
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
              if (update.isAiNote) ...[
                const SizedBox(width: 8),
                const Text('• AI NOTE',
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    )),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            update.content,
            style: TextStyle(
              color: update.isAiNote ? AppColors.accentPurple.withOpacity(0.85) : AppColors.textSecondary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(TaskModel task) {
    final isCompleted = task.status == TaskStatus.completed;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        onTap: () => _showTaskSheet(context, task),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: GestureDetector(
          onTap: () => ref.read(taskProvider.notifier).toggleTaskStatus(task.id),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF22C55E).withOpacity(0.15)
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isCompleted ? const Color(0xFF22C55E) : AppColors.textTertiary,
                width: 2,
              ),
            ),
            child: isCompleted
                ? const Icon(Icons.check, color: Color(0xFF22C55E), size: 16)
                : null,
          ),
        ),
        title: Text(
          task.name,
          style: TextStyle(
            color: isCompleted ? AppColors.textTertiary : Colors.white,
            fontSize: 15,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: GestureDetector(
          onTap: () => ref.read(taskProvider.notifier).deleteTask(task.id),
          child: Icon(Icons.close, color: AppColors.textTertiary.withOpacity(0.5), size: 18),
        ),
      ),
    );
  }
}
