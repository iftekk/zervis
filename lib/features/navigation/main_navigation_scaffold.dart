import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/zervis_bottom_nav.dart';
import '../home/presentation/screens/home_screen.dart';
import '../inbox/presentation/screens/inbox_screen.dart';
import '../conversations/presentation/screens/conversations_screen.dart';
import '../fitness/presentation/screens/fitness_screen.dart';
import '../focus/presentation/screens/focus_screen.dart';

final navIndexProvider = StateProvider<int>((ref) => 0);

class MainNavigationScaffold extends ConsumerWidget {
  const MainNavigationScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navIndexProvider);

    final List<Widget> screens = [
      const HomeScreen(),
      const InboxScreen(),
      const ConversationsScreen(),
      const FitnessScreen(),
      const FocusScreen(),
    ];

    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: ZervisBottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          ref.read(navIndexProvider.notifier).state = index;
        },
      ),
    );
  }
}
