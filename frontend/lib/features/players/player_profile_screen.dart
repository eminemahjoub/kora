import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart' show RadarChart, RadarChartData, RadarDataSet, RadarEntry, RadarChartTitle;
import '../../core/api/api_client.dart';
import '../../core/theme/app_colors.dart';
import 'player_rating_screen.dart';

class PlayerProfile {
  final String id;
  final String displayName;
  final String position;
  final int age;
  final double? height;
  final double? weight;
  final List<Map<String, dynamic>> ratings;
  final double averageRating;

  PlayerProfile({
    required this.id,
    required this.displayName,
    required this.position,
    required this.age,
    this.height,
    this.weight,
    required this.ratings,
    required this.averageRating,
  });

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      position: json['position'] as String,
      age: (json['age'] as num).toInt(),
      height: json['height'] != null ? (json['height'] as num).toDouble() : null,
      weight: json['weight'] != null ? (json['weight'] as num).toDouble() : null,
      ratings: (json['ratings'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [],
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
    );
  }

  double get lastTechnique => ratings.isNotEmpty ? (ratings.last['technique'] as num).toDouble() : 0;
  double get lastPhysique => ratings.isNotEmpty ? (ratings.last['physique'] as num).toDouble() : 0;
  double get lastMentality => ratings.isNotEmpty ? (ratings.last['mentality'] as num).toDouble() : 0;
  double get lastTactics => ratings.isNotEmpty ? (ratings.last['tactics'] as num).toDouble() : 0;
}

final playerProfileProvider = FutureProvider.autoDispose<PlayerProfile?>((ref) async {
  try {
    final res = await ApiClient.instance.dio.get('/players/me');
    return PlayerProfile.fromJson(res.data as Map<String, dynamic>);
  } catch (_) {
    return null;
  }
});

class PlayerProfileScreen extends ConsumerWidget {
  const PlayerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(playerProfileProvider);
    final authUser = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_chart),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PlayerRatingScreen()),
            ),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return _CreateProfilePrompt(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditPlayerProfileScreen()),
              ),
            );
          }
          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                _ProfileHeader(profile: profile),
                const TabBar(
                  labelColor: AppColors.primary,
                  tabs: [Tab(text: 'Overview'), Tab(text: 'Stats')],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _OverviewTab(profile: profile),
                      _StatsTab(profile: profile),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: profileAsync.value != null
          ? FloatingActionButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditPlayerProfileScreen()),
              ),
              backgroundColor: AppColors.gold,
              child: const Icon(Icons.edit),
            )
          : null,
    );
  }
}

class _CreateProfilePrompt extends StatelessWidget {
  final VoidCallback onTap;

  const _CreateProfilePrompt({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add, size: 64, color: AppColors.primary.withOpacity(0.6)),
            const SizedBox(height: 16),
            Text(
              'Create your player profile',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add position, age and get rated after matches.',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Create profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final PlayerProfile profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.primary.withOpacity(0.08),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.gold.withOpacity(0.3),
            child: Text(
              profile.displayName.isNotEmpty ? profile.displayName[0].toUpperCase() : '?',
              style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.dark),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName,
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(profile.position, style: GoogleFonts.poppins(color: AppColors.primary)),
                Text('Age ${profile.age}', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _Chip(label: 'Avg', value: profile.averageRating.toStringAsFixed(1)),
                    const SizedBox(width: 8),
                    Text('${profile.ratings.length} ratings', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String value;

  const _Chip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('$label $value', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final PlayerProfile profile;

  const _OverviewTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (profile.height != null || profile.weight != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (profile.height != null) _StatItem(label: 'Height', value: '${profile.height} cm'),
                  if (profile.weight != null) _StatItem(label: 'Weight', value: '${profile.weight} kg'),
                ],
              ),
            ),
          ),
        if (profile.ratings.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No ratings yet. Add a post-match rating to see stats.',
              style: GoogleFonts.poppins(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          )
        else
          ...profile.ratings.reversed.take(5).map((r) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('Overall ${(r['overall'] as num).toStringAsFixed(1)}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    'T:${r['technique']} P:${r['physique']} M:${r['mentality']} Tac:${r['tactics']}',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ),
              )),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
        Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _StatsTab extends StatelessWidget {
  final PlayerProfile profile;

  const _StatsTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile.ratings.isEmpty) {
      return Center(
        child: Text(
          'Add ratings to see radar chart',
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
      );
    }
    final t = profile.lastTechnique;
    final p = profile.lastPhysique;
    final m = profile.lastMentality;
    final tac = profile.lastTactics;
    final entries = [
      RadarEntry(value: t),
      RadarEntry(value: p),
      RadarEntry(value: m),
      RadarEntry(value: tac),
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text('Last rating (radar)', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: RadarChart(
              RadarChartData(
                dataSets: [
                  RadarDataSet(
                    dataEntries: entries,
                    fillColor: AppColors.primary.withOpacity(0.3),
                    borderColor: AppColors.primary,
                    borderWidth: 2,
                  ),
                ],
                tickCount: 5,
                ticksTextStyle: GoogleFonts.poppins(fontSize: 10),
                tickBorderData: BorderSide(color: Colors.grey.withOpacity(0.5)),
                getTitle: (i, angle) => RadarChartTitle(text: ['Technique', 'Physique', 'Mentality', 'Tactics'][i], angle: angle),
                titleTextStyle: GoogleFonts.poppins(fontSize: 12),
              ),
              swapAnimationDuration: const Duration(milliseconds: 400),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _Chip(label: 'T', value: t.toStringAsFixed(1)),
              _Chip(label: 'P', value: p.toStringAsFixed(1)),
              _Chip(label: 'M', value: m.toStringAsFixed(1)),
              _Chip(label: 'Tac', value: tac.toStringAsFixed(1)),
            ],
          ),
        ],
      ),
    );
  }
}

class EditPlayerProfileScreen extends ConsumerStatefulWidget {
  const EditPlayerProfileScreen({super.key});

  @override
  ConsumerState<EditPlayerProfileScreen> createState() => _EditPlayerProfileScreenState();
}

class _EditPlayerProfileScreenState extends ConsumerState<EditPlayerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _position = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _displayName.dispose();
    _position.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiClient.instance.dio.put('/players/me', data: {
        'displayName': _displayName.text.trim(),
        'position': _position.text.trim(),
        'age': int.tryParse(_age.text) ?? 0,
        'height': double.tryParse(_height.text),
        'weight': double.tryParse(_weight.text),
      });
      if (mounted) {
        ref.invalidate(playerProfileProvider);
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile'), backgroundColor: AppColors.primary, foregroundColor: AppColors.light),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _displayName,
                decoration: const InputDecoration(labelText: 'Display name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _position,
                decoration: const InputDecoration(labelText: 'Position (e.g. Striker, Midfielder)'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _age,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (int.tryParse(v) == null) return 'Number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _height,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Height (cm, optional)'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weight,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Weight (kg, optional)'),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _loading ? null : _save,
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _loading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
