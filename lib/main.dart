
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const emerald = Color(0xFF064B3C);
const gold = Color(0xFFD4AF37);
const deepGreen = Color(0xFF092D25);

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
    await Supabase.initialize(
      url: url,
      anonKey: key,
    );
    runApp(const BhsLiveApp());
  } catch (e) {
    runApp(ErrorApp(message: e.toString()));
  }
}

class SetupApp extends StatelessWidget {
  const SetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: deepGreen,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'BHS LIVE\n\nSupabase is not configured.\nCheck GitHub Actions secrets.',
              textAlign: TextAlign.center,
              style: TextStyle(color: gold, fontSize: 20),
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
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: deepGreen,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'تعذر تشغيل BHS LIVE:\n$message',
              textAlign: TextAlign.center,
              style: const TextStyle(color: gold),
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
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentSession == null) {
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
  final email = TextEditingController();
  final password = TextEditingController();

  bool signup = false;
  bool busy = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخل البريد الإلكتروني وكلمة المرور'),
        ),
      );
      return;
    }

    if (password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
        ),
      );
      return;
    }

    setState(() => busy = true);

    try {
      if (signup) {
        final response = await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );

        if (mounted && response.session == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'تم إنشاء الحساب. تحقق من بريدك الإلكتروني لتأكيده.',
              ),
            ),
          );
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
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
              const Text(
                'BHS LIVE',
                style: TextStyle(
                  color: gold,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('CONNECT • STREAM • SHINE'),
              const SizedBox(height: 35),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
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
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(
                    busy
                        ? 'يرجى الانتظار...'
                        : signup
                            ? 'إنشاء حساب'
                            : 'تسجيل الدخول',
                  ),
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() => signup = !signup),
                child: Text(
                  signup
                      ? 'لديك حساب؟ تسجيل الدخول'
                      : 'إنشاء حساب جديد',
                ),
              ),
            ],
          ),
        ),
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
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          setState(() => index = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.live_tv),
            label: 'مباشر',
          ),
          NavigationDestination(
            icon: Icon(Icons.headphones),
            label: 'الغرف',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet),
            label: 'المحفظة',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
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
    return const Scaffold(
      appBar: AppBar(title: Text('BHS LIVE')),
      body: Center(
        child: Text(
          'مرحباً بك في عالم BHS LIVE',
          style: TextStyle(color: gold, fontSize: 22),
        ),
      ),
    );
  }
}

class LivePage extends StatelessWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppBar(title: Text('البث المباشر')),
      body: Center(
        child: Text('قسم البث المباشر قيد التجهيز'),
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
  late Future<List<Map<String, dynamic>>> rooms;

  @override
  void initState() {
    super.initState();
    refreshRooms();
  }

  void refreshRooms() {
    rooms = supabase
        .from('audio_rooms')
        .select(
          'id,owner_id,title,description,is_private,status,is_locked,created_at',
        )
        .order('created_at', ascending: false);
  }

  Future<void> createRoom() async {
    final title = TextEditingController();
    final description = TextEditingController();
    bool privateRoom = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('إنشاء غرفة صوتية'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(
                    labelText: 'اسم الغرفة',
                  ),
                ),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(
                    labelText: 'وصف الغرفة',
                  ),
                ),
                SwitchListTile(
                  value: privateRoom,
                  title: const Text('غرفة خاصة'),
                  onChanged: (value) {
                    setDialogState(() => privateRoom = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('إنشاء'),
            ),
          ],
        ),
      ),
    );

    if (result != true || title.text.trim().isEmpty) return;

    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final room = await supabase
          .from('audio_rooms')
          .insert({
            'owner_id': user.id,
            'title': title.text.trim(),
            'description': description.text.trim(),
            'is_private': privateRoom,
            'status': 'open',
          })
          .select('id')
          .single();

      refreshRooms();

      if (!mounted) return;
      setState(() {});

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomPage(
            roomId: room['id'].toString(),
            roomTitle: title.text.trim(),
            ownerId: user.id,
          ),
        ),
      ).then((_) {
        if (mounted) setState(refreshRooms);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إنشاء الغرفة: $e')),
        );
      }
    } finally {
      title.dispose();
      description.dispose();
    }
  }

  Future<void> enterRoom(Map<String, dynamic> room) async {
    final roomId = room['id'].toString();
    final ownerId = room['owner_id'].toString();
    final userId = supabase.auth.currentUser?.id;

    if (userId == null) return;

    String code = '';

    if (room['is_locked'] == true && ownerId != userId) {
      final controller = TextEditingController();

      final entered = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('الغرفة مقفلة'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'أدخل الرمز السري',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('دخول'),
            ),
          ],
        ),
      );

      if (entered != true) {
        controller.dispose();
        return;
      }

      code = controller.text.trim();
      controller.dispose();
    }

    try {
      await supabase.rpc(
        'bhs_enter_room',
        params: {
          'p_room_id': roomId,
          'p_code': code.isEmpty ? null : code,
        },
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomPage(
            roomId: roomId,
            roomTitle: room['title'].toString(),
            ownerId: ownerId,
          ),
        ),
      ).then((_) {
        if (mounted) setState(refreshRooms);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر الدخول: $e')),
        );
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
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(refreshRooms),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: gold,
        foregroundColor: Colors.black,
        onPressed: createRoom,
        icon: const Icon(Icons.add),
        label: const Text('إنشاء غرفة'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: rooms,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('حدث خطأ: ${snapshot.error}'),
            );
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(
              child: Text('لا توجد غرف حالياً. أنشئ أول غرفة!'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final room = data[i];

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: emerald,
                    child: Icon(Icons.headphones, color: gold),
                  ),
                  title: Text(room['title'].toString()),
                  subtitle: Text(
                    room['is_private'] == true
                        ? 'غرفة خاصة'
                        : 'غرفة عامة',
                  ),
                  trailing: Icon(
                    room['is_locked'] == true
                        ? Icons.lock
                        : Icons.lock_open,
                    color: gold,
                  ),
                  onTap: () => enterRoom(room),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class RoomPage extends StatefulWidget {
  final String roomId;
  final String roomTitle;
  final String ownerId;

  const RoomPage({
    super.key,
    required this.roomId,
    required this.roomTitle,
    required this.ownerId,
  });

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  final messageController = TextEditingController();

  List<Map<String, dynamic>> seats = [];
  List<Map<String, dynamic>> messages = [];
  List<Map<String, dynamic>> requests = [];

  bool loading = true;
  bool isLocked = false;

  String get userId => supabase.auth.currentUser!.id;
  bool get isOwner => userId == widget.ownerId;

  @override
  void initState() {
    super.initState();
    loadRoom();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  Future<void> loadRoom() async {
    try {
      final room = await supabase
          .from('audio_rooms')
          .select('is_locked')
          .eq('id', widget.roomId)
          .single();

      final seatData = await supabase
          .from('room_seats')
          .select('id,seat_number,user_id,is_muted')
          .eq('room_id', widget.roomId)
          .order('seat_number');

      final messageData = await supabase
          .from('room_messages')
          .select('id,user_id,content,created_at')
          .eq('room_id', widget.roomId)
          .order('created_at');

      List<Map<String, dynamic>> requestData = [];

      if (isOwner) {
        requestData = List<Map<String, dynamic>>.from(
          await supabase
              .from('room_mic_requests')
              .select('id,user_id,seat_number,status')
              .eq('room_id', widget.roomId)
              .eq('status', 'pending'),
        );
      }

      if (!mounted) return;

      setState(() {
        isLocked = room['is_locked'] == true;
        seats = List<Map<String, dynamic>>.from(seatData);
        messages = List<Map<String, dynamic>>.from(messageData);
        requests = requestData;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحديث الغرفة: $e')),
      );
    }
  }

  Future<void> sendMessage() async {
    final content = messageController.text.trim();
    if (content.isEmpty) return;

    messageController.clear();

    try {
      await supabase.from('room_messages').insert({
        'room_id': widget.roomId,
        'user_id': userId,
        'content': content,
      });

      await loadRoom();
    } catch (e) {
      messageController.text = content;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرسال الرسالة: $e')),
        );
      }
    }
  }

  Future<void> requestMic(int seatNumber) async {
    try {
      await supabase.rpc(
        'bhs_request_room_mic',
        params: {
          'p_room_id': widget.roomId,
          'p_seat_number': seatNumber,
        },
      );

      await loadRoom();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرسال طلب المايك لصاحب الغرفة'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرسال الطلب: $e')),
        );
      }
    }
  }

  Future<void> reviewRequest(
    String requestId,
    bool approve,
  ) async {
    try {
      await supabase.rpc(
        'bhs_review_room_mic_request',
        params: {
          'p_request_id': requestId,
          'p_approve': approve,
        },
      );

      await loadRoom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تنفيذ الطلب: $e')),
        );
      }
    }
  }

  Future<void> changeLock() async {
    final wasLocked = isLocked;
    String? code;

    if (!wasLocked) {
      final controller = TextEditingController();

      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('قفل الغرفة'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'اختر رمزاً سرياً',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('قفل'),
            ),
          ],
        ),
      );

      if (result != true) {
        controller.dispose();
        return;
      }

      code = controller.text.trim();
      controller.dispose();

      if (code.length < 4) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('الرمز يجب أن يكون 4 أحرف أو أرقام على الأقل'),
            ),
          );
        }
        return;
      }
    }

    try {
      await supabase.rpc(
        'bhs_set_room_lock',
        params: {
          'p_room_id': widget.roomId,
          'p_locked': !wasLocked,
          'p_code': code,
        },
      );

      await loadRoom();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              wasLocked ? 'تم فتح الغرفة' : 'تم قفل الغرفة',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تغيير القفل: $e')),
        );
      }
    }
  }

  Future<void> inviteUser() async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('دعوة مستخدم'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'معرّف المستخدم UUID',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إرسال الدعوة'),
          ),
        ],
      ),
    );

    if (result != true || controller.text.trim().isEmpty) {
      controller.dispose();
      return;
    }

    try {
      await supabase.from('room_invitations').insert({
        'room_id': widget.roomId,
        'inviter_id': userId,
        'invitee_id': controller.text.trim(),
        'status': 'pending',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال الدعوة')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرسال الدعوة: $e')),
        );
      }
    } finally {
      controller.dispose();
    }
  }

  Future<void> leaveRoom() async {
    if (!isOwner) {
      try {
        await supabase.rpc(
          'bhs_leave_room',
          params: {'p_room_id': widget.roomId},
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر مغادرة الغرفة: $e')),
          );
        }
        return;
      }
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.roomTitle),
        actions: [
          IconButton(
            onPressed: loadRoom,
            icon: const Icon(Icons.refresh),
          ),
          if (isOwner)
            IconButton(
              onPressed: changeLock,
              icon: Icon(isLocked ? Icons.lock : Icons.lock_open),
            ),
          IconButton(
            onPressed: leaveRoom,
            icon: const Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadRoom,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Text(
                    isLocked ? 'الغرفة مقفلة 🔒' : 'الغرفة مفتوحة',
                    style: const TextStyle(
                      color: gold,
                      fontSize: 18,
                    ),
                  ),
                  if (isOwner)
                    OutlinedButton.icon(
                      onPressed: inviteUser,
                      icon: const Icon(Icons.person_add),
                      label: const Text('دعوة مستخدم'),
                    ),
                  const SizedBox(height: 16),
                  const Text(
                    'مقاعد المايك',
                    style: TextStyle(
                      color: gold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: seats.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      final seat = seats[index];
                      final occupied = seat['user_id'] != null;

                      return Card(
                        child: InkWell(
                          onTap: !isOwner && !occupied
                              ? () => requestMic(
                                    seat['seat_number'] as int,
                                  )
                              : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                occupied
                                    ? Icons.person
                                    : Icons.mic_none,
                                color: occupied ? gold : Colors.white70,
                              ),
                              Text('مقعد ${seat['seat_number']}'),
                              Text(
                                occupied
                                    ? 'مشغول'
                                    : isOwner
                                        ? 'فارغ'
                                        : 'اطلب المايك',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  if (isOwner && requests.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'طلبات المايك',
                      style: TextStyle(color: gold, fontSize: 20),
                    ),
                    ...requests.map(
                      (request) => Card(
                        child: ListTile(
                          title: Text(
                            'المستخدم: ${request['user_id'].toString().substring(0, 8)}',
                          ),
                          subtitle: Text(
                            'المقعد ${request['seat_number']}',
                          ),
                          trailing: Wrap(
                            children: [
                              IconButton(
                                onPressed: () => reviewRequest(
                                  request['id'].toString(),
                                  true,
                                ),
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                              ),
                              IconButton(
                                onPressed: () => reviewRequest(
                                  request['id'].toString(),
                                  false,
                                ),
                                icon: const Icon(
                                  Icons.cancel,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'دردشة الغرفة',
                    style: TextStyle(color: gold, fontSize: 20),
                  ),
                  ...messages.map(
                    (message) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.account_circle),
                      title: Text(
                        message['user_id'].toString() == userId
                            ? 'أنت'
                            : message['user_id']
                                .toString()
                                .substring(0, 8),
                      ),
                      subtitle: Text(
                        message['content'].toString(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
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
                  const SizedBox(height: 30),
                  const Text(
                    'تنبيه: الموافقة على المقعد تحجزه، لكن تشغيل الصوت الفعلي يحتاج ربط خدمة بث صوتي.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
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
  late Future<Map<String, dynamic>?> wallet;

  @override
  void initState() {
    super.initState();
    loadWallet();
  }

  void loadWallet() {
    wallet = supabase
        .from('bhs_wallets')
        .select(
          'free_coins,paid_coins,free_diamonds,paid_diamonds,withdrawable_earnings',
        )
        .eq('user_id', supabase.auth.currentUser!.id)
        .maybeSingle();
  }

  Widget balance(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: gold, size: 30),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            color: gold,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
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
            onPressed: () => setState(loadWallet),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: wallet,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('تعذر تحميل المحفظة: ${snapshot.error}'),
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const Center(
              child: Text('لم يتم إنشاء محفظة لهذا الحساب بعد'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Center(
                child: Icon(
                  Icons.account_balance_wallet,
                  color: gold,
                  size: 65,
                ),
              ),
              const SizedBox(height: 15),
              balance(
                'العملات المجانية',
                '${data['free_coins'] ?? 0}',
                Icons.monetization_on,
              ),
              balance(
                'العملات المدفوعة',
                '${data['paid_coins'] ?? 0}',
                Icons.paid,
              ),
              balance(
                'الماسات المجانية',
                '${data['free_diamonds'] ?? 0}',
                Icons.diamond,
              ),
              balance(
                'الماسات المدفوعة',
                '${data['paid_diamonds'] ?? 0}',
                Icons.diamond_outlined,
              ),
              balance(
                'الأرباح القابلة للسحب',
                '${data['withdrawable_earnings'] ?? 0}',
                Icons.account_balance,
              ),
              const SizedBox(height: 15),
              const Text(
                'الشحن والسحب غير مفعّلين حالياً. سيتم ربط وسائل الدفع والتحقق لاحقاً.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          );
        },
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: emerald,
              child: Icon(
                Icons.person,
                color: gold,
                size: 50,
              ),
            ),
            const SizedBox(height: 15),
            Text(user?.email ?? 'مستخدم BHS LIVE'),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: () async {
                await supabase.auth.signOut();
              },
              icon: const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}
