import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

enum AppRole { admin, user }

class Session {
  Session({this.role});
  AppRole? role;
}

final Session session = Session();

final GoRouter _router = GoRouter(
  initialLocation: '/role',
  redirect: (context, state) {
    final role = session.role;
    final location = state.uri.toString();

    final isAuthPage = location == '/role' || location == '/login/admin' || location == '/login/user';
    final isAuthed = role != null;

    if (!isAuthed && !isAuthPage) return '/role';
    if (isAuthed && isAuthPage) {
      return role == AppRole.admin ? '/admin' : '/user';
    }
    return null;
  },
  routes: <RouteBase>[
    GoRoute(
      path: '/role',
      builder: (context, state) => const RoleSelectPage(),
    ),
    GoRoute(
      path: '/login/admin',
      builder: (context, state) => const AdminLoginPage(),
    ),
    GoRoute(
      path: '/login/user',
      builder: (context, state) => const UserLoginPage(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboardPage(),
      routes: [
        GoRoute(
          path: 'books',
          builder: (context, state) => const AdminBooksPage(),
        ),
        GoRoute(
          path: 'members',
          builder: (context, state) => const AdminMembersPage(),
        ),
        GoRoute(
          path: 'transactions',
          builder: (context, state) => const AdminTransactionsPage(),
        ),
        GoRoute(
          path: 'search',
          builder: (context, state) => const SearchPage(isAdmin: true),
        ),
      ],
    ),
    GoRoute(
      path: '/user',
      builder: (context, state) => const UserDashboardPage(),
      routes: [
        GoRoute(
          path: 'borrow',
          builder: (context, state) => const UserBorrowPage(),
        ),
        GoRoute(
          path: 'return',
          builder: (context, state) => const UserReturnPage(),
        ),
        GoRoute(
          path: 'search',
          builder: (context, state) => const SearchPage(isAdmin: false),
        ),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F172A)),
    );

    return MaterialApp.router(
      title: 'Ukkalip',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.interTextTheme(base.textTheme),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Color(0xFFF8FAFC),
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: base.colorScheme.primary, width: 1.2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}

class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ukkalip',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pilih jenis login',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF475569),
                        ),
                  ),
                  const SizedBox(height: 18),
                  _MenuCard(
                    title: 'Login Admin',
                    subtitle: 'Kelola buku, anggota, dan transaksi',
                    icon: Icons.admin_panel_settings_outlined,
                    onTap: () => context.go('/login/admin'),
                  ),
                  _MenuCard(
                    title: 'Login Siswa / User',
                    subtitle: 'Pinjam & kembalikan buku',
                    icon: Icons.person_outline,
                    onTap: () => context.go('/login/user'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final u = _username.text.trim().toLowerCase();
    final p = _password.text.trim();

    final ok = (u == 'admin' || u == 'administrator' || u == '1') && (p == 'admin' || p == '1');
    if (!mounted) return;
    if (!ok) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login admin gagal. Coba admin/admin.')),
      );
      return;
    }

    session.role = AppRole.admin;
    setState(() => _loading = false);
    context.go('/admin');
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'Login Admin',
      hint: 'Hint: admin/admin',
      formKey: _formKey,
      usernameController: _username,
      passwordController: _password,
      obscure: _obscure,
      loading: _loading,
      onToggleObscure: () => setState(() => _obscure = !_obscure),
      onSubmit: _submit,
      onBack: () => context.go('/role'),
    );
  }
}

class UserLoginPage extends StatefulWidget {
  const UserLoginPage({super.key});

  @override
  State<UserLoginPage> createState() => _UserLoginPageState();
}

class _UserLoginPageState extends State<UserLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final u = _username.text.trim().toLowerCase();
    final p = _password.text.trim();

    final ok = (u == 'user' || u == 'siswa' || u == 'anggota' || u == '2') && (p == 'user' || p == '2');
    if (!mounted) return;
    if (!ok) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login user gagal. Coba user/user.')),
      );
      return;
    }

    session.role = AppRole.user;
    setState(() => _loading = false);
    context.go('/user');
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'Login Siswa / User',
      hint: 'Hint: user/user',
      formKey: _formKey,
      usernameController: _username,
      passwordController: _password,
      obscure: _obscure,
      loading: _loading,
      onToggleObscure: () => setState(() => _obscure = !_obscure),
      onSubmit: _submit,
      onBack: () => context.go('/role'),
    );
  }
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({
    required this.title,
    required this.hint,
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.obscure,
    required this.loading,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onBack,
  });

  final String title;
  final String hint;
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscure;
  final bool loading;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: usernameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) {
                                final value = (v ?? '').trim();
                                if (value.isEmpty) return 'Username wajib diisi';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: passwordController,
                              obscureText: obscure,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => onSubmit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: onToggleObscure,
                                  icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                ),
                              ),
                              validator: (v) {
                                if ((v ?? '').trim().isEmpty) return 'Password wajib diisi';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: loading ? null : onSubmit,
                              child: loading
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Masuk'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppScaffold extends StatelessWidget {
  const _AppScaffold({
    required this.title,
    required this.child,
    required this.onLogout,
  });

  final String title;
  final Widget child;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: onLogout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [child],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: Color(0xFF64748B))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _AppScaffold(
      title: 'Dashboard Admin',
      onLogout: () {
        session.role = null;
        context.go('/role');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Menu',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _MenuCard(
            title: 'Kelola Data Buku',
            subtitle: 'CRUD data buku',
            icon: Icons.menu_book_outlined,
            onTap: () => context.go('/admin/books'),
          ),
          _MenuCard(
            title: 'Kelola Anggota',
            subtitle: 'CRUD data anggota',
            icon: Icons.groups_2_outlined,
            onTap: () => context.go('/admin/members'),
          ),
          _MenuCard(
            title: 'Transaksi',
            subtitle: 'Peminjaman & pengembalian',
            icon: Icons.receipt_long_outlined,
            onTap: () => context.go('/admin/transactions'),
          ),
          _MenuCard(
            title: 'Pencarian',
            subtitle: 'Cari buku / anggota / transaksi',
            icon: Icons.search,
            onTap: () => context.go('/admin/search'),
          ),
        ],
      ),
    );
  }
}

class UserDashboardPage extends StatelessWidget {
  const UserDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _AppScaffold(
      title: 'Dashboard User',
      onLogout: () {
        session.role = null;
        context.go('/role');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Menu',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _MenuCard(
            title: 'Peminjaman Buku',
            subtitle: 'Pilih buku untuk dipinjam',
            icon: Icons.call_made_outlined,
            onTap: () => context.go('/user/borrow'),
          ),
          _MenuCard(
            title: 'Pengembalian Buku',
            subtitle: 'Kembalikan buku yang dipinjam',
            icon: Icons.call_received_outlined,
            onTap: () => context.go('/user/return'),
          ),
          _MenuCard(
            title: 'Pencarian',
            subtitle: 'Cari buku',
            icon: Icons.search,
            onTap: () => context.go('/user/search'),
          ),
        ],
      ),
    );
  }
}

class _Book {
  _Book({required this.id, required this.title, required this.author, required this.stock});
  final String id;
  String title;
  String author;
  int stock;
}

class _Member {
  _Member({required this.id, required this.name});
  final String id;
  String name;
}

enum _TxType { borrow, returned }

class _Transaction {
  _Transaction({required this.id, required this.type, required this.bookTitle, required this.memberName, required this.date});

  final String id;
  final _TxType type;
  final String bookTitle;
  final String memberName;
  final DateTime date;
}

final List<_Book> _books = [
  _Book(id: 'B001', title: 'Algoritma Dasar', author: 'S. Putra', stock: 3),
  _Book(id: 'B002', title: 'Basis Data', author: 'A. Nanda', stock: 2),
  _Book(id: 'B003', title: 'UI/UX Minimal', author: 'Alif', stock: 5),
];

final List<_Member> _members = [
  _Member(id: 'A001', name: 'Rani'),
  _Member(id: 'A002', name: 'Dika'),
  _Member(id: 'A003', name: 'Nisa'),
];

final List<_Transaction> _transactions = [
  _Transaction(
    id: 'T001',
    type: _TxType.borrow,
    bookTitle: 'Algoritma Dasar',
    memberName: 'Rani',
    date: DateTime(2026, 1, 10),
  ),
  _Transaction(
    id: 'T002',
    type: _TxType.returned,
    bookTitle: 'Basis Data',
    memberName: 'Dika',
    date: DateTime(2026, 1, 12),
  ),
];

class AdminBooksPage extends StatefulWidget {
  const AdminBooksPage({super.key});

  @override
  State<AdminBooksPage> createState() => _AdminBooksPageState();
}

class _AdminBooksPageState extends State<AdminBooksPage> {
  void _openUpsert({_Book? book}) {
    final title = TextEditingController(text: book?.title ?? '');
    final author = TextEditingController(text: book?.author ?? '');
    final stock = TextEditingController(text: (book?.stock ?? 1).toString());

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book == null ? 'Tambah Buku' : 'Edit Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Judul')), 
            const SizedBox(height: 10),
            TextField(controller: author, decoration: const InputDecoration(labelText: 'Penulis')),
            const SizedBox(height: 10),
            TextField(
              controller: stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final s = int.tryParse(stock.text) ?? 0;
              if (book == null) {
                _books.add(
                  _Book(
                    id: 'B${(_books.length + 1).toString().padLeft(3, '0')}',
                    title: title.text.trim(),
                    author: author.text.trim(),
                    stock: s,
                  ),
                );
              } else {
                book.title = title.text.trim();
                book.author = author.text.trim();
                book.stock = s;
              }
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ).then((_) {
      title.dispose();
      author.dispose();
      stock.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Data Buku')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openUpsert(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final b = _books[index];
          return Card(
            child: ListTile(
              title: Text(b.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${b.author} • Stok ${b.stock}'),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _openUpsert(book: b);
                  if (value == 'delete') {
                    setState(() => _books.removeAt(index));
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemCount: _books.length,
      ),
    );
  }
}

class AdminMembersPage extends StatefulWidget {
  const AdminMembersPage({super.key});

  @override
  State<AdminMembersPage> createState() => _AdminMembersPageState();
}

class _AdminMembersPageState extends State<AdminMembersPage> {
  void _openUpsert({_Member? member}) {
    final name = TextEditingController(text: member?.name ?? '');
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(member == null ? 'Tambah Anggota' : 'Edit Anggota'),
        content: TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (member == null) {
                _members.add(
                  _Member(id: 'A${(_members.length + 1).toString().padLeft(3, '0')}', name: name.text.trim()),
                );
              } else {
                member.name = name.text.trim();
              }
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ).then((_) => name.dispose());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Anggota')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openUpsert(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _members.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final m = _members[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('ID ${m.id}'),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _openUpsert(member: m);
                  if (value == 'delete') setState(() => _members.removeAt(index));
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AdminTransactionsPage extends StatelessWidget {
  const AdminTransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _transactions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final t = _transactions[index];
          final typeLabel = t.type == _TxType.borrow ? 'Peminjaman' : 'Pengembalian';
          final typeColor = t.type == _TxType.borrow ? const Color(0xFF0F766E) : const Color(0xFF1D4ED8);
          return Card(
            child: ListTile(
              title: Text(t.bookTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${t.memberName} • ${t.date.year}-${t.date.month.toString().padLeft(2, '0')}-${t.date.day.toString().padLeft(2, '0')}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(typeLabel, style: TextStyle(color: typeColor, fontWeight: FontWeight.w600)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class UserBorrowPage extends StatefulWidget {
  const UserBorrowPage({super.key});

  @override
  State<UserBorrowPage> createState() => _UserBorrowPageState();
}

class _UserBorrowPageState extends State<UserBorrowPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final items = _books
        .where(
          (b) => b.title.toLowerCase().contains(_query.toLowerCase()) || b.author.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman Buku')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari buku...'),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: Text(b.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${b.author} • Stok ${b.stock}'),
                  trailing: FilledButton(
                    onPressed: b.stock <= 0
                        ? null
                        : () {
                            setState(() => b.stock -= 1);
                            _transactions.insert(
                              0,
                              _Transaction(
                                id: 'T${(_transactions.length + 1).toString().padLeft(3, '0')}',
                                type: _TxType.borrow,
                                bookTitle: b.title,
                                memberName: 'User',
                                date: DateTime.now(),
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Peminjaman berhasil (dummy).')));
                          },
                    child: const Text('Pinjam'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UserReturnPage extends StatefulWidget {
  const UserReturnPage({super.key});

  @override
  State<UserReturnPage> createState() => _UserReturnPageState();
}

class _UserReturnPageState extends State<UserReturnPage> {
  @override
  Widget build(BuildContext context) {
    final borrows = _transactions.where((t) => t.type == _TxType.borrow).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengembalian Buku')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: borrows.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final t = borrows[index];
          return Card(
            child: ListTile(
              title: Text(t.bookTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('Dipinjam oleh ${t.memberName}'),
              trailing: FilledButton(
                onPressed: () {
                  final book = _books.where((b) => b.title == t.bookTitle).cast<_Book?>().firstOrNull;
                  if (book != null) book.stock += 1;
                  _transactions.insert(
                    0,
                    _Transaction(
                      id: 'T${(_transactions.length + 1).toString().padLeft(3, '0')}',
                      type: _TxType.returned,
                      bookTitle: t.bookTitle,
                      memberName: t.memberName,
                      date: DateTime.now(),
                    ),
                  );
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengembalian berhasil (dummy).')));
                },
                child: const Text('Kembalikan'),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({required this.isAdmin, super.key});

  final bool isAdmin;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();

    final bookHits = _books.where((b) => b.title.toLowerCase().contains(q) || b.author.toLowerCase().contains(q)).toList();
    final memberHits = _members.where((m) => m.name.toLowerCase().contains(q) || m.id.toLowerCase().contains(q)).toList();
    final txHits = _transactions.where((t) => t.bookTitle.toLowerCase().contains(q) || t.memberName.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pencarian')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Ketik untuk mencari...'),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 14),
          if (q.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text('Masukkan kata kunci untuk mencari.'),
              ),
            )
          else ...[
            Text('Buku', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (bookHits.isEmpty) const Text('Tidak ada hasil.'),
            ...bookHits.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    title: Text(b.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${b.author} • Stok ${b.stock}'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            if (widget.isAdmin) ...[
              Text('Anggota', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (memberHits.isEmpty) const Text('Tidak ada hasil.'),
              ...memberHits.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('ID ${m.id}'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text('Transaksi', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (txHits.isEmpty) const Text('Tidak ada hasil.'),
              ...txHits.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      title: Text(t.bookTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${t.memberName} • ${t.date.year}-${t.date.month.toString().padLeft(2, '0')}-${t.date.day.toString().padLeft(2, '0')}'),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
