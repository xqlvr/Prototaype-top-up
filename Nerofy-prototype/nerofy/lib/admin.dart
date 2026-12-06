import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'data.dart';
import 'ui.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(appProvider);
    if (!a.isAdmin) return const Pg('Admin', EmptyState(Icons.lock_outline, 'Masuk dengan akun admin demo'));
    Widget stat(String t, String v) => SizedBox(width: 160, child: Box(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(color: kSub, fontSize: 12)), gap(4), Text(v, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))])));
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('Admin (DEMO)'), bottom: const TabBar(tabs: [Tab(text: 'Dashboard'), Tab(text: 'Pesanan'), Tab(text: 'Katalog')])),
        body: TabBarView(children: [
          ListView(padding: const EdgeInsets.all(20), children: [
            const DemoBanner(text: 'Mode admin lokal untuk prototype. Tidak ada kredensial atau hak akses produksi.'),
            gap(14),
            Wrap(spacing: 12, runSpacing: 12, children: [
              stat('Total transaksi', '${a.orders.length}'),
              stat('Pendapatan simulasi', rp(a.revenue)),
              stat('Estimasi profit (7%)', rp(a.profit)),
              stat('Pesanan sukses', '${a.count(['success'])}'),
              stat('Pending/diproses', '${a.count(['pending', 'paid', 'processing'])}'),
              stat('Gagal/kedaluwarsa', '${a.count(['failed', 'expired'])}'),
            ]),
            gap(12),
            FutureBuilder<int>(future: a.supplier.getBalance(), builder: (c, s) => KV('Saldo supplier tiruan', s.hasData ? rp(s.data!) : '...')),
            gap(12),
            Btn('Reset Database Demo', () { a.reset(); toast(context, 'Database demo direset'); }, color: kErr),
          ]),
          a.orders.isEmpty
              ? const EmptyState(Icons.receipt_long_outlined, 'Belum ada pesanan')
              : ListView(padding: const EdgeInsets.all(20), children: [
                  for (final o in a.orders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Box(
                        onTap: () => context.push('/order/${o.id}'),
                        child: Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(o.id, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), Text('${o.gameName} • ${rp(o.total)}', style: const TextStyle(color: kSub, fontSize: 12))])),
                          StatusChip(o.status),
                          PopupMenuButton<String>(
                            onSelected: (s) => a.setStatus(o.id, s),
                            itemBuilder: (c) => [for (final s in statusLabel.keys) PopupMenuItem(value: s, child: Text('Ubah ke ${statusLabel[s]}'))],
                          ),
                        ]),
                      ),
                    ),
                ]),
          ListView(padding: const EdgeInsets.all(12), children: [
            for (final g in a.games)
              ExpansionTile(
                title: Text(g.name),
                subtitle: Text(g.active ? 'Aktif' : 'Nonaktif'),
                children: [
                  SwitchListTile(title: const Text('Game aktif'), value: g.active, onChanged: (v) => a.toggleGame(g, v)),
                  for (final p in g.products)
                    ListTile(
                      title: Text(p.label),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(rp(p.price)), IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(context, a, p))]),
                    ),
                ],
              ),
          ]),
        ]),
      ),
    );
  }

  void _edit(BuildContext context, AppCtl a, Product p) {
    final c = TextEditingController(text: '${p.price}');
    showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Harga ${p.label}'),
        content: TextField(controller: c, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              final v = int.tryParse(c.text);
              if (v != null && v > 0) a.setPrice(p, v);
              Navigator.pop(d);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
