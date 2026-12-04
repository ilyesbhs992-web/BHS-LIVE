
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const emerald = Color(0xFF064B3C);
const deepGreen = Color(0xFF092D25);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFE7BD69);
const ivory = Color(0xFFF5F0E6);

SupabaseClient get supabase => Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (url.isEmpty || key.isEmpty) {
    runApp(const SetupApp());
    return;
  }

  try {
    await Supabase.initialize(url: url, anonKey: key);
    runApp(const BhsLiveApp());
  } catch (e) {
    runApp(ErrorApp(message: e.toString()));
  }
}

class SetupApp extends StatelessWidget {
  const SetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: deepGreen,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'BHS LIVE\n\nيجب إعداد مفاتيح Supabase في GitHub Secrets.',
              textAlign: TextAlign.center,
              style: TextStyle(color: ivory, fontSize: 20),
            ),
          ),
        ),
      ),
    );
  }
}

class ErrorApp extends StatelessWidget {
  final String message;
  const ErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: deepGreen,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'تعذر الاتصال بـ Supabase\n$message',
              style: const TextStyle(color: ivory),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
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
        scaffoldBackgroundColor: deepGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: emerald,
          foregroundColor: gold,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: deepGreen,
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
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentUser == null) {
          return const AuthPage();
        }
        return const MainShell();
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
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLogin = true;
  bool loading = false;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.length < 6) {
      showMessage(context, 'أدخل البريد وكلمة مرور من 6 أحرف على الأقل');
      return;
    }

    setState(() => loading = true);

    try {
      if (isLogin) {
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } else {
        final result = await supabase.auth.signUp(
          email: email,
          password: password,
        );

        if (result.session == null && mounted) {
          showMessage(context, 'تحقق من بريدك الإلكتروني لتفعيل الحساب');
        }
      }
    } on AuthException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (e) {
      if (mounted) showMessage(context, 'حدث خطأ: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.headphones, color: gold, size: 75),
              const SizedBox(height: 12),
              const Text(
                'BHS LIVE',
                style: TextStyle(
                  color: gold,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'CONNECT • STREAM • SHINE',
                style: TextStyle(color: lightGold),
              ),
              const SizedBox(height: 35),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  child: Text(loading
                      ? 'يرجى الانتظار...'
                      : isLogin
                          ? 'تسجيل الدخول'
                          : 'إنشاء حساب'),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => isLogin = !isLogin),
                child: Text(isLogin
                    ? 'ليس لديك حساب؟ أنشئ حسابًا'
                    : 'لديك حساب؟ سجل الدخول'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  final pages = const [
    HomePage(),
    LivePage(),
    RoomsPage(),
    WalletPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: emerald,
        indicatorColor: gold.withValues(alpha: 0.2),
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) {
          setState(() => selectedIndex = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.videocam_outlined),
            label: 'البث',
          ),
          NavigationDestination(
            icon: Icon(Icons.headphones),
            label: 'الغرف',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'المحفظة',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BHS LIVE')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.public, color: gold, size: 85),
            SizedBox(height: 20),
            Text(
              'مرحباً بك في عالم BHS LIVE',
              style: TextStyle(color: gold, fontSize: 22),
            ),
            SizedBox(height: 10),
            Text(
              'CONNECT • STREAM • SHINE',
              style: TextStyle(color: lightGold),
            ),
          ],
        ),
      ),
    );
  }
}

class LivePage extends StatelessWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('البث المباشر')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam, color: gold, size: 70),
            SizedBox(height: 15),
            Text('قسم البث المباشر قيد التجهيز'),
            SizedBox(height: 8),
            Text(
              'سيتم ربط البث بمزود بث مباشر لاحقاً',
              style: TextStyle(color: lightGold),
            ),
          ],
        ),
      ),
    );
  }
}

class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  bool loading = true;
  List<Map<String, dynamic>> rooms = [];

  @override
  void initState() {
    super.initState();
    loadRooms();
  }

  Future<void> loadRooms() async {
    setState(() => loading = true);
    try {
      final result = await supabase
          .from('audio_rooms')
          .select()
          .order('created_at', ascending: false);

      rooms = List<Map<String, dynamic>>.from(result);
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر تحميل الغرف: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  
Future<void> createRoom() async {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  bool privateRoom = false;

  try {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('إنشاء غرفة جديدة'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'اسم الغرفة',
                      ),
                    ),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'وصف الغرفة',
                      ),
                    ),
                    SwitchListTile(
                      value: privateRoom,
                      title: const Text('غرفة خاصة'),
                      onChanged: (value) {
                        setDialogState(() {
                          privateRoom = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('إنشاء'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) {
      showMessage(context, 'اكتب اسم الغرفة أولاً');
      return;
    }

    final result = await supabase
        .from('audio_rooms')
        .insert({
          'owner_id': supabase.auth.currentUser!.id,
          'title': title,
          'description': description,
          'is_private': privateRoom,
          'status': 'active',
          'is_locked': false,
        })
        .select()
        .single();

    if (!mounted) return;

    await loadRooms();

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoomPage(room: result),
      ),
    );
  } catch (e) {
    if (mounted) {
      showMessage(context, 'خطأ إنشاء الغرفة: $e');
    }
  } finally {
    titleController.dispose();
    descriptionController.dispose();
  }
}


  Future<void> enterRoom(Map<String, dynamic> room) async {
    final isOwner = room['owner_id'] == supabase.auth.currentUser!.id;
    String? code;

    if (room['is_locked'] == true && !isOwner) {
      final controller = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('الغرفة مقفلة'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'رمز الدخول'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text),
              child: const Text('دخول'),
            ),
          ],
        ),
      );
      controller.dispose();
      if (result == null) return;
      code = result;
    }

    try {
      await supabase.rpc(
        'bhs_enter_room',
        params: {
          'p_room_id': room['id'],
          'p_code': code,
        },
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RoomPage(room: room)),
      );
    } catch (e) {
      if (mounted) {
        showMessage(context, 'لم نتمكن من دخول الغرفة. قد تحتاج إلى دعوة أو رمز صحيح.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الغرف الصوتية'),
        actions: [
          IconButton(
            onPressed: loadRooms,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        foregroundColor: deepGreen,
        onPressed: createRoom,
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : rooms.isEmpty
              ? const Center(child: Text('لا توجد غرف حالياً. أنشئ غرفتك الأولى.'))
              : RefreshIndicator(
                  onRefresh: loadRooms,
                  child: ListView.builder(
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return Card(
                        color: emerald,
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: Icon(
                            room['is_private'] == true
                                ? Icons.lock
                                : Icons.headphones,
                            color: gold,
                          ),
                          title: Text(room['title'] ?? 'غرفة بدون اسم'),
                          subtitle: Text(
                            room['description'] ?? 'غرفة صوتية',
                          ),
                          trailing: Icon(
                            room['is_locked'] == true
                                ? Icons.lock
                                : Icons.arrow_forward_ios,
                            color: gold,
                          ),
                          onTap: () => enterRoom(room),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class RoomPage extends StatefulWidget {
  final Map<String, dynamic> room;

  const RoomPage({super.key, required this.room});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  final messageController = TextEditingController();

  List<Map<String, dynamic>> messages = [];
  List<Map<String, dynamic>> seats = [];
  List<Map<String, dynamic>> requests = [];

  bool loading = true;
  bool busy = false;

  String get roomId => widget.room['id'].toString();
  String get userId => supabase.auth.currentUser!.id;
  bool get isOwner => widget.room['owner_id'] == userId;

  @override
  void initState() {
    super.initState();
    loadRoom();
  }

  Future<void> loadRoom() async {
    try {
      final messageResult = await supabase
          .from('room_messages')
          .select()
          .eq('room_id', roomId)
          .order('created_at', ascending: true);

      final seatResult = await supabase
          .from('room_seats')
          .select()
          .eq('room_id', roomId)
          .order('seat_number');

      messages = List<Map<String, dynamic>>.from(messageResult);
      seats = List<Map<String, dynamic>>.from(seatResult);

      if (isOwner) {
        final requestResult = await supabase
            .from('room_mic_requests')
            .select()
            .eq('room_id', roomId)
            .eq('status', 'pending')
            .order('created_at');

        requests = List<Map<String, dynamic>>.from(requestResult);
      }
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر تحديث الغرفة: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> sendMessage() async {
    final content = messageController.text.trim();
    if (content.isEmpty) return;

    messageController.clear();

    try {
      await supabase.from('room_messages').insert({
        'room_id': roomId,
        'user_id': userId,
        'content': content,
      });
      await loadRoom();
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر إرسال الرسالة: $e');
    }
  }

  Future<void> requestMic() async {
    try {
      await supabase.rpc(
        'bhs_request_room_mic',
        params: {
          'p_room_id': roomId,
          'p_seat_number': 1,
        },
      );
      if (mounted) showMessage(context, 'تم إرسال طلب المايك لصاحب الغرفة');
      await loadRoom();
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر طلب المايك: $e');
    }
  }

  Future<void> reviewRequest(String requestId, bool approve) async {
    try {
      await supabase.rpc(
        'bhs_review_room_mic_request',
        params: {
          'p_request_id': requestId,
          'p_approve': approve,
        },
      );
      await loadRoom();
      if (mounted) {
        showMessage(
          context,
          approve ? 'تمت الموافقة على الطلب' : 'تم رفض الطلب',
        );
      }
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر تنفيذ الطلب: $e');
    }
  }

  Future<void> changeLock() async {
    final currentlyLocked = widget.room['is_locked'] == true;
    String? code;

    if (!currentlyLocked) {
      final controller = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('قفل الغرفة'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'ضع رمزاً سرياً',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text),
              child: const Text('قفل'),
            ),
          ],
        ),
      );
      controller.dispose();

      if (result == null || result.trim().isEmpty) return;
      code = result.trim();
    }

    try {
      await supabase.rpc(
        'bhs_set_room_lock',
        params: {
          'p_room_id': roomId,
          'p_locked': !currentlyLocked,
          'p_code': code,
        },
      );

      setState(() {
        widget.room['is_locked'] = !currentlyLocked;
      });

      if (mounted) {
        showMessage(
          context,
          currentlyLocked ? 'تم فتح الغرفة' : 'تم قفل الغرفة',
        );
      }
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر تغيير القفل: $e');
    }
  }

  Future<void> leaveRoom() async {
    if (busy) return;
    setState(() => busy = true);

    try {
      if (!isOwner) {
        await supabase.rpc(
          'bhs_leave_room',
          params: {'p_room_id': roomId},
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر الخروج من الغرفة: $e');
    }

    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room['title'] ?? 'الغرفة'),
        actions: [
          if (isOwner)
            IconButton(
              onPressed: changeLock,
              icon: Icon(
                widget.room['is_locked'] == true
                    ? Icons.lock_open
                    : Icons.lock,
              ),
            ),
          IconButton(
            onPressed: loadRoom,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: emerald,
                  child: Column(
                    children: [
                      const Icon(
                        Icons.headphones,
                        color: gold,
                        size: 45,
                      ),
                      Text(
                        widget.room['description'] ?? 'مرحباً بكم',
                        style: const TextStyle(color: ivory),
                      ),
                      const SizedBox(height: 10),
                      if (!isOwner)
                        ElevatedButton.icon(
                          onPressed: requestMic,
                          icon: const Icon(Icons.mic),
                          label: const Text('طلب الصعود إلى المايك'),
                        ),
                      if (isOwner)
                        const Text(
                          'أنت صاحب الغرفة وتتحكم في طلبات المايك',
                          style: TextStyle(color: lightGold),
                        ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    'المقاعد الصوتية',
                    style: TextStyle(color: gold, fontSize: 18),
                  ),
                ),
                SizedBox(
                  height: 95,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: seats.map((seat) {
                      final occupied = seat['user_id'] != null;
                      return Container(
                        width: 82,
                        margin: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: emerald,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: gold),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              occupied ? Icons.person : Icons.mic_none,
                              color: gold,
                            ),
                            Text('مقعد ${seat['seat_number']}'),
                            if (occupied)
                              Text(
                                seat['is_muted'] == true ? 'مكتوم' : 'مشغول',
                                style: const TextStyle(fontSize: 10),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                if (isOwner && requests.isNotEmpty)
                  Expanded(
                    flex: 2,
                    child: ListView(
                      children: requests.map((request) {
                        return ListTile(
                          title: Text('طلب مايك: ${request['user_id']}'),
                          trailing: Wrap(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                onPressed: () => reviewRequest(
                                  request['id'].toString(),
                                  true,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.cancel,
                                  color: Colors.red,
                                ),
                                onPressed: () => reviewRequest(
                                  request['id'].toString(),
                                  false,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const Divider(color: gold),
                const Text(
                  'محادثة الغرفة',
                  style: TextStyle(color: gold),
                ),
                Expanded(
                  flex: 4,
                  child: ListView.builder(
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.person,
                          color: gold,
                        ),
                        title: Text(message['content'] ?? ''),
                        subtitle: Text(
                          message['user_id'] == userId
                              ? 'أنت'
                              : 'مشارك',
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: messageController,
                          decoration: const InputDecoration(
                            hintText: 'اكتب رسالة...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: sendMessage,
                        icon: const Icon(Icons.send, color: gold),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton.icon(
                    onPressed: busy ? null : leaveRoom,
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('مغادرة الغرفة'),
                  ),
                ),
              ],
            ),
    );
  }
}

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  Map<String, dynamic>? wallet;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadWallet();
  }

  Future<void> loadWallet() async {
    try {
      final result = await supabase
          .from('bhs_wallets')
          .select()
          .eq('user_id', supabase.auth.currentUser!.id)
          .maybeSingle();

      wallet = result;
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر تحميل المحفظة: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  Widget walletItem(String title, dynamic value, IconData icon) {
    return Card(
      color: emerald,
      child: ListTile(
        leading: Icon(icon, color: gold, size: 30),
        title: Text(title),
        trailing: Text(
          '${value ?? 0}',
          style: const TextStyle(color: gold, fontSize: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محفظتي'),
        actions: [
          IconButton(
            onPressed: loadWallet,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : wallet == null
              ? const Center(
                  child: Text('لم يتم إنشاء محفظة لهذا الحساب بعد'),
                )
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: gold,
                      size: 65,
                    ),
                    walletItem(
                      'العملات المجانية',
                      wallet!['free_coins'],
                      Icons.monetization_on,
                    ),
                    walletItem(
                      'العملات المدفوعة',
                      wallet!['paid_coins'],
                      Icons.paid,
                    ),
                    walletItem(
                      'الماس المجاني',
                      wallet!['free_diamonds'],
                      Icons.diamond,
                    ),
                    walletItem(
                      'الماس المدفوع',
                      wallet!['paid_diamonds'],
                      Icons.diamond_outlined,
                    ),
                    walletItem(
                      'الأرباح القابلة للسحب',
                      wallet!['withdrawable_earnings'],
                      Icons.account_balance,
                    ),
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'الشراء والسحب الحقيقيان غير مفعلين حالياً.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: lightGold),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 45,
                backgroundColor: emerald,
                child: Icon(Icons.person, color: gold, size: 50),
              ),
              const SizedBox(height: 15),
              const Text(
                'BHS LIVE MEMBER',
                style: TextStyle(color: gold, fontSize: 20),
              ),
              const SizedBox(height: 10),
              Text(user?.email ?? ''),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: () async {
                  await supabase.auth.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
