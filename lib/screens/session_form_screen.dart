import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/app_models.dart';
import '../services/supabase_service.dart';

class SessionFormScreen extends StatefulWidget {
  final UserProfile profile;
  const SessionFormScreen({super.key, required this.profile});

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _titleCtrl = TextEditingController();
  final _roomCtrl = TextEditingController(text: 'Ruang Dosen TI-04');
  final _quotaCtrl = TextEditingController(text: '5');
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 11, minute: 30);
  bool _saving = false;

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul sesi wajib diisi.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await SupabaseService.instance.createSession(
        lecturer: widget.profile,
        title: _titleCtrl.text,
        sessionDate: DateFormat('yyyy-MM-dd').format(_date),
        startTime: _fmtTime(_start),
        endTime: _fmtTime(_end),
        room: _roomCtrl.text,
        quota: int.tryParse(_quotaCtrl.text) ?? 5,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _roomCtrl.dispose();
    _quotaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buka Sesi Baru')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Judul Sesi Bimbingan'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(DateFormat('yyyy-MM-dd').format(_date)),
            onPressed: () async {
              final p = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 180)),
              );
              if (p != null) setState(() => _date = p);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.access_time, size: 16),
                  label: Text('Mulai ${_fmtTime(_start)}'),
                  onPressed: () async {
                    final p = await showTimePicker(context: context, initialTime: _start);
                    if (p != null) setState(() => _start = p);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.access_time, size: 16),
                  label: Text('Selesai ${_fmtTime(_end)}'),
                  onPressed: () async {
                    final p = await showTimePicker(context: context, initialTime: _end);
                    if (p != null) setState(() => _end = p);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _roomCtrl,
            decoration: const InputDecoration(labelText: 'Ruangan'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _quotaCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Kuota Mahasiswa'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: kPrimaryIndigo,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Menyimpan...' : 'Publikasikan Sesi'),
          ),
        ],
      ),
    );
  }
}
