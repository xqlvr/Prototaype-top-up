import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'data.dart';
import 'ui.dart';

const _grid = SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .95);

// ---------- Splash / Onboarding / Auth ----------
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});
  @override
  ConsumerState<SplashPage> createState() => _SplashState();
}

class _SplashState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      final a = ref.read(appProvider);
      context.go(!a.onboarded ? '/onboarding' : (!a.loggedIn ? '/login' : '/home'));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            builder: (c, v, ch) => Opacity(opacity: v, child: ch),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 84, height: 84, alignment: Alignment.center,
                decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(24)),
                child: const Text('N', style: TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800)),
              ),
              gap(16),
              const Text('Nerofy', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              gap(4),
              const Text('Prototype Top Up Game (DEMO)', style: TextStyle(color: kSub)),
            ]),
          ),
        ),
      );
}

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnbState();
}

class _OnbState extends ConsumerState<OnboardingPage> {
  final pc = PageController();
  int i = 0;
  static const items = [
    [Icons.sports_esports_outlined, 'Pilih Game Favorit', 'Jelajahi katalog game dengan nominal top up yang jelas.'],
    [Icons.account_balance_wallet_outlined, 'Bayar dengan Simulasi', 'QRIS, transfer bank, dan e-wallet. Semuanya DEMO, tanpa uang nyata.'],
    [Icons.receipt_long_outlined, 'Pantau Pesanan', 'Riwayat transaksi tersimpan di perangkat Anda.'],
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: PageView(
                controller: pc,
                onPageChanged: (v) => setState(() => i = v),
                children: [
                  for (final it in items)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          width: 120, height: 120,
                          decoration: BoxDecoration(color: kBg2, borderRadius: BorderRadius.circular(32)),
                          child: Icon(it[0] as IconData, size: 56, color: kAccent),
                        ),
                        gap(28),
                        Text(it[1] as String, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                        gap(10),
                        Text(it[2] as String, textAlign: TextAlign.center, style: const TextStyle(color: kSub, height: 1.4)),
                      ]),
                    ),
                ],
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var k = 0; k < items.length; k++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.all(4), width: k == i ? 22 : 8, height: 8,
                  decoration: BoxDecoration(color: k == i ? kAccent : kBorder, borderRadius: BorderRadius.circular(8)),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Btn(i == items.length - 1 ? 'Mulai' : 'Lanjut', () {
                if (i == items.length - 1) {
                  ref.read(appProvider).finishOnboarding();
                  context.go('/login');
                } else {
                  pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                }
              }),
            ),
          ]),
        ),
      );
}

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginPage> {
  final f = GlobalKey<FormState>();
  final e = TextEditingController(text: 'user@nerofy.demo');
  final p = TextEditingController(text: 'user123');
  void submit() {
    if (!f.currentState!.validate()) return;
    final err = ref.read(appProvider).login(e.text, p.text);
    if (err != null) return toast(context, err);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            gap(40),
            const Text('Masuk', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            gap(6),
            const Text('Akun demo sudah terisi. Lihat DEMO_ACCOUNTS.md.', style: TextStyle(color: kSub)),
            gap(24),
            Form(
              key: f,
              child: Column(children: [
                Field(e, 'Email', kb: TextInputType.emailAddress, v: (s) => (s == null || !s.contains('@')) ? 'Email tidak valid' : null),
                Field(p, 'Kata sandi', obscure: true, v: (s) => (s == null || s.length < 6) ? 'Minimal 6 karakter' : null),
              ]),
            ),
            gap(8),
            Btn('Masuk', submit),
            gap(12),
            Btn('Buat akun baru', () => context.push('/register'), secondary: true),
          ]),
        ),
      );
}

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegState();
}

class _RegState extends ConsumerState<RegisterPage> {
  final f = GlobalKey<FormState>();
  final n = TextEditingController(), e = TextEditingController(), p = TextEditingController();
  @override
  Widget build(BuildContext context) => Pg(
        'Daftar',
        ListView(padding: const EdgeInsets.all(24), children: [
          Form(
            key: f,
            child: Column(children: [
              Field(n, 'Nama', v: (s) => (s == null || s.trim().length < 2) ? 'Isi nama' : null),
              Field(e, 'Email', kb: TextInputType.emailAddress, v: (s) => (s == null || !s.contains('@')) ? 'Email tidak valid' : null),
              Field(p, 'Kata sandi', obscure: true, v: (s) => (s == null || s.length < 6) ? 'Minimal 6 karakter' : null),
            ]),
          ),
          gap(8),
          Btn('Daftar', () {
            if (!f.currentState!.validate()) return;
            final err = ref.read(appProvider).register(n.text, e.text, p.text);
            if (err != null) return toast(context, err);
            context.go('/home');
          }),
        ]),
      );
}

// ---------- Shell & tabs ----------
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _ShellState();
}

class _ShellState extends State<HomeShell> {
  int i = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: IndexedStack(index: i, children: const [HomeTab(), CatalogTab(), HistoryTab(), ProfileTab()])),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: (v) => setState(() => i = v),
          backgroundColor: kBg,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'Katalog'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Riwayat'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      );
}

class GameCard extends StatelessWidget {
  final Game g;
  const GameCard(this.g, {super.key});
  @override
  Widget build(BuildContext context) => Box(
        padding: EdgeInsets.zero,
        onTap: () => g.active ? context.push('/game/${g.id}') : toast(context, 'Game ini sedang nonaktif'),
        child: Opacity(
          opacity: g.active ? 1 : .45,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: SizedBox.expand(child: GameArt(g))),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(g.active ? g.category : 'Nonaktif', style: const TextStyle(color: kSub, fontSize: 12)),
              ]),
            ),
          ]),
        ),
      );
}

Widget gameGrid(List<Game> gs) => GridView.count(
      crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .95,
      children: [for (final g in gs) GameCard(g)],
    );

class OrderTile extends StatelessWidget {
  final Order o;
  const OrderTile(this.o, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Box(
          onTap: () => context.push('/order/${o.id}'),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(o.gameName, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${o.item} • ${rp(o.total)}', style: const TextStyle(color: kSub, fontSize: 13)),
                Text(fmt(o.createdAt), style: const TextStyle(color: kSub, fontSize: 12)),
              ]),
            ),
            StatusChip(o.status),
          ]),
        ),
      );
}

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});
  @override
  ConsumerState<HomeTab> createState() => _HomeState();
}

class _HomeState extends ConsumerState<HomeTab> {
  bool loading = true;
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Halo,', style: TextStyle(color: kSub)),
            Text(a.name.isEmpty ? 'Gamer' : a.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ]),
        ),
        IconButton(onPressed: () => context.push('/notifications'), icon: const Icon(Icons.notifications_none)),
      ]),
      gap(14),
      const DemoBanner(),
      gap(14),
      Box(
        onTap: () => context.push('/search'),
        child: const Row(children: [Icon(Icons.search, color: kSub), SizedBox(width: 10), Text('Cari game', style: TextStyle(color: kSub))]),
      ),
      title('Game Populer'),
      if (loading)
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .95,
          children: const [Skel(), Skel(), Skel(), Skel()],
        )
      else
        gameGrid(a.games.where((g) => g.popular).take(8).toList()),
      title('Transaksi Terbaru'),
      if (a.orders.isEmpty)
        const SizedBox(height: 160, child: EmptyState(Icons.receipt_long_outlined, 'Belum ada transaksi'))
      else
        for (final o in a.orders.take(3)) OrderTile(o),
    ]);
  }
}

class CatalogTab extends ConsumerStatefulWidget {
  const CatalogTab({super.key});
  @override
  ConsumerState<CatalogTab> createState() => _CatState();
}

class _CatState extends ConsumerState<CatalogTab> {
  String cat = 'Semua', q = '';
  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final cats = ['Semua', ...{for (final g in a.games) g.category}];
    final list = a.games.where((g) => (cat == 'Semua' || g.category == cat) && g.name.toLowerCase().contains(q.toLowerCase())).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Katalog Game (${a.games.length})', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        gap(12),
        TextField(
          onChanged: (v) => setState(() => q = v),
          decoration: InputDecoration(
            hintText: 'Cari game', prefixIcon: const Icon(Icons.search), filled: true, fillColor: kBg2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
        gap(10),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final c in cats)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(c), selected: c == cat, onSelected: (_) => setState(() => cat = c)),
              ),
          ]),
        ),
        gap(12),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(Icons.search_off, 'Game tidak ditemukan')
              : GridView.builder(gridDelegate: _grid, itemCount: list.length, itemBuilder: (c, i) => GameCard(list[i])),
        ),
      ]),
    );
  }
}

class HistoryTab extends ConsumerStatefulWidget {
  const HistoryTab({super.key});
  @override
  ConsumerState<HistoryTab> createState() => _HistState();
}

class _HistState extends ConsumerState<HistoryTab> {
  String q = '', st = 'all';
  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final list = a.orders
        .where((o) => (st == 'all' || o.status == st) && '${o.id} ${o.gameName} ${o.item}'.toLowerCase().contains(q.toLowerCase()))
        .toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Riwayat Transaksi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      gap(12),
      TextField(
        onChanged: (v) => setState(() => q = v),
        decoration: InputDecoration(
          hintText: 'Cari ID / game', prefixIcon: const Icon(Icons.search), filled: true, fillColor: kBg2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      ),
      gap(10),
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final s in ['all', ...statusLabel.keys])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(s == 'all' ? 'Semua' : statusLabel[s]!), selected: st == s, onSelected: (_) => setState(() => st = s)),
            ),
        ]),
      ),
      gap(14),
      if (list.isEmpty)
        const SizedBox(height: 280, child: EmptyState(Icons.receipt_long_outlined, 'Tidak ada transaksi'))
      else
        for (final o in list) OrderTile(o),
    ]);
  }
}

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    Widget tile(IconData i, String t, String route) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Box(onTap: () => context.push(route), child: Row(children: [Icon(i, color: kAccent), const SizedBox(width: 12), Expanded(child: Text(t)), const Icon(Icons.chevron_right, color: kSub)])),
        );
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Profil', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      gap(16),
      Box(
        child: Row(children: [
          CircleAvatar(radius: 28, backgroundColor: kAccent, child: Text(a.name.isEmpty ? 'N' : a.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 22))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(a.email, style: const TextStyle(color: kSub)),
            ]),
          ),
        ]),
      ),
      gap(16),
      tile(Icons.notifications_none, 'Notifikasi', '/notifications'),
      tile(Icons.settings_outlined, 'Pengaturan', '/settings'),
      tile(Icons.help_outline, 'Pusat Bantuan', '/help'),
      tile(Icons.info_outline, 'Tentang Nerofy', '/about'),
      if (a.isAdmin) tile(Icons.admin_panel_settings_outlined, 'Mode Admin (DEMO)', '/admin'),
      gap(6),
      Btn('Keluar', () {
        a.logout();
        context.go('/login');
      }, secondary: true),
    ]);
  }
}

// ---------- Search & game flow ----------
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  @override
  ConsumerState<SearchPage> createState() => _SearchState();
}

class _SearchState extends ConsumerState<SearchPage> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final r = a.games.where((g) => g.name.toLowerCase().contains(q.toLowerCase())).toList();
    return Pg(
      'Cari Game',
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          TextField(
            autofocus: true,
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: 'Nama game', prefixIcon: const Icon(Icons.search), filled: true, fillColor: kBg2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          gap(14),
          Expanded(
            child: r.isEmpty
                ? const EmptyState(Icons.search_off, 'Game tidak ditemukan')
                : GridView.builder(gridDelegate: _grid, itemCount: r.length, itemBuilder: (c, i) => GameCard(r[i])),
          ),
        ]),
      ),
    );
  }
}

class GameDetailPage extends ConsumerWidget {
  final String id;
  const GameDetailPage(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(appProvider).game(id);
    if (g == null) return const Pg('Game', EmptyState(Icons.error_outline, 'Game tidak ditemukan'));
    return Pg(
      g.name,
      ListView(padding: const EdgeInsets.all(20), children: [
        ClipRRect(borderRadius: BorderRadius.circular(22), child: SizedBox(height: 180, child: GameArt(g, icon: 72, br: BorderRadius.zero))),
        gap(14),
        Row(children: [
          Chip(label: Text(g.category)),
          const SizedBox(width: 8),
          Chip(label: Text(g.active ? 'Aktif' : 'Nonaktif')),
        ]),
        Text(g.desc, style: const TextStyle(color: kSub, height: 1.4)),
        gap(12),
        const DemoBanner(),
        title('Nominal tersedia'),
        for (final p in g.products.take(6)) KV(p.label, rp(p.price)),
        if (g.products.length > 6) Text('dan ${g.products.length - 6} nominal & paket lainnya', style: const TextStyle(color: kSub, fontSize: 12)),
      ]),
      bottom: Btn('Pilih Nominal', g.active ? () => context.push('/game/${g.id}/products') : null),
    );
  }
}

class ProductsPage extends ConsumerStatefulWidget {
  final String id;
  const ProductsPage(this.id, {super.key});
  @override
  ConsumerState<ProductsPage> createState() => _ProdState();
}

class _ProdState extends ConsumerState<ProductsPage> {
  String? sel;
  @override
  Widget build(BuildContext context) {
    final g = ref.watch(appProvider).game(widget.id);
    if (g == null) return const Pg('Nominal', EmptyState(Icons.error_outline, 'Game tidak ditemukan'));
    final kids = <Widget>[];
    String? last;
    for (final p in g.products) {
      if (p.group != last) {
        last = p.group;
        kids.add(title(p.group));
        if (p.first) {
          kids.add(const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Bonus hanya berlaku sekali per ID pemain (simulasi).', style: TextStyle(color: kSub, fontSize: 12))));
        }
      }
      kids.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Box(
          color: sel == p.id ? kAccent.withOpacity(.08) : kBg2,
          border: sel == p.id,
          onTap: () => setState(() => sel = p.id),
          child: Row(children: [
            Icon(p.first ? Icons.redeem_outlined : (p.group == 'Pass & Membership' ? Icons.workspace_premium_outlined : Icons.diamond_outlined), color: g.color),
            const SizedBox(width: 12),
            Expanded(child: Text(p.label, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text(rp(p.price), style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        ),
      ));
    }
    return Pg(
      'Pilih Nominal',
      ListView(padding: const EdgeInsets.all(20), children: kids),
      bottom: Btn('Lanjut', sel == null ? null : () => context.push('/game/${g.id}/account?p=$sel')),
    );
  }
}

class AccountPage extends ConsumerStatefulWidget {
  final String id, pid;
  const AccountPage(this.id, this.pid, {super.key});
  @override
  ConsumerState<AccountPage> createState() => _AccState();
}

class _AccState extends ConsumerState<AccountPage> {
  final f = GlobalKey<FormState>();
  final uid = TextEditingController(), sid = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final g = a.game(widget.id);
    Product? p;
    if (g != null) {
      for (final x in g.products) {
        if (x.id == widget.pid) p = x;
      }
    }
    if (g == null || p == null) return const Pg('Data Akun', EmptyState(Icons.error_outline, 'Produk tidak ditemukan'));
    final prod = p;
    return Pg(
      'Data Akun',
      ListView(padding: const EdgeInsets.all(20), children: [
        Box(child: Row(children: [Expanded(child: Text('${g.name} • ${prod.label}', style: const TextStyle(fontWeight: FontWeight.w600))), Text(rp(prod.price))])),
        gap(16),
        Form(
          key: f,
          child: Column(children: [
            Field(uid, g.idLabel, v: (s) => g.idRegex.hasMatch((s ?? '').trim()) ? null : 'Format ${g.idLabel} tidak valid'),
            if (g.needsServer) Field(sid, 'Server / Zone ID', v: (s) => RegExp(r'^[A-Za-z0-9]{1,10}$').hasMatch((s ?? '').trim()) ? null : 'Server ID tidak valid'),
          ]),
        ),
        const DemoBanner(text: 'DEMO: ID tidak diverifikasi ke server game.'),
      ]),
      bottom: Btn('Buat Pesanan', () {
        if (!f.currentState!.validate()) return;
        if (prod.first && a.claimed(g.id, uid.text.trim(), prod.id)) {
          toast(context, 'Bonus top up pertama untuk ID ini sudah diklaim (simulasi)');
          return;
        }
        final o = a.createOrder(g, prod, uid.text.trim(), sid.text.trim());
        context.pushReplacement('/checkout/${o.id}');
      }),
    );
  }
}

// ---------- Checkout & payment ----------
class CheckoutPage extends ConsumerWidget {
  final String id;
  const CheckoutPage(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(appProvider).order(id);
    if (o == null) return const Pg('Checkout', EmptyState(Icons.error_outline, 'Pesanan tidak ditemukan'));
    return Pg(
      'Checkout',
      ListView(padding: const EdgeInsets.all(20), children: [
        Box(
          child: Column(children: [
            KV('ID Transaksi', o.id),
            KV('Game', o.gameName),
            KV('Item', o.item),
            KV('ID Pemain', o.serverId.isEmpty ? o.userId : '${o.userId} (${o.serverId})'),
            const Divider(),
            KV('Harga', rp(o.price)),
            KV('Biaya layanan', rp(o.fee)),
            KV('Total', rp(o.total)),
          ]),
        ),
        gap(14),
        const DemoBanner(),
      ]),
      bottom: Btn(o.status == 'pending' ? 'Pilih Metode Pembayaran' : 'Lihat Detail Pesanan',
          () => context.push(o.status == 'pending' ? '/method/${o.id}' : '/order/${o.id}')),
    );
  }
}

class MethodPage extends ConsumerWidget {
  final String id;
  const MethodPage(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    Widget tile(IconData i, String t, String sub, String m) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Box(
            onTap: () {
              a.setMethod(id, m);
              context.push('/pay/$id/$m');
            },
            child: Row(children: [
              Icon(i, color: kAccent),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontWeight: FontWeight.w700)), Text(sub, style: const TextStyle(color: kSub, fontSize: 12))])),
              const Icon(Icons.chevron_right, color: kSub),
            ]),
          ),
        );
    return Pg(
      'Metode Pembayaran',
      ListView(padding: const EdgeInsets.all(20), children: [
        const DemoBanner(),
        gap(14),
        tile(Icons.qr_code_2, 'QRIS (DEMO)', 'Kode QR simulasi', 'qris'),
        tile(Icons.account_balance_outlined, 'Transfer Bank (DEMO)', 'Virtual account simulasi', 'bank'),
        tile(Icons.account_balance_wallet_outlined, 'E-Wallet (DEMO)', 'Dompet digital simulasi', 'ewallet'),
      ]),
    );
  }
}

class _QrPainter extends CustomPainter {
  final int seed;
  _QrPainter(this.seed);
  @override
  void paint(Canvas c, Size s) {
    const n = 21;
    final cell = s.width / n;
    final r = Random(seed);
    final p = Paint()..color = kText;
    bool finder(int x, int y) => (x < 7 && y < 7) || (x > n - 8 && y < 7) || (x < 7 && y > n - 8);
    for (var x = 0; x < n; x++) {
      for (var y = 0; y < n; y++) {
        if (finder(x, y)) {
          final fx = x < 7 ? x : x - (n - 7);
          final fy = y < 7 ? y : y - (n - 7);
          final edge = fx == 0 || fx == 6 || fy == 0 || fy == 6;
          final core = fx >= 2 && fx <= 4 && fy >= 2 && fy <= 4;
          if (edge || core) c.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), p);
        } else if (r.nextBool()) {
          c.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter o) => o.seed != seed;
}

class PayPage extends ConsumerStatefulWidget {
  final String id, m;
  const PayPage(this.id, this.m, {super.key});
  @override
  ConsumerState<PayPage> createState() => _PayState();
}

class _PayState extends ConsumerState<PayPage> {
  String bank = 'Bank A', wallet = 'E-Wallet A';
  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final o = a.order(widget.id);
    if (o == null) return const Pg('Pembayaran', EmptyState(Icons.error_outline, 'Pesanan tidak ditemukan'));
    final num = o.id.codeUnits.fold<int>(7, (p, c) => (p * 31 + c) % 100000000);
    final label = {'qris': 'QRIS (DEMO)', 'bank': 'Transfer Bank (DEMO)', 'ewallet': 'E-Wallet (DEMO)'}[widget.m] ?? 'Pembayaran';
    if (o.status != 'pending') {
      return Pg(label, Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Center(child: StatusChip(o.status)),
        gap(16),
        Padding(padding: const EdgeInsets.all(20), child: Btn('Lihat Detail Pesanan', () => context.go('/order/${o.id}'))),
      ]));
    }
    Widget body;
    if (widget.m == 'qris') {
      body = Column(children: [
        Container(
          width: 220, height: 220, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(18)),
          child: CustomPaint(painter: _QrPainter(num)),
        ),
        gap(10),
        const Text('DEMO — BUKAN KODE QRIS ASLI', style: TextStyle(color: kErr, fontWeight: FontWeight.w700, fontSize: 12)),
      ]);
    } else if (widget.m == 'bank') {
      body = Column(children: [
        Wrap(spacing: 8, children: [for (final b in ['Bank A', 'Bank B', 'Bank C']) ChoiceChip(label: Text(b), selected: bank == b, onSelected: (_) => setState(() => bank = b))]),
        gap(12),
        Box(child: Column(children: [KV('Bank (fiktif)', bank), KV('Nomor VA (DEMO)', 'DEMO-${num.toString().padLeft(8, '0')}'), const Text('Nomor ini fiktif, jangan transfer uang.', style: TextStyle(color: kErr, fontSize: 12))])),
      ]);
    } else {
      body = Column(children: [
        Wrap(spacing: 8, children: [for (final w in ['E-Wallet A', 'E-Wallet B', 'E-Wallet C']) ChoiceChip(label: Text(w), selected: wallet == w, onSelected: (_) => setState(() => wallet = w))]),
        gap(12),
        Box(child: Column(children: [KV('Dompet (fiktif)', wallet), KV('Nomor (DEMO)', '0800-DEMO-${num % 10000}')])),
      ]);
    }
    return Pg(
      label,
      ListView(padding: const EdgeInsets.all(20), children: [
        const DemoBanner(text: 'DEMO: Tidak ada pembayaran nyata. Gunakan tombol simulasi di bawah.'),
        gap(16),
        Center(child: Text(rp(o.total), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800))),
        gap(16),
        body,
        gap(24),
        Btn('Simulasikan Pembayaran Berhasil', () {
          a.pay(o.id, 'paid');
          context.pushReplacement('/success/${o.id}');
        }, color: kOk),
        gap(10),
        Btn('Simulasikan Pembayaran Gagal', () {
          a.pay(o.id, 'failed');
          context.go('/order/${o.id}');
        }, color: kErr),
        gap(10),
        Btn('Simulasikan Pembayaran Kedaluwarsa', () {
          a.pay(o.id, 'expired');
          context.go('/order/${o.id}');
        }, secondary: true),
      ]),
    );
  }
}

class SuccessPage extends ConsumerWidget {
  final String id;
  const SuccessPage(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Pg(
        '',
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.check_circle, size: 88, color: kOk),
            gap(16),
            const Text('Pembayaran Berhasil (DEMO)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            gap(8),
            Text(id, style: const TextStyle(color: kSub)),
            gap(32),
            Btn('Proses Pesanan', () => context.pushReplacement('/processing/$id')),
            gap(10),
            Btn('Lihat Detail', () => context.go('/order/$id'), secondary: true),
          ]),
        ),
        back: false,
      );
}

class ProcessingPage extends ConsumerStatefulWidget {
  final String id;
  const ProcessingPage(this.id, {super.key});
  @override
  ConsumerState<ProcessingPage> createState() => _ProcState();
}

class _ProcState extends ConsumerState<ProcessingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(appProvider).process(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appProvider);
    final o = a.order(widget.id);
    if (o == null) return const Pg('Proses', EmptyState(Icons.error_outline, 'Pesanan tidak ditemukan'));
    final busy = a.busyId == o.id;
    final done = o.status == 'success' || o.status == 'failed';
    return Pg(
      'Pemrosesan Pesanan',
      Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (busy) const CircularProgressIndicator() else Icon(o.status == 'success' ? Icons.check_circle : (o.status == 'failed' ? Icons.cancel : Icons.hourglass_top), size: 80, color: o.status == 'success' ? kOk : (o.status == 'failed' ? kErr : kAccent)),
          gap(16),
          StatusChip(o.status),
          gap(10),
          Text(busy ? 'Menghubungi supplier tiruan...' : o.note, textAlign: TextAlign.center, style: const TextStyle(color: kSub)),
          gap(6),
          const Text('Simulasi saja. Tidak ada item game nyata yang dikirim.', textAlign: TextAlign.center, style: TextStyle(color: kErr, fontSize: 12)),
          gap(28),
          if (o.status == 'processing' && !busy) ...[Btn('Cek Status', () => a.check(o.id)), gap(10)],
          if (done || o.status == 'processing') Btn('Lihat Detail', () => context.go('/order/${o.id}'), secondary: true),
        ]),
      ),
      back: false,
    );
  }
}

class OrderDetailPage extends ConsumerWidget {
  final String id;
  const OrderDetailPage(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    final o = a.order(id);
    if (o == null) return const Pg('Detail Pesanan', EmptyState(Icons.error_outline, 'Pesanan tidak ditemukan'));
    final steps = ['pending', 'paid', 'processing', o.status == 'failed' ? 'failed' : 'success'];
    return Pg(
      'Detail Pesanan',
      ListView(padding: const EdgeInsets.all(20), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(o.id, style: const TextStyle(fontWeight: FontWeight.w700)), StatusChip(o.status)]),
        gap(12),
        Box(child: Column(children: [
          KV('Game', o.gameName), KV('Item', o.item),
          KV('ID Pemain', o.serverId.isEmpty ? o.userId : '${o.userId} (${o.serverId})'),
          KV('Metode', o.method.isEmpty ? '-' : o.method.toUpperCase()),
          KV('Total', rp(o.total)), KV('Dibuat', fmt(o.createdAt)), KV('Diperbarui', fmt(o.updatedAt)),
          KV('Ref. supplier (DEMO)', o.supplierRef.isEmpty ? '-' : o.supplierRef),
          if (o.note.isNotEmpty) KV('Catatan', o.note),
        ])),
        title('Status'),
        if (o.status == 'expired' || (o.status == 'failed' && o.supplierRef.isEmpty))
          Row(children: [StatusChip(o.status), const SizedBox(width: 8), const Text('Pembayaran tidak selesai', style: TextStyle(color: kSub))])
        else
          for (final s in steps) ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(steps.indexOf(o.status) >= steps.indexOf(s) ? Icons.check_circle : Icons.radio_button_unchecked, color: steps.indexOf(o.status) >= steps.indexOf(s) ? kOk : kSub), title: Text(statusLabel[s]!)),
        gap(8),
        const DemoBanner(),
      ]),
      bottom: o.status == 'pending'
          ? Btn('Bayar Sekarang', () => context.push('/method/${o.id}'))
          : o.status == 'paid'
              ? Btn('Proses Pesanan', () => context.push('/processing/${o.id}'))
              : o.status == 'processing'
                  ? Btn('Cek Status', () => a.check(o.id))
                  : null,
    );
  }
}

// ---------- Misc ----------
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    return Pg(
      'Notifikasi',
      a.notifs.isEmpty
          ? const EmptyState(Icons.notifications_none, 'Belum ada notifikasi')
          : ListView(padding: const EdgeInsets.all(20), children: [for (final n in a.notifs) Padding(padding: const EdgeInsets.only(bottom: 10), child: Box(child: Text(n, style: const TextStyle(fontSize: 13))))]),
      actions: [IconButton(onPressed: a.notifs.isEmpty ? null : a.clearNotifs, icon: const Icon(Icons.delete_outline))],
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    return Pg(
      'Pengaturan',
      ListView(padding: const EdgeInsets.all(20), children: [
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Notifikasi dalam aplikasi'), value: a.notifOn, onChanged: a.setNotif),
        const ListTile(contentPadding: EdgeInsets.zero, title: Text('Bahasa'), trailing: Text('Indonesia')),
        const ListTile(contentPadding: EdgeInsets.zero, title: Text('Mata uang'), trailing: Text('IDR')),
        const ListTile(contentPadding: EdgeInsets.zero, title: Text('Zona waktu'), trailing: Text('Asia/Jakarta')),
        gap(16),
        Btn('Reset Data Demo', () => showDialog<void>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Reset data demo?'),
                content: const Text('Semua pesanan, notifikasi, dan perubahan harga akan dihapus.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
                  TextButton(onPressed: () { a.reset(); Navigator.pop(c); toast(context, 'Data demo direset'); }, child: const Text('Reset')),
                ],
              ),
            ), color: kErr),
      ]),
    );
  }
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Pusat Bantuan',
        ListView(padding: const EdgeInsets.all(20), children: const [
          ExpansionTile(title: Text('Apakah top up ini nyata?'), children: [Padding(padding: EdgeInsets.all(14), child: Text('Tidak. Nerofy adalah prototype. Pembayaran dan top up hanya simulasi.'))]),
          ExpansionTile(title: Text('Bagaimana cara membuat pesanan?'), children: [Padding(padding: EdgeInsets.all(14), child: Text('Pilih game, nominal, isi ID, lalu pilih metode pembayaran simulasi.'))]),
          ExpansionTile(title: Text('Di mana data saya disimpan?'), children: [Padding(padding: EdgeInsets.all(14), child: Text('Hanya di perangkat Anda. Tidak ada server.'))]),
          ExpansionTile(title: Text('Cara mereset data?'), children: [Padding(padding: EdgeInsets.all(14), child: Text('Pengaturan > Reset Data Demo.'))]),
        ]),
      );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Tentang Nerofy',
        ListView(padding: const EdgeInsets.all(20), children: const [
          Center(child: Text('Nerofy', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800))),
          Center(child: Text('Versi 1.0.0 • com.nerofy.app', style: TextStyle(color: kSub))),
          SizedBox(height: 20),
          DemoBanner(text: 'Prototype interaktif gratis. Tanpa payment gateway, tanpa API supplier, tanpa transaksi finansial nyata. Nama game hanya contoh data demo; ilustrasi adalah placeholder orisinal.'),
        ]),
      );
}
