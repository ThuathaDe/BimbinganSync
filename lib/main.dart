import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/app_models.dart';
import 'services/supabase_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_shell.dart';

// TODO: Ganti dengan URL & Anon Key project Supabase Anda
const String supabaseUrl = 'https://vuxjrsogzxhioyinzvno.supabase.co';
const String supabaseAnonKey = 'sb_publishable_QKZVYp1IEv5CdVvWXCKZXQ_nYIv6BtL';

const Color kPrimaryIndigo = Color(0xFF4338CA);
const Color kAccEmerald = Color(0xFF059669);
const Color kSurfaceSlate = Color(0xFFF8FAFC);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
  url: supabaseUrl,
  publishableKey: supabaseAnonKey,
);
  runApp(const BimbinganSyncApp());
}

class BimbinganSyncApp extends StatelessWidget {
  const BimbinganSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BimbinganSync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kPrimaryIndigo,
        scaffoldBackgroundColor: kSurfaceSlate,
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: SupabaseService.instance.client.auth.onAuthStateChange,
      builder: (context, _) {
        final session = SupabaseService.instance.client.auth.currentSession;
        if (session == null) return const LoginScreen();

        return FutureBuilder<UserProfile?>(
          future: SupabaseService.instance.fetchMyProfile(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            if (snap.data == null) return const LoginScreen();
            return HomeShell(profile: snap.data!);
          },
        );
      },
    );
  }
}
