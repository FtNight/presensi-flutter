import 'package:flutter/material.dart';
import 'package:presensi_flutter/config/api_config.dart';
import 'package:presensi_flutter/screens/home_screen.dart';
import 'package:presensi_flutter/screens/login_screen.dart';
import 'package:presensi_flutter/services/api_service.dart';

void main() {
  runApp(const PresensiApp());
}

class PresensiApp extends StatelessWidget {
  const PresensiApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Presensi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: home ?? const SessionCheckScreen(),
    );
  }
}

class SessionCheckScreen extends StatefulWidget {
  const SessionCheckScreen({super.key});

  @override
  State<SessionCheckScreen> createState() => _SessionCheckScreenState();
}

class _SessionCheckScreenState extends State<SessionCheckScreen> {
  bool _checking = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    setState(() {
      _checking = true;
      _errorMessage = null;
    });

    await ApiService.instance.init();
    final token = await ApiConfig.getToken();

    if (token == null || token.isEmpty) {
      if (!mounted) return;
      _goToLogin();
      return;
    }

    try {
      final user = await ApiService.instance.getCurrentUser();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(initialUser: user)),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await ApiConfig.clearToken();
        if (!mounted) return;
        _goToLogin();
        return;
      }
      if (!mounted) return;
      setState(() {
        _checking = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _errorMessage = 'Gagal memeriksa sesi login.';
      });
    }
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _checking
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Memeriksa sesi...'),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage ?? 'Terjadi kesalahan koneksi.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _checkSession,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () async {
                        await ApiConfig.clearToken();
                        if (!mounted) return;
                        _goToLogin();
                      },
                      child: const Text('Ke Halaman Login'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
