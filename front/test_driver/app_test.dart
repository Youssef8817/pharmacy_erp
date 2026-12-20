import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  late FlutterDriver driver;

  Future<void> submitLogin(String email, String password) async {
    final emailField = find.byValueKey('login-email');
    final passwordField = find.byValueKey('login-password');

    await driver.tap(emailField);
    await driver.enterText(email);
    await driver.tap(passwordField);
    await driver.enterText(password);
    await driver.tap(find.byValueKey('login-submit'));
  }

  setUpAll(() async {
    driver = await FlutterDriver.connect();
    await driver.waitUntilFirstFrameRasterized();
  });

  tearDownAll(() async {
    await driver.close();
  });

  test('rejects invalid credentials', () async {
    await driver.waitFor(find.byValueKey('login-email'));
    await submitLogin('invalid@pharmacy.test', 'wrong-password');
    await driver.waitFor(
      find.text('Invalid credentials'),
      timeout: const Duration(seconds: 10),
    );
  });

  test('logs in and exercises primary screens', () async {
    await submitLogin('owner@pharmacy.test', 'password');
    await driver.waitFor(find.byValueKey('nav-dashboard'));

    await driver.tap(find.byValueKey('nav-pos'));
    await driver.waitFor(find.byValueKey('pos-search'));
    await driver.tap(find.byValueKey('pos-search'));
    await driver.enterText('بنادول');
    await driver.waitFor(
      find.text('بنادول 500 مجم'),
      timeout: const Duration(seconds: 10),
    );
    await driver.tap(find.text('بنادول 500 مجم'));
    await driver.waitFor(find.text('1 صنف'));

    await driver.tap(find.byValueKey('nav-inventory'));
    await driver.waitFor(find.byType('UnifiedInventoryScreen'));
    await driver.waitFor(find.text('ملخص صحة المخزون'));
    await driver.tap(find.text('دفعات المخزون'));
    await driver.waitFor(find.text('الدفعة: B-2025-001  •  المورد: PharmaCo'));

    await driver.tap(find.byValueKey('nav-reservations'));
    await driver.waitFor(find.byType('ReservationsScreen'));
    await driver.waitFor(find.text('الحجوزات'));

    await driver.tap(find.byValueKey('nav-reports'));
    await driver.waitFor(find.byType('ReportsScreen'));
    await driver.waitFor(find.text('التقارير'));

    await driver.tap(find.byValueKey('nav-users-settings'));
    await driver.waitFor(find.byType('UsersSettingsScreen'));
    await driver.waitFor(find.text('المستخدمون'));

    await driver.tap(find.byValueKey('nav-dashboard'));
    await driver.waitFor(find.byType('DashboardScreen'));
  });
}
