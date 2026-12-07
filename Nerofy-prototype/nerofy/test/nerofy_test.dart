import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:nerofy/data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    catalogJson = File('assets/catalog.json').readAsStringSync();
  });

  test('format rupiah', () => expect(rp(1500000), 'Rp1.500.000'));

  test('katalog berisi 200+ game dengan gambar, paket, dan bonus', () {
    final a = AppCtl();
    expect(a.games.length >= 200, true);
    expect(a.games.every((g) => g.products.isNotEmpty && File(g.image).existsSync()), true);
    final ml = a.games.firstWhere((g) => g.name == 'Mobile Legends');
    expect(ml.products.any((p) => p.first), true);
    expect(ml.products.any((p) => p.label == 'Starlight Member'), true);
    expect(ml.products.any((p) => p.label == 'Weekly Diamond Pass'), true);
  });

  test('siklus order, anti proses ganda, dan klaim bonus pertama', () {
    final a = AppCtl();
    final g = a.games.firstWhere((x) => x.name == 'Mobile Legends');
    final p = g.products.firstWhere((x) => x.first);
    final o = a.createOrder(g, p, '123456789', '1234');
    expect(o.status, 'pending');
    expect(o.total, p.price + kFee);
    expect(a.claimed(g.id, '123456789', p.id), false);
    a.pay(o.id, 'paid');
    expect(a.order(o.id)!.status, 'paid');
    a.pay(o.id, 'failed');
    expect(a.order(o.id)!.status, 'paid');
    expect(a.claimed(g.id, '123456789', p.id), true);
    expect(a.claimed(g.id, '987654321', p.id), false);
  });

  test('login demo', () {
    final a = AppCtl();
    expect(a.login('admin@nerofy.demo', 'admin123'), isNull);
    expect(a.isAdmin, true);
    expect(a.login('x@y.z', 'salah'), isNotNull);
  });
}
