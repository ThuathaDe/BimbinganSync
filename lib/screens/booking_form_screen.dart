import 'package:flutter/material.dart';
import '../main.dart';
import '../models/app_models.dart';
import '../services/supabase_service.dart';

class BookingFormScreen extends StatefulWidget {
  final GuidanceSession session;
  const BookingFormScreen({super.key, required this.session});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _topicCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (_topicCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bab / topik wajib diisi.')));
      return;
    }
    setState(() => _loading = true);
    try {
      final queueNo = await SupabaseService.instance.bookSlot(
        sessionId: widget.session.id,
        topic: _topicCtrl.text,
        progressLink: _linkCtrl.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking berhasil! Nomor antrean Anda: #0$queueNo')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal booking: $e'), backgroundColor: Colors.red.shade700),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Slot Bimbingan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${s.sessionDate} • ${s.startTime}–${s.endTime} • ${s.room}'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _topicCtrl,
            decoration: const InputDecoration(
              labelText: 'Bab / Topik yang Dibahas',
              hintText: 'Contoh: Review Bab 3 & ERD',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _linkCtrl,
            decoration: const InputDecoration(
              labelText: 'Tautan Dokumen Progres (Opsional)',
              hintText: 'https://docs.google.com/...',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: kPrimaryIndigo,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'Memproses...' : 'Konfirmasi Booking Slot'),
          ),
        ],
      ),
    );
  }
}
