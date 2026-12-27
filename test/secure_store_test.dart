import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradepredictor/services/secure_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('moves a password saved by an older version and removes the plain copy', () async {
    SharedPreferences.setMockInitialValues({'librus_password': 'example'});
    FlutterSecureStorage.setMockInitialValues({});

    expect(await SecureStore.read('librus_password'), 'example');
    expect((await SharedPreferences.getInstance()).getString('librus_password'), isNull);
    expect(await const FlutterSecureStorage().read(key: 'librus_password'), 'example');
  });

  test('new passwords never reach plain preferences', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    expect(await SecureStore.write('librus_password', 'example'), isTrue);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    expect(await SecureStore.read('librus_password'), 'example');
  });
}
