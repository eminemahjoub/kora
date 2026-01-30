import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/app_colors.dart';

class PlayerSearchScreen extends ConsumerStatefulWidget {
  final String? teamId;
  final String? teamName;

  const PlayerSearchScreen({super.key, this.teamId, this.teamName});

  @override
  ConsumerState<PlayerSearchScreen> createState() => _PlayerSearchScreenState();
}

class _PlayerSearchScreenState extends ConsumerState<PlayerSearchScreen> {
  final _query = TextEditingController();
  List<Map<String, dynamic>> _players = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    try {
      final q = _query.text.trim();
      final res = await ApiClient.instance.dio.get('/players', queryParameters: q.isEmpty ? null : { 'q': q });
      final list = (res.data as List<dynamic>).cast<Map<String, dynamic>>();
      if (mounted) setState(() { _players = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _players = []; _loading = false; });
    }
  }

  Future<void> _addToTeam(String playerId) async {
    if (widget.teamId == null) return;
    try {
      final teamRes = await ApiClient.instance.dio.get('/teams/${widget.teamId}');
      final team = teamRes.data as Map<String, dynamic>;
      final playerIds = (team['playerIds'] as List<dynamic>?) ?? [];
      final ids = playerIds.map((e) => e is Map ? e['_id'] ?? e : e).toList();
      if (ids.contains(playerId)) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Already in team')));
        return;
      }
      ids.add(playerId);
      await ApiClient.instance.dio.put('/teams/${widget.teamId}', data: { 'playerIds': ids });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to team'), backgroundColor: Colors.green));
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.teamId != null ? 'Add player to ${widget.teamName ?? 'team'}' : 'Search players'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _query,
              decoration: InputDecoration(
                hintText: 'Name or position',
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) => _search(),
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _players.length,
                itemBuilder: (context, i) {
                  final p = _players[i];
                  final id = p['id'] as String?;
                  final name = p['displayName'] as String? ?? 'Player';
                  final position = p['position'] as String? ?? '';
                  final avg = p['averageRating'];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.2),
                        child: Text(name[0].toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                      title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                      subtitle: Text('$position${avg != null ? ' · ${avg.toStringAsFixed(1)}' : ''}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                      trailing: widget.teamId != null && id != null
                          ? IconButton(
                              icon: const Icon(Icons.add_circle, color: AppColors.gold),
                              onPressed: () => _addToTeam(id),
                            )
                          : null,
                      onTap: widget.teamId != null && id != null ? () => _addToTeam(id) : null,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
