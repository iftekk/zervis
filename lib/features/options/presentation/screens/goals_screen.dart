import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/goal_model.dart';
import '../providers/goals_provider.dart';
import 'create_goal_sheet.dart';
import 'goal_detail_screen.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);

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
      body: Column(
        children: [
          // Sub-header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Goals',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showCreateGoal(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.accentPurple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Goals list
          Expanded(
            child: goals.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: goals.length,
                    itemBuilder: (context, index) {
                      return _GoalCard(goal: goals[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined, color: AppColors.textTertiary.withOpacity(0.4), size: 64),
          const SizedBox(height: 16),
          const Text(
            'No goals yet',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + to create your first goal',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 14),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => _showCreateGoal(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.accentPurple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Create Goal',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateGoal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreateGoalSheet(),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Goal goal;

  const _GoalCard({required this.goal});

  Color get _levelColor {
    switch (goal.level) {
      case GoalLevel.basic:
        return const Color(0xFF22C55E);
      case GoalLevel.midLevel:
        return const Color(0xFF3B82F6);
      case GoalLevel.ultimate:
        return AppColors.accentPurple;
    }
    return const Color(0xFF22C55E);
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('M/d/yyyy').format(goal.targetDate);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => GoalDetailScreen(goalId: goal.id)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF16162E),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + Level badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    goal.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _levelColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _levelColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    goal.level.label,
                    style: TextStyle(
                      color: _levelColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (goal.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                goal.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
              ),
            ],
            const SizedBox(height: 12),
            // Meta row
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: AppColors.textTertiary, size: 14),
                const SizedBox(width: 6),
                Text(dateStr, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                const SizedBox(width: 16),
                const Icon(Icons.auto_awesome, color: AppColors.textTertiary, size: 14),
                const SizedBox(width: 6),
                Text('${goal.updates.length} updates', style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
