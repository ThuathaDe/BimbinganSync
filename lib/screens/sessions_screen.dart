import 'package:flutter/material.dart';
import '../main.dart';
import '../models/app_models.dart';
import '../services/supabase_service.dart';
import 'session_form_screen.dart';
import 'booking_form_screen.dart';

class SessionsScreen extends StatefulWidget {
  final UserProfile profile;
  const SessionsScreen({super.key, required this.profile});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  late Future<List<GuidanceSession>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _future = SupabaseService.instance.fetchSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sesi Bimbingan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Chip(
              label: Text(
                p.isDosen ? 'Dosen' : 'Mahasiswa',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: kPrimaryIndigo),
              ),
              backgroundColor: kPrimaryIndigo.withOpacity(0.1),
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      floatingActionButton: p.isDosen
          ? FloatingActionButton(
              backgroundColor: kPrimaryIndigo,
              foregroundColor: Colors.white,
              onPressed: () async {
                final created = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => SessionFormScreen(profile: p)),
                );
                if (created == true) _reload();
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: FutureBuilder<List<GuidanceSession>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final sessions = snap.data ?? [];
            if (sessions.isEmpty) {
              return ListView(
                children: const [
                  Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: Text('Belum ada sesi bimbingan dibuka.')),
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = sessions[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: kAccEmerald.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Kuota ${s.quota}',
                                style: const TextStyle(color: kAccEmerald, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(s.lecturerName, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text('📅 ${s.sessionDate}', style: const TextStyle(fontSize: 12)),
                            Text('🕒 ${s.startTime}–${s.endTime}', style: const TextStyle(fontSize: 12)),
                            Text('📍 ${s.room}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        if (p.isMahasiswa) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: kPrimaryIndigo),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BookingFormScreen(session: s),
                                  ),
                                );
                              },
                              child: const Text('Booking Slot'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
