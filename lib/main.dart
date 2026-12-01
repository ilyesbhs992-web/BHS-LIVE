import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hasConfig = supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  if (hasConfig) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  runApp(BhsLiveApp(connected: hasConfig));
}

class BhsLiveApp extends StatelessWidget {
  const BhsLiveApp({super.key, required this.connected});
  final bool connected;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const green = Color(0xFF064B3C);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BHS LIVE',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF092D25),
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
          primary: gold,
          secondary: const Color(0xFFE7BD69),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF064B3C),
          foregroundColor: Color(0xFFF5F0E6),
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      home: connected ? const AuthGate() : const SetupPage(),
    );
  }
}

class SetupPage extends StatelessWidget {
  const SetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.public, size: 76, color: Color(0xFFD4AF37)),
                const SizedBox(height: 18),
                const Text('BHS LIVE', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('CONNECT • STREAM • SHINE',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFE7BD69), letterSpacing: 1.2)),
                const SizedBox(height: 28),
                const Text(
                  'تم تجهيز واجهة البداية. للاتصال بمشروع Supabase نحتاج إعداد رابط المشروع ومفتاح anon داخل بيئة البناء.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                const Text(
                  'لا تضع service_role key أو كلمة مرور قاعدة البيانات داخل التطبيق.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFFFCC80)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (client.auth.currentSession != null) return const MainShell();
        return const AuthPage();
      },
    );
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
  bool creating = false;
  bool busy = false;
  String message = '';

  Future<void> submit() async {
    setState(() { busy = true; message = ''; });
    try {
      final auth = Supabase.instance.client.auth;
      if (creating) {
        await auth.signUp(email: email.text.trim(), password: password.text);
        message = 'تم إرسال طلب إنشاء الحساب. افحص بريدك إذا كان تأكيد البريد مفعّلاً.';
      } else {
        await auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
    } on AuthException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'تعذر إكمال العملية. تحقق من الاتصال والإعدادات.';
    } finally {
      if (mounted) setState(() { busy = false; });
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BHS LIVE')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.workspace_premium, color: Color(0xFFD4AF37), size: 64),
          const SizedBox(height: 12),
          Text(creating ? 'إنشاء حساب' : 'تسجيل الدخول',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(controller: email, keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder())),
          const SizedBox(height: 14),
          TextField(controller: password, obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder())),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(busy ? 'جارٍ التنفيذ...' : (creating ? 'إنشاء الحساب' : 'دخول')),
          ),
          TextButton(
            onPressed: busy ? null : () => setState(() { creating = !creating; message = ''; }),
            child: Text(creating ? 'لدي حساب بالفعل' : 'إنشاء حساب جديد'),
          ),
          if (message.isNotEmpty) Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [HomePage(), LivePage(), RoomsPage(), WalletPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BHS LIVE')),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.live_tv), label: 'مباشر'),
          NavigationDestination(icon: Icon(Icons.mic_none), label: 'الغرف'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'المحفظة'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.public, size: 72, color: Color(0xFFD4AF37)),
        SizedBox(height: 16),
        Text('مرحباً بك في BHS LIVE', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('CONNECT • STREAM • SHINE', style: TextStyle(color: Color(0xFFE7BD69))),
        SizedBox(height: 18),
        Text('هذه نسخة تأسيسية. سنربط الميزات تدريجياً ونختبرها قبل اعتبارها جاهزة.',
          textAlign: TextAlign.center),
      ]),
    ),
  );
}

class LivePage extends StatelessWidget {
  const LivePage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePlaceholder(
    icon: Icons.live_tv, title: 'البث المباشر',
    detail: 'واجهة مبدئية فقط. يلزم ربط مزود بث فيديو وخادم آمن قبل تشغيل البث الحقيقي.',
  );
}

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePlaceholder(
    icon: Icons.mic, title: 'الغرف الصوتية',
    detail: 'واجهة مبدئية فقط. المقاعد والصوت والدعوات تحتاج ربط خدمة صوت واختبارات.',
  );
}

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});
  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  bool loading = true;
  String result = 'جارٍ قراءة المحفظة...';

  @override
  void initState() {
    super.initState();
    loadWallet();
  }

  Future<void> loadWallet() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        setState(() { result = 'سجّل الدخول أولاً.'; loading = false; });
        return;
      }
      final row = await Supabase.instance.client
          .from('bhs_wallets')
          .select('free_coins, paid_coins, free_diamonds, paid_diamonds, withdrawable_earnings')
          .eq('user_id', user.id)
          .maybeSingle();
      if (row == null) {
        result = 'لا توجد محفظة بعد لهذا الحساب.';
      } else {
        result = 'العملات المجانية: ${row['free_coins']}\n'
            'العملات المدفوعة: ${row['paid_coins']}\n'
            'الماسات المجانية: ${row['free_diamonds']}\n'
            'الماسات المدفوعة: ${row['paid_diamonds']}\n'
            'الأرباح القابلة للسحب: ${row['withdrawable_earnings']}';
      }
    } catch (_) {
      result = 'تعذرت قراءة المحفظة. قد تكون هناك حاجة إلى إنشاء سجل المحفظة أو مراجعة صلاحيات القراءة.';
    }
    if (mounted) setState(() { loading = false; });
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.account_balance_wallet, size: 58, color: Color(0xFFD4AF37)),
        const SizedBox(height: 16),
        const Text('محفظتي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (loading) const CircularProgressIndicator(),
        SelectableText(result, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: loadWallet, child: const Text('تحديث')),
      ]),
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 42)),
          const SizedBox(height: 14),
          const Text('حسابي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SelectableText(user?.email ?? 'لا يوجد بريد مسجل'),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج'),
          ),
        ]),
      ),
    );
  }
}

class FeaturePlaceholder extends StatelessWidget {
  const FeaturePlaceholder({super.key, required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 64, color: const Color(0xFFD4AF37)),
        const SizedBox(height: 18),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(detail, textAlign: TextAlign.center),
      ]),
    ),
  );
}
