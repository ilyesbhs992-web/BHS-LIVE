import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const emerald = Color(0xFF064B3C);
const gold = Color(0xFFD4AF37);
final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (url.isNotEmpty && key.isNotEmpty) {
    await Supabase.initialize(url: url, anonKey: key);
  }

  runApp(const BhsLiveApp());
}

class BhsLiveApp extends StatelessWidget {
  const BhsLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BHS LIVE',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF092D25),
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: emerald,
          foregroundColor: gold,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (Supabase.instance.client.auth.currentSession == null) {
      return const AuthPage();
    }

    return const MainShell();
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool signup = false;
  bool busy = false;

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      if (signup) {
        await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.mic, color: gold, size: 70),
              const SizedBox(height: 12),
              const Text('BHS LIVE',
                  style: TextStyle(
                    color: gold,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  )),
              const Text('CONNECT • STREAM • SHINE'),
              const SizedBox(height: 35),
              TextField(
                controller: email,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: busy ? null : submit,
                child: Text(busy
                    ? 'يرجى الانتظار...'
                    : signup
                        ? 'إنشاء حساب'
                        : 'تسجيل الدخول'),
              ),
              TextButton(
                onPressed: () => setState(() => signup = !signup),
                child: Text(signup
                    ? 'لديك حساب؟ تسجيل الدخول'
                    : 'إنشاء حساب جديد'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}