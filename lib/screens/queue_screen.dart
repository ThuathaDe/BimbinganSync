import 'package:flutter/material.dart';
import '../main.dart';
import '../models/app_models.dart';
import '../services/supabase_service.dart';

class QueueScreen extends StatefulWidget {
  final UserProfile profile;
  const QueueScreen({super.key, required this.profile});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  String? _selectedSessionId;

  Future<void> _callNext(List<QueueBooking> list) async {
    final active = list.where((b) => b.status == 'dipanggil' || b.status == 'sedang').toList();
    for (final a in active) {
      await SupabaseService.instance.updateBookingStatus(a.id, 'selesai');
    }
    final next = list.where((b) => b.status == 'menunggu').firstOrNull;
    if (next != null) {
      await SupabaseService.instance.updateBookingStatus(next.id, 'dipanggil');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Antrean Live', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
      body: FutureBuilder<List<GuidanceSession>>(
        future: SupabaseService.instance.fetchSessions(),
        builder: (context, sesSnap) {
          if (sesSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final sessions = sesSnap.data ?? [];
          if (sessions.isEmpty) {
            return const Center(child: Text('Belum ada sesi aktif.'));
          }
          _selectedSessionId ??= sessions.first.id;
          final currentId = sessions.any((s) => s.id == _selectedSessionId)
              ? _selectedSessionId!
              : sessions.first.id;

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: sessions.map((s) {
                    final sel = s.id == currentId;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s.title),
                        selected: sel,
                        onSelected: (_) => setState(() => _selectedSessionId = s.id),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<QueueBooking>>(
                  stream: SupabaseService.instance.streamBookings(currentId),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final list = snap.data ?? [];
                    final active = list.where((b) => b.status == 'dipanggil' || b.status == 'sedang').firstOrNull;
                    final mine = list.where((b) => b.studentId == p.id).firstOrNull;

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (p.isDosen)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('GILIRAN AKTIF',
                                          style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(
                                        active == null
                                            ? 'Belum ada giliran'
                                            : '#0${active.queueNo} • ${active.studentName}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: kAccEmerald),
                                  onPressed: () => _callNext(list),
                                  child: const Text('Panggil'),
                                ),
                              ],
                            ),
                          )
                        else if (mine != null)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                children: [
                                  const Text('Nomor Antrean Anda', style: TextStyle(fontSize: 12, color: Colors.black54)),
                                  Text('#0${mine.queueNo}',
                                      style: const TextStyle(
                                          fontSize: 38, fontWeight: FontWeight.w800, color: kPrimaryIndigo)),
                                  Chip(label: Text(mine.status.toUpperCase())),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 14),
                        ...list.map((b) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    child: Text('#${b.queueNo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                  title: Text(b.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  subtitle: Text('${b.topic} • ${b.status}', style: const TextStyle(fontSize: 12)),
                                  trailing: p.isDosen && b.status != 'selesai'
                                      ? TextButton(
                                          onPressed: () => SupabaseService.instance.updateBookingStatus(
                                            b.id,
                                            b.status == 'sedang' ? 'selesai' : 'sedang',
                                          ),
                                          child: Text(b.status == 'sedang' ? 'Selesai' : 'Mulai'),
                                        )
                                      : null,
                                ),
                              ),
                            )),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
