class UserProfile {
  final String id;
  final String nama;
  final String nimAtauNidn;
  final String role; // 'mahasiswa' | 'dosen'
  final String judulTa;
  final bool isAcc;

  const UserProfile({
    required this.id,
    required this.nama,
    required this.nimAtauNidn,
    required this.role,
    required this.judulTa,
    required this.isAcc,
  });

  bool get isDosen => role == 'dosen';
  bool get isMahasiswa => role == 'mahasiswa';

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        id: m['id'] as String,
        nama: (m['nama'] ?? 'Pengguna') as String,
        nimAtauNidn: (m['nim_atau_nidn'] ?? '') as String,
        role: (m['role'] ?? 'mahasiswa') as String,
        judulTa: (m['judul_ta'] ?? '') as String,
        isAcc: (m['is_acc'] ?? false) as bool,
      );
}

class GuidanceSession {
  final String id;
  final String lecturerName;
  final String title;
  final String sessionDate;
  final String startTime;
  final String endTime;
  final String room;
  final int quota;

  const GuidanceSession({
    required this.id,
    required this.lecturerName,
    required this.title,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.quota,
  });

  factory GuidanceSession.fromMap(Map<String, dynamic> m) => GuidanceSession(
        id: m['id'] as String,
        lecturerName: (m['lecturer_name'] ?? 'Dosen Pembimbing') as String,
        title: (m['title'] ?? '') as String,
        sessionDate: (m['session_date'] ?? '') as String,
        startTime: (m['start_time'] ?? '') as String,
        endTime: (m['end_time'] ?? '') as String,
        room: (m['room'] ?? '') as String,
        quota: (m['quota'] ?? 5) as int,
      );
}

class QueueBooking {
  final String id;
  final String sessionId;
  final String studentId;
  final String studentName;
  final int queueNo;
  final String topic;
  final String progressLink;
  final String status; // menunggu | dipanggil | sedang | selesai

  const QueueBooking({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.studentName,
    required this.queueNo,
    required this.topic,
    required this.progressLink,
    required this.status,
  });

  factory QueueBooking.fromMap(Map<String, dynamic> m) => QueueBooking(
        id: m['id'] as String,
        sessionId: m['session_id'] as String,
        studentId: m['student_id'] as String,
        studentName: (m['student_name'] ?? 'Mahasiswa') as String,
        queueNo: (m['queue_no'] ?? 1) as int,
        topic: (m['topic'] ?? '') as String,
        progressLink: (m['progress_link'] ?? '') as String,
        status: (m['status'] ?? 'menunggu') as String,
      );
}

class RevisionItem {
  final String id;
  final String studentId;
  final String title;
  final String detail;
  final String status; // perlu_revisi | menunggu_verifikasi | terverifikasi
  final String studentNote;

  const RevisionItem({
    required this.id,
    required this.studentId,
    required this.title,
    required this.detail,
    required this.status,
    required this.studentNote,
  });

  factory RevisionItem.fromMap(Map<String, dynamic> m) => RevisionItem(
        id: m['id'] as String,
        studentId: m['student_id'] as String,
        title: (m['title'] ?? '') as String,
        detail: (m['detail'] ?? '') as String,
        status: (m['status'] ?? 'perlu_revisi') as String,
        studentNote: (m['student_note'] ?? '') as String,
      );
}
