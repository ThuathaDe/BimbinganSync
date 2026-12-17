import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_models.dart';

class SupabaseService {
  SupabaseService._();
  static final instance = SupabaseService._();

  final SupabaseClient client = Supabase.instance.client;

  User? get currentUser => client.auth.currentUser;

  Future<UserProfile?> fetchMyProfile() async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    final data = await client.from('profiles').select().eq('id', uid).maybeSingle();
    return data == null ? null : UserProfile.fromMap(data);
  }

  Future<List<UserProfile>> fetchStudents() async {
    final data = await client
        .from('profiles')
        .select()
        .eq('role', 'mahasiswa')
        .order('nama');
    return (data as List).map((e) => UserProfile.fromMap(e)).toList();
  }

  Future<void> signIn(String email, String password) =>
      client.auth.signInWithPassword(email: email.trim(), password: password);

  Future<void> signUp({
    required String email,
    required String password,
    required String nama,
    required String nim,
    required String judulTa,
  }) =>
      client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'nama': nama.trim(),
          'nim_atau_nidn': nim.trim(),
          'judul_ta': judulTa.trim(),
        },
      );

  Future<void> signOut() => client.auth.signOut();

  Future<List<GuidanceSession>> fetchSessions() async {
    final data = await client
        .from('guidance_sessions')
        .select()
        .order('session_date', ascending: true);
    return (data as List).map((e) => GuidanceSession.fromMap(e)).toList();
  }

  Future<void> createSession({
    required UserProfile lecturer,
    required String title,
    required String sessionDate,
    required String startTime,
    required String endTime,
    required String room,
    required int quota,
  }) async {
    await client.from('guidance_sessions').insert({
      'lecturer_id': lecturer.id,
      'lecturer_name': lecturer.nama,
      'title': title.trim(),
      'session_date': sessionDate,
      'start_time': startTime,
      'end_time': endTime,
      'room': room.trim(),
      'quota': quota,
    });
  }

  Future<int> bookSlot({
    required String sessionId,
    required String topic,
    required String progressLink,
  }) async {
    final res = await client.rpc('book_guidance_slot', params: {
      'p_session_id': sessionId,
      'p_topic': topic.trim(),
      'p_progress_link': progressLink.trim(),
    });
    return (res as num).toInt();
  }

  Stream<List<QueueBooking>> streamBookings(String sessionId) {
    return client
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('session_id', sessionId)
        .order('queue_no', ascending: true)
        .map((rows) => rows.map((e) => QueueBooking.fromMap(e)).toList());
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await client.from('bookings').update({'status': status}).eq('id', bookingId);
  }

  Stream<List<RevisionItem>> streamRevisions(String studentId) {
    return client
        .from('revisions')
        .stream(primaryKey: ['id'])
        .eq('student_id', studentId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map((e) => RevisionItem.fromMap(e)).toList());
  }

  Future<void> addRevision({
    required String studentId,
    required String lecturerId,
    required String title,
    required String detail,
  }) async {
    await client.from('revisions').insert({
      'student_id': studentId,
      'lecturer_id': lecturerId,
      'title': title.trim(),
      'detail': detail.trim(),
      'status': 'perlu_revisi',
    });
    await client.from('profiles').update({'is_acc': false}).eq('id', studentId);
  }

  Future<void> submitRevisionFix(String revisionId, String note) async {
    await client.from('revisions').update({
      'status': 'menunggu_verifikasi',
      'student_note': note.trim(),
    }).eq('id', revisionId);
  }

  Future<void> verifyRevision({
    required String revisionId,
    required String studentId,
    required bool approve,
  }) async {
    await client.from('revisions').update({
      'status': approve ? 'terverifikasi' : 'perlu_revisi',
    }).eq('id', revisionId);
    if (!approve) {
      await client.from('profiles').update({'is_acc': false}).eq('id', studentId);
    }
  }

  Future<void> setFinalAcc(String studentId, bool value) async {
    await client.from('profiles').update({'is_acc': value}).eq('id', studentId);
  }
}
