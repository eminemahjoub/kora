import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/app_colors.dart';

final fieldsListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ApiClient.instance.dio.get('/fields');
  final list = res.data as List<dynamic>;
  return list.cast<Map<String, dynamic>>();
});

/// Key: "fieldId|yyyy-MM-dd"
final fieldSlotsProvider = FutureProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, key) async {
  final parts = key.split('|');
  if (parts.length != 2) return null;
  final fieldId = parts[0];
  final dateStr = parts[1];
  final from = '${dateStr}T00:00:00.000Z';
  final to = '${dateStr}T23:59:59.999Z';
  try {
    final res = await ApiClient.instance.dio.get('/fields/$fieldId', queryParameters: { 'from': from, 'to': to });
    return res.data as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
});

final myBookingsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ApiClient.instance.dio.get('/fields/bookings/me');
  final list = res.data as List<dynamic>;
  return list.cast<Map<String, dynamic>>();
});

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedFieldId;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final fieldsAsync = ref.watch(fieldsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Field booking'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.light,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 90)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (d) => _selectedDay != null && _isSameDay(_selectedDay!, d),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            calendarFormat: CalendarFormat.month,
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: AppColors.gold.withOpacity(0.5), shape: BoxShape.circle),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: fieldsAsync.when(
              data: (fields) {
                if (fields.isEmpty) {
                  return Center(
                    child: Text(
                      'No fields available. Add fields from backend.',
                      style: GoogleFonts.poppins(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                if (_selectedFieldId == null) _selectedFieldId = fields.first['id'] as String?;
                final dateKey = _selectedDay != null ? _slotKey(_selectedFieldId!, _selectedDay!) : null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: DropdownButtonFormField<String>(
                        value: _selectedFieldId,
                        decoration: InputDecoration(
                          labelText: 'Field',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: fields.map((f) => DropdownMenuItem(value: f['id'] as String, child: Text('${f['name']} · ${f['location']}'))).toList(),
                        onChanged: (v) => setState(() {
                          _selectedFieldId = v;
                        }),
                      ),
                    ),
                    Expanded(
                      child: _selectedFieldId != null && _selectedDay != null && dateKey != null
                          ? _SlotsList(
                              fieldId: _selectedFieldId!,
                              slotKey: dateKey,
                              selectedDay: _selectedDay!,
                              onBooked: () {
                                ref.invalidate(myBookingsProvider);
                                ref.invalidate(fieldSlotsProvider(dateKey));
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ListTile(
        title: const Text('My bookings'),
        leading: const Icon(Icons.calendar_today, color: AppColors.primary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _slotKey(String fieldId, DateTime day) {
    final y = day.year;
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '$fieldId|$y-$m-$d';
  }
}

class _SlotsList extends ConsumerWidget {
  final String fieldId;
  final String slotKey;
  final DateTime selectedDay;
  final VoidCallback onBooked;

  const _SlotsList({required this.fieldId, required this.slotKey, required this.selectedDay, required this.onBooked});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsAsync = ref.watch(fieldSlotsProvider(slotKey));

    return slotsAsync.when(
      data: (fieldData) {
        if (fieldData == null) return const Center(child: Text('Failed to load slots'));
        final slots = (fieldData['slots'] as List<dynamic>?) ?? [];
        final daySlots = slots.where((s) {
          final start = DateTime.tryParse(s['start']?.toString() ?? '');
          return start != null && start.year == selectedDay.year && start.month == selectedDay.month && start.day == selectedDay.day;
        }).toList();
        if (daySlots.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('No slots for this day', style: GoogleFonts.poppins(color: Colors.grey)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _bookSlot(context, ref, fieldId, slotKey, selectedDay, selectedDay.add(const Duration(hours: 1)), onBooked),
                  icon: const Icon(Icons.add),
                  label: const Text('Book a slot'),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...daySlots.map((s) {
              final start = s['start']?.toString() ?? '';
              final end = s['end']?.toString() ?? '';
              final booked = s['booked'] == true;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(booked ? Icons.block : Icons.schedule, color: booked ? Colors.grey : AppColors.primary),
                  title: Text('${_formatTime(start)} – ${_formatTime(end)}', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  subtitle: Text(booked ? 'Booked' : 'Available', style: GoogleFonts.poppins(fontSize: 12, color: booked ? Colors.grey : Colors.green)),
                  trailing: booked ? null : IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.gold),
                    onPressed: () {
                      final startDt = DateTime.tryParse(start);
                      final endDt = DateTime.tryParse(end);
                      if (startDt != null && endDt != null) _bookSlot(context, ref, fieldId, slotKey, startDt, endDt, onBooked);
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _bookSlot(context, ref, fieldId, slotKey, selectedDay, selectedDay.add(const Duration(hours: 1)), onBooked),
              icon: const Icon(Icons.add),
              label: const Text('Book new slot'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  String _formatTime(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _bookSlot(BuildContext context, WidgetRef ref, String fieldId, String slotKey, DateTime start, DateTime end, VoidCallback onBooked) async {
    try {
      await ApiClient.instance.dio.post('/fields/$fieldId/slots', data: {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Slot booked'), backgroundColor: Colors.green));
        ref.invalidate(fieldSlotsProvider(slotKey));
        onBooked();
      }
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to book slot')));
    }
  }
}

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings'), backgroundColor: AppColors.primary, foregroundColor: AppColors.light),
      body: bookingsAsync.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Text('No bookings yet', style: GoogleFonts.poppins(color: Colors.grey)),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myBookingsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (context, i) {
                final b = bookings[i];
                final start = b['start']?.toString() ?? '';
                final end = b['end']?.toString() ?? '';
                final fieldName = b['fieldName'] as String? ?? 'Field';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.place, color: AppColors.primary),
                    title: Text(fieldName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    subtitle: Text('$start – $end', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                    trailing: (b['paid'] == true) ? const Icon(Icons.check_circle, color: Colors.green) : null,
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
