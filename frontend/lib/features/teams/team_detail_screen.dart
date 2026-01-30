import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../players/player_search_screen.dart';
import 'teams_screen.dart';

class TeamDetailScreen extends ConsumerStatefulWidget {
  final String teamId;
  final String teamName;

  const TeamDetailScreen({super.key, required this.teamId, required this.teamName});

  @override
  ConsumerState<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends ConsumerState<TeamDetailScreen> {
  Map<String, dynamic>? _team;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiClient.instance.dio.get('/teams/${widget.teamId}');
      if (mounted) setState(() { _team = res.data as Map<String, dynamic>; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.teamName), backgroundColor: AppColors.primary, foregroundColor: AppColors.light),
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Error: $_error', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: _load, child: const Text('Retry')),
        ])),
      );
    }
    final team = _team!;
    final players = (team['playerIds'] as List<dynamic>?) ?? [];
    final matches = (team['matches'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.teamName),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_search),
            tooltip: 'Add player',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PlayerSearchScreen(teamId: widget.teamId, teamName: widget.teamName)),
            ).then((_) => _load()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Players (${players.length})', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 12),
                    if (players.isEmpty)
                      Text('No players. Tap + to search and add.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey))
                    else
                      ...players.map((p) {
                        final map = p is Map<String, dynamic> ? p : null;
                        final name = map?['displayName'] ?? 'Player';
                        final pos = map?['position'] ?? '';
                        final avg = map?['averageRating'];
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.gold.withOpacity(0.3),
                            child: Text(name[0].toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          title: Text(name, style: GoogleFonts.poppins(fontSize: 14)),
                          subtitle: Text('$pos${avg != null ? ' · ${avg.toStringAsFixed(1)}' : ''}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                        );
                      }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Matches (${matches.length})', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 12),
                    if (matches.isEmpty)
                      Text('No matches yet.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey))
                    else
                      ...matches.map((m) {
                        final map = m is Map<String, dynamic> ? m : {};
                        final date = map['date'];
                        final opp = map['opponent'] ?? 'TBD';
                        final result = map['result'] ?? '-';
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.sports_soccer, color: AppColors.primary),
                          title: Text(opp, style: GoogleFonts.poppins(fontSize: 14)),
                          subtitle: Text('$result · ${date != null ? _formatDate(date) : ''}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMatchDialog(context),
        backgroundColor: AppColors.gold,
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(dynamic d) {
    if (d is String) return d.split('T')[0];
    return d.toString();
  }

  void _showAddMatchDialog(BuildContext context) {
    final opp = TextEditingController();
    final date = TextEditingController(text: DateTime.now().toIso8601String().split('T')[0]);
    final result = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add match'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: opp, decoration: const InputDecoration(labelText: 'Opponent')),
              TextField(controller: date, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)')),
              TextField(controller: result, decoration: const InputDecoration(labelText: 'Result (e.g. 2-1)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              try {
                await ApiClient.instance.dio.put('/teams/${widget.teamId}', data: {
                  'match': {
                    'opponent': opp.text.trim().isEmpty ? null : opp.text.trim(),
                    'date': date.text.trim(),
                    'result': result.text.trim().isEmpty ? null : result.text.trim(),
                  },
                });
                if (context.mounted) {
                  ref.invalidate(teamsListProvider);
                  Navigator.pop(ctx);
                  _load();
                }
              } catch (_) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add match')));
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
