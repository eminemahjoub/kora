import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api/api_client.dart';
import '../../core/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import 'player_profile_screen.dart';

class PlayerRatingScreen extends ConsumerStatefulWidget {
  const PlayerRatingScreen({super.key});

  @override
  ConsumerState<PlayerRatingScreen> createState() => _PlayerRatingScreenState();
}

class _PlayerRatingScreenState extends ConsumerState<PlayerRatingScreen> {
  double _technique = 5;
  double _physique = 5;
  double _mentality = 5;
  double _tactics = 5;
  bool _loading = false;
  String? _insight;

  double get _overall => (_technique * 0.3 + _physique * 0.25 + _mentality * 0.25 + _tactics * 0.2);

  String get _aiInsight {
    final o = _overall;
    if (o >= 8) return 'Excellent performance. Keep it up!';
    if (o >= 6.5) return 'Solid display. Focus on weak areas.';
    if (o >= 5) return 'Average. Room for improvement.';
    return 'Work on fundamentals and consistency.';
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    _insight = _aiInsight;
    try {
      await ApiClient.instance.dio.post('/players/me/ratings', data: {
        'technique': _technique,
        'physique': _physique,
        'mentality': _mentality,
        'tactics': _tactics,
      });
      if (mounted) {
        ref.invalidate(playerProfileProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rating saved'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Create player profile first'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post-match rating'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Rate your performance (0–10)',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _SliderRow(label: 'Technique', value: _technique, onChanged: (v) => setState(() => _technique = v)),
            _SliderRow(label: 'Physique', value: _physique, onChanged: (v) => setState(() => _physique = v)),
            _SliderRow(label: 'Mentality', value: _mentality, onChanged: (v) => setState(() => _mentality = v)),
            _SliderRow(label: 'Tactics', value: _tactics, onChanged: (v) => setState(() => _tactics = v)),
            const SizedBox(height: 24),
            Card(
              color: AppColors.gold.withOpacity(0.15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AI overall', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    Text(_overall.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    const SizedBox(height: 8),
                    Text('Insight: $_insight', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Save rating', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _SliderRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              Text(value.toStringAsFixed(1), style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(activeTrackColor: AppColors.primary, thumbColor: AppColors.gold),
            child: Slider(
              value: value,
              min: 0,
              max: 10,
              divisions: 20,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
