import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 3));
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.mainGradient,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPurple.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Hero(
                tag: 'logo',
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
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
              ),
            ).animate().fadeIn(duration: 800.ms).scale(
              begin: const Offset(0.8, 0.8),
              curve: Curves.easeOutBack,
            ).shimmer(delay: 1.seconds, duration: 1.5.seconds),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentPurple),
              strokeWidth: 2,
            ).animate().fadeIn(delay: 1200.ms),
            const SizedBox(height: 24),
            Text(
              'Your Premium Life Assistant',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 16,
                letterSpacing: 1.5,
              ),
            ).animate().fadeIn(delay: 1500.ms).moveY(begin: 10, end: 0),
          ],
        ),
      ),
    );
  }
}
