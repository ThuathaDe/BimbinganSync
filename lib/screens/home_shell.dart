import 'package:flutter/material.dart';
import '../main.dart';
import '../models/app_models.dart';
import 'sessions_screen.dart';
import 'queue_screen.dart';
import 'revisions_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  final UserProfile profile;
  const HomeShell({super.key, required this.profile});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final pages = [
      SessionsScreen(profile: p),
      QueueScreen(profile: p),
      RevisionsScreen(profile: p),
      ProfileScreen(profile: p),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        indicatorColor: kPrimaryIndigo.withOpacity(0.14),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Jadwal'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Antrean'),
          NavigationDestination(icon: Icon(Icons.checklist_rounded), label: 'Revisi'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
