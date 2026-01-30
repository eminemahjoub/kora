import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api/api_client.dart';
import '../../core/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import 'team_detail_screen.dart';
import '../players/player_search_screen.dart';

final teamsListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ApiClient.instance.dio.get('/teams');
  final list = res.data as List<dynamic>;
  return list.cast<Map<String, dynamic>>();
});

class TeamsScreen extends ConsumerWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(teamsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Teams'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
      ),
      body: teamsAsync.when(
        data: (teams) {
          if (teams.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.groups, size: 64, color: AppColors.primary.withOpacity(0.6)),
                    const SizedBox(height: 16),
                    Text(
                      'No teams yet',
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create a team and add players from search.',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(teamsListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: teams.length,
              itemBuilder: (context, i) {
                final t = teams[i];
                final name = t['name'] as String? ?? 'Team';
                final players = (t['playerIds'] as List<dynamic>?)?.length ?? 0;
                final matches = (t['matches'] as List<dynamic>?)?.length ?? 0;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.gold.withOpacity(0.3),
                      child: Text(name[0].toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.dark)),
                    ),
                    title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    subtitle: Text('$players players · $matches matches', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => TeamDetailScreen(teamId: t['id'] as String, teamName: name)),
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
            FilledButton(onPressed: () => ref.invalidate(teamsListProvider), child: const Text('Retry')),
          ],
        )),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTeamDialog(context, ref),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCreateTeamDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New team'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Team name'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              try {
                await ApiClient.instance.dio.post('/teams', data: { 'name': name });
                if (context.mounted) {
                  ref.invalidate(teamsListProvider);
                  Navigator.pop(ctx);
                }
              } catch (_) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create team')));
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
