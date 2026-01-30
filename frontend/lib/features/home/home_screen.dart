import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../players/player_profile_screen.dart';
import '../shell/main_shell.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        return Scaffold(
          appBar: AppBar(
            title: const Text('STADORA'),
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.light,
            actions: [
              IconButton(
                icon: const Icon(Icons.sports_soccer),
                tooltip: 'My player profile',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PlayerProfileScreen()),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.person),
                tooltip: 'Account',
                onPressed: () => ref.read(mainShellIndexProvider.notifier).state = 4,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'welcome'.tr(namedArgs: {'name': user.name}),
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'role'.tr(namedArgs: {'role': user.role}),
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.primary),
                ),
                const SizedBox(height: 32),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: () => ref.read(mainShellIndexProvider.notifier).state = 1,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(Icons.groups, size: 48, color: AppColors.gold),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('my_teams'.tr(), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
                                Text('my_teams_desc'.tr(), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: () => ref.read(mainShellIndexProvider.notifier).state = 2,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, size: 48, color: AppColors.primary),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('field_booking'.tr(), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
                                Text('field_booking_desc'.tr(), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: () => ref.read(mainShellIndexProvider.notifier).state = 3,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(Icons.insights, size: 48, color: AppColors.gold),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ai_scouting'.tr(), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
                                Text('ai_scouting_desc'.tr(), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $e', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => ref.refresh(authStateProvider), child: const Text('Retry')),
            ],
          ),
        ),
      ),
    );
  }
}
