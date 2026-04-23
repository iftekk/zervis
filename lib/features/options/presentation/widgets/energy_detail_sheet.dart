import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EnergyDetailSheet extends StatelessWidget {
  final String userName;
  final int used;
  final int total;
  final int textingEP;
  final int taskingEP;
  final int voiceEP;
  final int webSearchEP;
  final int totalTokens;

  const EnergyDetailSheet({
    super.key,
    required this.userName,
    this.used = 2,
    this.total = 1500,
    this.textingEP = 0,
    this.taskingEP = 0,
    this.voiceEP = 2,
    this.webSearchEP = 0,
    this.totalTokens = 659,
  });

  static void show(BuildContext context, {required String userName, int used = 2, int total = 1500}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EnergyDetailSheet(userName: userName, used: used, total: total),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int left = total - used;
    final double progress = used / total;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D0D24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lightning icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.yellow.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bolt, color: Colors.yellow, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "Track $userName's\ncurrent energy.",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white54, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Free tier info
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'You are using default free tier limits.',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 14),
            ),
          ),
          const SizedBox(height: 20),

          // Energy EP left
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Energy (EP left)',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text(
                '$left left',
                style: const TextStyle(
                  color: Color(0xFF22C55E),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.08),
              color: const Color(0xFF3B82F6),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$used / $total EP Used Today',
              style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 28),

          // EP Consumption Breakdown
          _buildSectionCard(
            title: 'EP CONSUMPTION BREAKDOWN',
            child: Column(
              children: [
                // Combined progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 10,
                    child: LinearProgressIndicator(
                      value: used > 0 ? 1.0 : 0.0,
                      backgroundColor: Colors.white.withOpacity(0.08),
                      color: const Color(0xFF22C55E),
                      minHeight: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _buildEPRow(Colors.blue, 'Texting', textingEP),
                const SizedBox(height: 14),
                _buildEPRow(Colors.purple, 'Tasking', taskingEP),
                const SizedBox(height: 14),
                _buildEPRow(const Color(0xFF22C55E), 'Voice', voiceEP),
                const SizedBox(height: 14),
                _buildEPRow(Colors.orange, 'Web Search', webSearchEP),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Developer Stats
          _buildSectionCard(
            title: 'DEVELOPER STATS',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Tokens Used Today',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                ),
                Text(
                  '$totalTokens',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Footer note
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: const Text(
              'Limits reset daily. Submit your Personal API in\nthe secure AI settings.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textTertiary, fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildEPRow(Color dotColor, String label, int value) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
        Text(
          '$value EP',
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
