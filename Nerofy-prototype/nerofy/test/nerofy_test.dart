import 'package:flutter_test/flutter_test.dart';
import 'package:nerofy/data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('format rupiah', () => expect(rp(1500000), 'Rp1.500.000'));

  test('seed berisi 6 game dengan produk', () {
    final a = AppCtl();
    expect(a.games.length, 6);
    expect(a.games.every((g) => g.products.isNotEmpty), true);
  });

  test('siklus order & anti proses ganda', () {
    final a = AppCtl();
    final g = a.games.first;
    final o = a.createOrder(g, g.products.first, '123456789', '1234');
    expect(o.status, 'pending');
    expect(o.total, g.products.first.price + kFee);
    a.pay(o.id, 'paid');
    expect(a.order(o.id)!.status, 'paid');
    a.pay(o.id, 'failed');
    expect(a.order(o.id)!.status, 'paid');
  });

  test('login demo', () {
    final a = AppCtl();
    expect(a.login('admin@nerofy.demo', 'admin123'), isNull);
    expect(a.isAdmin, true);
    expect(a.login('x@y.z', 'salah'), isNotNull);
  });
}
