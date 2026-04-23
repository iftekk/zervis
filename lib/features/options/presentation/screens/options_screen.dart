import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';
import '../widgets/energy_card.dart';
import '../widgets/energy_detail_sheet.dart';
import '../widgets/secure_ai_sheet.dart';
import '../providers/api_key_provider.dart';
import '../widgets/option_tile.dart';
import 'productivity_screen.dart';
import 'goals_screen.dart';
import 'calendar_screen.dart';
import 'upcoming_messages_screen.dart';
import 'browser_screen.dart';

class OptionsScreen extends ConsumerWidget {
  const OptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final user = profileState.user;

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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          // Profile Section
          Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accentPurple, width: 2),
                ),
                child: const Center(
                  child: Icon(Icons.person_outline, color: Colors.white, size: 40),
                ),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.fullName ?? 'Guest User',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '@${user?.nickname ?? 'guest'}',
                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 16),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Energy Card
          EnergyCard(
            used: 7,
            total: 1500,
            onTap: () {
              EnergyDetailSheet.show(
                context,
                userName: user?.fullName ?? 'Guest',
                used: 7,
                total: 1500,
              );
            },
          ),
          const SizedBox(height: 32),
          
          // AI CONFIGURATION
          _buildCategoryHeader('AI CONFIGURATION'),
          _buildSectionCard([
            OptionTile(
              icon: Icons.hub_outlined,
              title: 'AI Setup',
              subtitle: 'Manage Profile',
              onTap: () {},
              showDivider: true,
              iconColor: const Color(0xFF22C55E),
            ),
            OptionTile(
              icon: Icons.lock_outline,
              title: 'Secure AI',
              subtitle: ref.watch(apiKeyProvider).displayLabel,
              onTap: () => SecureAiSheet.show(context),
              iconColor: const Color(0xFFEF4444),
            ),
          ]),
          const SizedBox(height: 32),
          
          // ACCOUNT
          _buildCategoryHeader('ACCOUNT'),
          _buildSectionCard([
            OptionTile(
              icon: LucideIcons.target,
              title: 'Productivity',
              subtitle: 'Points & Stats',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductivityScreen()));
              },
              showDivider: true,
              iconColor: const Color(0xFF3B82F6),
            ),
            OptionTile(
              icon: Icons.psychology_outlined,
              title: 'AI Brain',
              subtitle: 'Manage Data',
              onTap: () {},
              showDivider: true,
              iconColor: const Color(0xFFA855F7),
            ),
            OptionTile(
              icon: LucideIcons.sparkles,
              title: 'Goals',
              subtitle: 'Manage Goals',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalsScreen()));
              },
              showDivider: true,
              iconColor: const Color(0xFFF59E0B),
            ),
            OptionTile(
              icon: Icons.calendar_today_outlined,
              title: 'Calendar',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen()));
              },
              showDivider: true,
              iconColor: const Color(0xFFEC4899),
            ),
            OptionTile(
              icon: Icons.favorite_outline,
              title: 'AI Nature',
              subtitle: 'Friend',
              onTap: () {},
              showDivider: true,
              iconColor: const Color(0xFF06B6D4),
            ),
            OptionTile(
              icon: Icons.chat_bubble_outline,
              title: 'Upcoming Messages',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const UpcomingMessagesScreen()));
              },
              showDivider: true,
              iconColor: const Color(0xFFF97316),
            ),
            OptionTile(
              icon: Icons.language,
              title: 'Zervis Browser',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const BrowserScreen()));
              },
              showDivider: true,
              iconColor: const Color(0xFF14B8A6),
            ),
            OptionTile(
              icon: Icons.security_outlined,
              title: 'Privacy & Security',
              onTap: () {},
              iconColor: const Color(0xFF64748B),
            ),
          ]),
          const SizedBox(height: 32),
          
          // PREFERENCES
          _buildCategoryHeader('PREFERENCES'),
          _buildSectionCard([
            OptionTile(
              icon: Icons.notifications_none,
              title: 'Notifications',
              subtitle: 'On',
              onTap: () {},
              showDivider: true,
              iconColor: const Color(0xFFEAB308),
            ),
            OptionTile(
              icon: Icons.keyboard_voice_outlined,
              title: 'Voice Mode',
              subtitle: 'Loaded-Voice',
              onTap: () {},
              iconColor: const Color(0xFF8B5CF6),
            ),
          ]),
          const SizedBox(height: 32),
          
          // SUPPORT
          _buildCategoryHeader('SUPPORT'),
          _buildSectionCard([
            OptionTile(icon: Icons.help_outline, title: 'Help Center', onTap: () {}, showDivider: true),
            OptionTile(icon: Icons.logout_outlined, title: 'Reset App Data', onTap: () {}),
          ]),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textTertiary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildSectionCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(children: children),
    );
  }
}
