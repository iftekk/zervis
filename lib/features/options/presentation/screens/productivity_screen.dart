import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/weekly_chart.dart';

class ProductivityScreen extends StatefulWidget {
  const ProductivityScreen({super.key});

  @override
  State<ProductivityScreen> createState() => _ProductivityScreenState();
}

class _ProductivityScreenState extends State<ProductivityScreen> {
  int _expandedIndex = -1; // -1 means none expanded

  void _toggleExpand(int index) {
    setState(() {
      _expandedIndex = _expandedIndex == index ? -1 : index;
    });
  }

  @override
  Widget build(BuildContext context) {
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
          // Title
          const Text(
            'Productivity',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Track your points and stats',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 24),

          // Three stat badges
          Row(
            children: [
              _buildStatBadge(
                icon: Icons.check_circle_outline,
                color: const Color(0xFF22C55E),
                value: '0',
                label: 'PP',
              ),
              const SizedBox(width: 12),
              _buildStatBadge(
                icon: Icons.favorite,
                color: const Color(0xFFEF4444),
                value: '0',
                label: 'HP',
              ),
              const SizedBox(width: 12),
              _buildStatBadge(
                icon: Icons.fitness_center,
                color: const Color(0xFF8B5CF6),
                value: '0',
                label: 'MP',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Collapsible: Productivity Points (PP)
          _buildCollapsibleCard(
            index: 0,
            icon: Icons.check_circle_outline,
            iconColor: const Color(0xFF22C55E),
            title: 'Productivity Points (PP)',
            subtitle: 'Earned from tasks & focus',
            lineColor: const Color(0xFF22C55E),
            chartData: const [0, 0, 0, 0, 0, 0, 0],
            details: [
              _buildDetailRow(Icons.check_circle_outline, const Color(0xFF22C55E), 'Complete a task:', '+2 PP'),
              _buildDetailRow(Icons.bolt, const Color(0xFF22C55E), 'Focus mode:', '+1 PP per 10 minutes'),
            ],
          ),
          const SizedBox(height: 12),

          // Collapsible: Health Points (HP)
          _buildCollapsibleCard(
            index: 1,
            icon: Icons.favorite,
            iconColor: const Color(0xFFEF4444),
            title: 'Health Points (HP)',
            subtitle: 'Earned from cardio & health workouts',
            lineColor: const Color(0xFFEF4444),
            chartData: const [0, 0, 0, 0, 0, 0, 0],
            details: [
              const SizedBox(height: 4),
              const Text(
                'Health points are gained by workouts that help lose weight, improve blood flow, and keep you healthy.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 12),
              _buildDetailRow(Icons.local_fire_department, const Color(0xFFEF4444), '4 Push ups =', '1 HP'),
              _buildDetailRow(Icons.local_fire_department, const Color(0xFFEF4444), '1000 Steps =', '4 HP'),
            ],
          ),
          const SizedBox(height: 12),

          // Collapsible: Muscle Points (MP)
          _buildCollapsibleCard(
            index: 2,
            icon: Icons.fitness_center,
            iconColor: const Color(0xFF8B5CF6),
            title: 'Muscle Points (MP)',
            subtitle: 'Earned from strength training',
            lineColor: const Color(0xFF00BCD4),
            chartData: const [0, 0, 0, 0, 0, 0, 0],
            details: [
              const SizedBox(height: 4),
              const Text(
                'Muscle points are gained by workouts that build strength and muscle mass.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 12),
              _buildDetailRow(Icons.fitness_center, const Color(0xFF8B5CF6), '3 Push ups =', '1 MP'),
              _buildDetailRow(Icons.fitness_center, const Color(0xFF8B5CF6), '1000 Steps =', '1 MP'),
            ],
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatBadge({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.15),
              color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleCard({
    required int index,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Color lineColor,
    required List<double> chartData,
    required List<Widget> details,
  }) {
    final isExpanded = _expandedIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExpanded ? iconColor.withOpacity(0.3) : Colors.white10,
        ),
      ),
      child: Column(
        children: [
          // Header (always visible)
          InkWell(
            onTap: () => _toggleExpand(index),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: isExpanded ? iconColor : AppColors.textTertiary,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expandable content
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: isExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Colors.white10, height: 1),
                  const SizedBox(height: 16),
                  ...details,
                  const SizedBox(height: 20),
                  WeeklyChart(
                    data: chartData,
                    lineColor: lineColor,
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, Color color, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Text(
            '$label ',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
