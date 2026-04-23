import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/zervis_bottom_nav.dart';
import '../../../../core/widgets/zervis_input_bar.dart';
import 'package:zervis/features/options/presentation/screens/options_screen.dart';
import '../widgets/today_focus_section.dart';
import '../widgets/focus_card.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/widgets/task_form_sheet.dart';
import '../../../tasks/domain/models/task_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showTaskSheet(BuildContext context, [TaskModel? task]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskFormSheet(task: task),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTasks = ref.watch(taskProvider);
    final today = DateTime.now();
    
    // Filter tasks for today
    final todayTasks = allTasks.where((t) => 
      t.date.year == today.year && 
      t.date.month == today.month && 
      t.date.day == today.day
    ).toList();

    final pendingTasks = todayTasks.where((t) => t.status != TaskStatus.completed).toList();
    final completedTasks = todayTasks.where((t) => t.status == TaskStatus.completed).toList();

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                      children: [
                        const TextSpan(
                          text: 'ZERVIS ',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'AI',
                          style: TextStyle(color: AppColors.accentPurple),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OptionsScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white10),
                      ),
                      child: const Icon(
                        Icons.tune_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Scrollable Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 20),
                  TodayFocusSection(
                    date: DateFormat('EEEE, MMMM dth').format(today),
                    onAddTap: () => _showTaskSheet(context),
                  ),
                  const SizedBox(height: 32),
                  
                  // Pending Tasks
                  if (pendingTasks.isEmpty && completedTasks.isEmpty)
                    _buildEmptyState()
                  else
                    ...pendingTasks.map((task) => Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: FocusCard(
                        title: task.name,
                        date: DateFormat('MMM d').format(task.date),
                        time: task.time,
                        status: "Pending",
                        onTap: () => _showTaskSheet(context, task),
                        onStatusToggle: () => ref.read(taskProvider.notifier).toggleTaskStatus(task.id),
                        onDelete: () => ref.read(taskProvider.notifier).deleteTask(task.id),
                      ),
                    )),
                  
                  if (completedTasks.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    // Divider
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Colors.white10)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "COMPLETED TODAY",
                            style: TextStyle(
                              color: const Color(0xFF4B4B61),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Colors.white10)),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Completed Tasks
                    ...completedTasks.map((task) => Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: FocusCard(
                        title: task.name,
                        time: task.time ?? DateFormat('h:mm a').format(task.date),
                        status: "Completed",
                        isCompleted: true,
                        onTap: () => _showTaskSheet(context, task),
                        onStatusToggle: () => ref.read(taskProvider.notifier).toggleTaskStatus(task.id),
                        onDelete: () => ref.read(taskProvider.notifier).deleteTask(task.id),
                      ),
                    )),
                  ],
                  
                  const SizedBox(height: 100), // Space for input bar
                ],
              ),
            ),
            
            // Bottom Floating Input Bar
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: ZervisInputBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.assignment_outlined, color: Colors.white.withOpacity(0.1), size: 64),
          const SizedBox(height: 16),
          Text(
            "No tasks for today",
            style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
          ),
        ],
      ),
    );
  }
}
