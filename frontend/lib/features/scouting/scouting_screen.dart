import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/app_colors.dart';

final talentListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ApiClient.instance.dio.get('/scouting/talent');
  final data = res.data as Map<String, dynamic>;
  final list = (data['players'] as List<dynamic>?) ?? [];
  return list.cast<Map<String, dynamic>>();
});

final scoutingStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  try {
    final res = await ApiClient.instance.dio.get('/scouting/analytics');
    return res.data as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
});

class ScoutingScreen extends ConsumerStatefulWidget {
  const ScoutingScreen({super.key});

  @override
  ConsumerState<ScoutingScreen> createState() => _ScoutingScreenState();
}

class _ScoutingScreenState extends ConsumerState<ScoutingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Scouting'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.light,
          unselectedLabelColor: AppColors.light.withOpacity(0.7),
          tabs: const [Tab(text: 'Stats'), Tab(text: 'Talent list')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _StatsTab(),
          _TalentListTab(),
        ],
      ),
    );
  }
}

class _StatsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(scoutingStatsProvider);

    return statsAsync.when(
      data: (stats) {
        if (stats == null) {
          return Center(child: Text('No data', style: GoogleFonts.poppins(color: Colors.grey)));
        }
        final total = (stats['totalPlayers'] as num?)?.toInt() ?? 0;
        final avgRating = (stats['avgRating'] as num?)?.toDouble() ?? 0;
        final byPosition = stats['byPosition'] as Map<String, dynamic>? ?? {};
        final topRated = (stats['topRated'] as List<dynamic>?) ?? [];

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(scoutingStatsProvider),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        color: AppColors.primary.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total players', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                              Text('$total', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        color: AppColors.gold.withOpacity(0.15),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Avg rating', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                              Text(avgRating.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.gold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (byPosition.isNotEmpty) ...[
                  Text('By position', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: byPosition.entries.map((e) => Chip(
                      label: Text('${e.key}: ${e.value}', style: GoogleFonts.poppins(fontSize: 12)),
                      backgroundColor: AppColors.primary.withOpacity(0.15),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                Text('Top rated', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 12),
                ...topRated.map((p) {
                  final map = p is Map<String, dynamic> ? p : {};
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.gold.withOpacity(0.3),
                        child: Text((map['name'] as String? ?? '?')[0].toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                      title: Text(map['name'] as String? ?? '', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                      subtitle: Text(map['position'] as String? ?? '', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                      trailing: Chip(
                        label: Text((map['rating'] as num?)?.toStringAsFixed(1) ?? '0', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12)),
                        backgroundColor: AppColors.primary.withOpacity(0.2),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error: $e', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => ref.invalidate(scoutingStatsProvider), child: const Text('Retry')),
        ],
      )),
    );
  }
}

class _TalentListTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final talentAsync = ref.watch(talentListProvider);

    return talentAsync.when(
      data: (players) {
        if (players.isEmpty) {
          return Center(
            child: Text('No players yet. Add player profiles and ratings.', style: GoogleFonts.poppins(color: Colors.grey)),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(talentListProvider),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: players.length,
            itemBuilder: (context, i) {
              final p = players[i];
              final name = p['displayName'] as String? ?? 'Player';
              final position = p['position'] as String? ?? '';
              final age = p['age'];
              final rating = (p['averageRating'] as num?)?.toDouble() ?? 0;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.2),
                    child: Text(name[0].toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                  title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  subtitle: Text('$position${age != null ? ' · $age y.o.' : ''}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: rating >= 7.5 ? AppColors.gold.withOpacity(0.3) : AppColors.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(rating.toStringAsFixed(1), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error: $e', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => ref.invalidate(talentListProvider), child: const Text('Retry')),
        ],
      )),
    );
  }
}
