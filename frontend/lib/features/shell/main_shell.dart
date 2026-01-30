import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_screen.dart';
import '../teams/teams_screen.dart';
import '../booking/booking_screen.dart';
import '../scouting/scouting_screen.dart';
import '../profile/profile_screen.dart';
final mainShellIndexProvider = StateProvider<int>((ref) => 0);

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  static final _tabs = [
    _TabData(icon: Icons.home, labelKey: 'home'),
    _TabData(icon: Icons.groups, labelKey: 'teams'),
    _TabData(icon: Icons.calendar_today, labelKey: 'booking'),
    _TabData(icon: Icons.insights, labelKey: 'scouting'),
    _TabData(icon: Icons.person, labelKey: 'profile'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainShellIndexProvider);
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        return Scaffold(
          body: IndexedStack(
            index: index,
            children: const [
              HomeScreen(),
              TeamsScreen(),
              BookingScreen(),
              ScoutingScreen(),
              ProfileScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => ref.read(mainShellIndexProvider.notifier).state = i,
            backgroundColor: Theme.of(context).colorScheme.surface,
            indicatorColor: AppColors.primary.withOpacity(0.2),
            destinations: _tabs
                .map((t) => NavigationDestination(
                      icon: Icon(t.icon),
                      selectedIcon: Icon(t.icon, color: AppColors.primary),
                      label: t.labelKey.tr(),
                    ))
                .toList(),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _TabData {
  final IconData icon;
  final String labelKey;
  const _TabData({required this.icon, required this.labelKey});
}
