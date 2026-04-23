import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/task_model.dart';
import '../providers/task_provider.dart';
import '../../../options/presentation/providers/goals_provider.dart';

class TaskFormSheet extends ConsumerStatefulWidget {
  final TaskModel? task; // null for add, not null for edit

  const TaskFormSheet({super.key, this.task});

  @override
  ConsumerState<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends ConsumerState<TaskFormSheet> {
  late TextEditingController _nameController;
  late TextEditingController _estMinutesController;
  late TextEditingController _contentController;
  late DateTime _selectedDate;
  String? _selectedTime;
  late TaskStatus _status;
  late TaskPriority _priority;
  String? _selectedReminder;
  String? _relatedGoalId;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _nameController = TextEditingController(text: t?.name ?? '');
    _estMinutesController = TextEditingController(text: t?.estMinutes.toString() ?? '30');
    _contentController = TextEditingController(text: t?.content ?? '');
    _selectedDate = t?.date ?? DateTime.now();
    _selectedTime = t?.time;
    _status = t?.status ?? TaskStatus.pending;
    _priority = t?.priority ?? TaskPriority.b;
    _selectedReminder = t?.reminder;
    _relatedGoalId = t?.relatedGoalId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _estMinutesController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentPurple,
            surface: Color(0xFF16162E),
          ),
        ),
        child: child ?? const SizedBox(),
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final newTask = TaskModel(
      id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      date: _selectedDate,
      time: _selectedTime,
      status: _status,
      priority: _priority,
      reminder: _selectedReminder,
      estMinutes: int.tryParse(_estMinutesController.text) ?? 30,
      relatedGoalId: _relatedGoalId,
      content: _contentController.text,
    );

    if (widget.task == null) {
      ref.read(taskProvider.notifier).addTask(newTask);
    } else {
      ref.read(taskProvider.notifier).updateTask(newTask);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xFF0D0D24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.task == null ? 'Add Task' : 'Edit Task',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    if (widget.task != null)
                      GestureDetector(
                        onTap: () {
                           ref.read(taskProvider.notifier).toggleTaskStatus(widget.task!.id);
                           Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF102A24),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Mark Completed',
                            style: TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Name Field
            _buildLabel('Name'),
            const SizedBox(height: 8),
            _buildTextField(_nameController, 'Task name...'),
            const SizedBox(height: 20),

            // Date & Time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLabel('Date & Time'),
                GestureDetector(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time != null) {
                      setState(() => _selectedTime = time.format(context));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _selectedTime ?? 'Add Time',
                      style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: _buildDropdownLike(
                DateFormat('MM/dd/yyyy').format(_selectedDate),
                Icons.keyboard_arrow_down,
              ),
            ),
            const SizedBox(height: 20),

            // Status & Priority Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Status'),
                      const SizedBox(height: 8),
                      _buildStatusDropdown(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Priority'),
                      const SizedBox(height: 8),
                      _buildPriorityDropdown(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Reminders & Est Minutes Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Reminders'),
                      const SizedBox(height: 8),
                      _buildReminderDropdown(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Est. Minutes'),
                      const SizedBox(height: 8),
                      _buildTextField(_estMinutesController, '30', isNumber: true),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Related Goal
            _buildLabel('Related Goal'),
            const SizedBox(height: 8),
            _buildGoalDropdown(goals),
            const SizedBox(height: 24),

            // Focus Mode Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.psychology_outlined, color: Colors.white),
                label: const Text('Enter Focus Mode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF31105C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Content Section
            _buildLabel('Content'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16162E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.add, color: AppColors.textTertiary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _contentController,
                          maxLines: 4,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: const InputDecoration(
                            hintText: 'Write notes, add links, or create tables here...',
                            hintStyle: TextStyle(color: AppColors.textTertiary, fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool isNumber = false}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 15),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDropdownLike(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 15)),
          Icon(icon, color: AppColors.textTertiary, size: 20),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskStatus>(
          value: _status,
          dropdownColor: const Color(0xFF16162E),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary),
          items: TaskStatus.values.map((status) {
            return DropdownMenuItem(
              value: status,
              child: Text(status.label, style: const TextStyle(color: Colors.white, fontSize: 14)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _status = val);
          },
        ),
      ),
    );
  }

  Widget _buildPriorityDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskPriority>(
          value: _priority,
          dropdownColor: const Color(0xFF16162E),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary),
          items: TaskPriority.values.map((p) {
            return DropdownMenuItem(
              value: p,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.textTertiary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(p.label, style: const TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _priority = val);
          },
        ),
      ),
    );
  }

  Widget _buildReminderDropdown() {
    final options = ['No Reminder', '5 min before', '15 min before', '1 hour before'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedReminder ?? 'Add Reminder',
          dropdownColor: const Color(0xFF16162E),
          hint: const Text('Add Reminder', style: TextStyle(color: AppColors.textTertiary, fontSize: 14)),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary),
          items: ['Add Reminder', ...options].map((opt) {
            return DropdownMenuItem(
              value: opt,
              child: Text(opt, style: const TextStyle(color: Colors.white, fontSize: 14)),
            );
          }).toList(),
          onChanged: (val) {
            setState(() => _selectedReminder = val == 'Add Reminder' ? null : val);
          },
        ),
      ),
    );
  }

  Widget _buildGoalDropdown(List<dynamic> goals) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _relatedGoalId,
          dropdownColor: const Color(0xFF16162E),
          hint: const Text('No Related Goal', style: TextStyle(color: Colors.white, fontSize: 15)),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary),
          items: [
            const DropdownMenuItem(value: null, child: Text('No Related Goal', style: TextStyle(color: Colors.white))),
            ...goals.map((goal) {
              return DropdownMenuItem(
                value: goal.id,
                child: Text(goal.name, style: const TextStyle(color: Colors.white)),
              );
            }),
          ],
          onChanged: (val) {
            setState(() => _relatedGoalId = val);
          },
        ),
      ),
    );
  }
}
