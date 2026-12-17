import 'package:flutter/material.dart';
import '../main.dart';
import '../models/app_models.dart';
import '../services/supabase_service.dart';

class ProfileScreen extends StatelessWidget {
  final UserProfile profile;
  const ProfileScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final initials = profile.nama.isNotEmpty
        ? profile.nama.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'BS';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Pengguna', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: kPrimaryIndigo,
                    foregroundColor: Colors.white,
                    child: Text(initials, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  Text(profile.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    profile.isDosen ? 'Dosen Pembimbing' : 'Mahasiswa • ${profile.nimAtauNidn}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Email', style: TextStyle(fontSize: 13, color: Colors.black54)),
                  trailing: Text(SupabaseService.instance.currentUser?.email ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Status ACC', style: TextStyle(fontSize: 13, color: Colors.black54)),
                  trailing: Text(
                    profile.isDosen ? '-' : (profile.isAcc ? 'Siap ACC' : 'Dalam Revisi'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: profile.isAcc ? kAccEmerald : kPrimaryIndigo,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
            onPressed: () => SupabaseService.instance.signOut(),
          ),
        ],
      ),
    );
  }
}
