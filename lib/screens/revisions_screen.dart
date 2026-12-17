import 'package:flutter/material.dart';
import '../main.dart';
import '../models/app_models.dart';
import '../services/supabase_service.dart';

class RevisionsScreen extends StatefulWidget {
  final UserProfile profile;
  const RevisionsScreen({super.key, required this.profile});

  @override
  State<RevisionsScreen> createState() => _RevisionsScreenState();
}

class _RevisionsScreenState extends State<RevisionsScreen> {
  UserProfile? _selectedStudent;

  Future<void> _addRevisionDialog(String studentId) async {
    final titleCtrl = TextEditingController();
    final detailCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Poin Revisi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Judul poin revisi')),
            const SizedBox(height: 8),
            TextField(controller: detailCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Detail arahan')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      await SupabaseService.instance.addRevision(
        studentId: studentId,
        lecturerId: widget.profile.id,
        title: titleCtrl.text,
        detail: detailCtrl.text,
      );
    }
  }

  Future<void> _submitFixDialog(RevisionItem rev) async {
    final noteCtrl = TextEditingController(text: rev.studentNote);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tandai Sudah Diperbaiki'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Catatan singkat perbaikan...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kirim ke Dosen')),
        ],
      ),
    );
    if (ok == true) {
      await SupabaseService.instance.submitRevisionFix(rev.id, noteCtrl.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Checklist Revisi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
      body: p.isDosen
          ? FutureBuilder<List<UserProfile>>(
              future: SupabaseService.instance.fetchStudents(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final students = snap.data ?? [];
                if (students.isEmpty) {
                  return const Center(child: Text('Belum ada mahasiswa terdaftar.'));
                }
                _selectedStudent ??= students.first;
                final current = students.firstWhere((s) => s.id == _selectedStudent!.id, orElse: () => students.first);
                return Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: students.map((s) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s.nama.split(' ').first),
                              selected: s.id == current.id,
                              onSelected: (_) => setState(() => _selectedStudent = s),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Expanded(child: _buildRevisionList(current)),
                  ],
                );
              },
            )
          : _buildRevisionList(p),
    );
  }

  Widget _buildRevisionList(UserProfile student) {
    final isDosen = widget.profile.isDosen;
    return StreamBuilder<List<RevisionItem>>(
      stream: SupabaseService.instance.streamRevisions(student.id),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final revs = snap.data ?? [];
        final done = revs.where((r) => r.status == 'terverifikasi').length;
        final pct = revs.isEmpty ? 0.0 : done / revs.length;
        final canAcc = revs.isNotEmpty && done == revs.length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(student.nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        ),
                        Text(
                          student.isAcc ? 'SIAP ACC' : '${(pct * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: canAcc || student.isAcc ? kAccEmerald : kPrimaryIndigo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: pct,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(10),
                      color: canAcc ? kAccEmerald : kPrimaryIndigo,
                      backgroundColor: Colors.grey.shade200,
                    ),
                    const SizedBox(height: 6),
                    Text('$done dari ${revs.length} poin terverifikasi', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                  ],
                ),
              ),
            ),
            if (isDosen) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Poin Revisi'),
                      onPressed: () => _addRevisionDialog(student.id),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: canAcc ? kAccEmerald : Colors.grey.shade400,
                      ),
                      icon: Icon(canAcc ? Icons.verified : Icons.lock),
                      label: const Text('ACC Final'),
                      onPressed: canAcc
                          ? () => SupabaseService.instance.setFinalAcc(student.id, true)
                          : null,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (revs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Belum ada poin revisi.')),
              ),
            ...revs.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          if (r.detail.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(r.detail, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                          const SizedBox(height: 6),
                          Text('Status: ${r.status.replaceAll('_', ' ')}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          if (r.studentNote.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('Catatan mhs: ${r.studentNote}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          ],
                          if (!isDosen && r.status == 'perlu_revisi') ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: kPrimaryIndigo),
                                onPressed: () => _submitFixDialog(r),
                                child: const Text('Tandai Sudah Diperbaiki'),
                              ),
                            ),
                          ],
                          if (isDosen && r.status != 'terverifikasi') ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => SupabaseService.instance.verifyRevision(
                                      revisionId: r.id,
                                      studentId: student.id,
                                      approve: false,
                                    ),
                                    child: const Text('Ulangi'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(backgroundColor: kAccEmerald),
                                    onPressed: () => SupabaseService.instance.verifyRevision(
                                      revisionId: r.id,
                                      studentId: student.id,
                                      approve: true,
                                    ),
                                    child: const Text('Verifikasi'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        );
      },
    );
  }
}
