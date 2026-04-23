import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/zervis_card.dart';

class EnergyCard extends StatelessWidget {
  final int used;
  final int total;
  final VoidCallback? onTap;

  const EnergyCard({
    super.key,
    required this.used,
    required this.total,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final int left = total - used;
    final double progress = used / total;

    return GestureDetector(
      onTap: onTap,
      child: ZervisCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt, color: Colors.yellow, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      "Energy",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  "$left EP left",
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.1),
                color: Colors.yellow,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "$used / $total EP Used Today",
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
