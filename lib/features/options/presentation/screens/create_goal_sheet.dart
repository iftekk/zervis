import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/goal_model.dart';
import '../providers/goals_provider.dart';

class CreateGoalSheet extends ConsumerStatefulWidget {
  final Goal? existingGoal; // If provided, we're editing

  const CreateGoalSheet({super.key, this.existingGoal});

  @override
  ConsumerState<CreateGoalSheet> createState() => _CreateGoalSheetState();
}

class _CreateGoalSheetState extends ConsumerState<CreateGoalSheet> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _customTypeController = TextEditingController();
  DateTime _targetDate = DateTime.now().add(const Duration(days: 30));
  GoalLevel _level = GoalLevel.basic;
  final Set<String> _selectedTypes = {};

  static const _defaultTypes = ['Career', 'Health', 'Finance', 'Education', 'Personal', 'Relationship', 'Hobby'];

  bool get _isEditing => widget.existingGoal != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final g = widget.existingGoal!;
      _nameController.text = g.name;
      _descController.text = g.description;
      _targetDate = g.targetDate;
      _level = g.level;
      _selectedTypes.addAll(g.types);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _customTypeController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accentPurple,
              surface: Color(0xFF16162E),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  void _addCustomType() {
    final val = _customTypeController.text.trim();
    if (val.isNotEmpty && !_selectedTypes.contains(val)) {
      setState(() {
        _selectedTypes.add(val);
        _customTypeController.clear();
      });
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    if (_isEditing) {
      final updated = widget.existingGoal!.copyWith(
        name: name,
        description: _descController.text.trim(),
        targetDate: _targetDate,
        level: _level,
        types: _selectedTypes.toList(),
      );
      ref.read(goalsProvider.notifier).updateGoal(updated);
    } else {
      final goal = Goal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        description: _descController.text.trim(),
        targetDate: _targetDate,
        level: _level,
        types: _selectedTypes.toList(),
        updates: [
          GoalUpdate(
            id: '${DateTime.now().millisecondsSinceEpoch}_ai',
            content: _generateAiNote(name, _level, _targetDate),
            date: DateTime.now(),
            isAiNote: true,
          ),
        ],
      );
      ref.read(goalsProvider.notifier).addGoal(goal);
    }
    Navigator.pop(context);
  }

  String _generateAiNote(String name, GoalLevel level, DateTime target) {
    final userName = 'User';
    final dateStr = DateFormat('MMMM d, yyyy').format(target);
    final levelStr = level.label;

    String category = 'personal';
    if (_selectedTypes.contains('Career')) {
      category = 'Career';
    } else if (_selectedTypes.contains('Health')) {
      category = 'Health';
    } else if (_selectedTypes.contains('Education')) {
      category = 'Education';
    } else if (_selectedTypes.isNotEmpty) {
      category = _selectedTypes.first;
    }

    return '$userName embarked on the $category journey of \'$name\' with a $levelStr starting on $dateStr. '
        'This marks the beginning of a professional milestone aimed at personal achievement and skill growth.';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF0D0D24),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isEditing ? 'Edit Goal' : 'Create New Goal',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.close, color: Colors.white54, size: 24),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Goal Name
                    _buildLabel('Goal Name'),
                    const SizedBox(height: 8),
                    _buildTextField(_nameController, 'e.g., Learn HTML'),
                    const SizedBox(height: 20),

                    // Target Date
                    _buildLabel('Target Date'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16162E),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.accentPurple.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('MMMM d, yyyy').format(_targetDate),
                              style: const TextStyle(color: Colors.white, fontSize: 15),
                            ),
                            const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Goal Level
                    _buildLabel('Goal Level'),
                    const SizedBox(height: 8),
                    ...GoalLevel.values.map((level) => _buildLevelOption(level)),
                    const SizedBox(height: 20),

                    // Goal Types
                    _buildLabel('Goal Types (Multi-select)'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._defaultTypes.map((type) => _buildTypeChip(type)),
                        ..._selectedTypes
                            .where((t) => !_defaultTypes.contains(t))
                            .map((type) => _buildTypeChip(type)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(_customTypeController, 'Type custom option and press Enter...', onSubmitted: (_) => _addCustomType()),
                    const SizedBox(height: 20),

                    // Description
                    _buildLabel('Description & Context'),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF16162E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: TextField(
                        controller: _descController,
                        maxLines: 4,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Context, materials, or why you want to achieve this...',
                          hintStyle: TextStyle(color: AppColors.textTertiary.withOpacity(0.5), fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: _submit,
                        icon: Icon(_isEditing ? Icons.check : Icons.all_inclusive, color: Colors.white),
                        label: Text(
                          _isEditing ? 'Save Changes' : 'Create Goal',
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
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
      style: const TextStyle(
        color: AppColors.textTertiary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {ValueChanged<String>? onSubmitted}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.textTertiary.withOpacity(0.5), fontSize: 15),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildLevelOption(GoalLevel level) {
    final isSelected = _level == level;
    Color borderColor = Colors.white;
    switch (level) {
      case GoalLevel.basic:
        borderColor = const Color(0xFF22C55E);
        break;
      case GoalLevel.midLevel:
        borderColor = const Color(0xFF3B82F6);
        break;
      case GoalLevel.ultimate:
        borderColor = AppColors.accentPurple;
        break;
    }

    return GestureDetector(
      onTap: () => setState(() => _level = level),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? borderColor.withOpacity(0.12) : const Color(0xFF16162E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? borderColor : Colors.white10,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              level.label,
              style: TextStyle(
                color: isSelected ? borderColor : Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              level.subtitle,
              style: TextStyle(
                color: isSelected ? borderColor.withOpacity(0.7) : AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String type) {
    final isSelected = _selectedTypes.contains(type);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedTypes.remove(type);
          } else {
            _selectedTypes.add(type);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentPurple.withOpacity(0.15) : const Color(0xFF16162E),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.accentPurple : Colors.white10,
          ),
        ),
        child: Text(
          type,
          style: TextStyle(
            color: isSelected ? AppColors.accentPurple : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
