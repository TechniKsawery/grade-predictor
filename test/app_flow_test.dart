// Clicks through the real screens. Supabase answers come from the demo backend.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradepredictor/demo/demo_backend.dart';
import 'package:gradepredictor/demo/demo_data.dart';
import 'package:gradepredictor/main.dart';
import 'package:gradepredictor/providers/grade_provider.dart';
import 'package:gradepredictor/services/school_import_service.dart';
import 'package:gradepredictor/services/school_integration_service.dart';
import 'package:gradepredictor/services/supabase_service.dart';
import 'package:gradepredictor/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> signInAsDemo() => SupabaseService().signIn(DemoBackend.email, DemoBackend.password);

Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: GradePredictorApp()));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await initDemo();
  });

  setUp(() async {
    await demoBackend!.reset();
    await Supabase.instance.client.auth.signOut();
  });

  testWidgets('wrong password is rejected, the right one opens the subjects', (tester) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextField).first, DemoBackend.email);
    await tester.enterText(find.byType(TextField).last, 'wrong');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Zaloguj się'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Invalid login credentials'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, DemoBackend.password);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Zaloguj się'));
    await tester.pumpAndSettle();
    expect(find.text('Uczeń Demo'), findsOneWidget);
    expect(find.text('Matematyka'), findsOneWidget);
  });

  group('data', () {
    late ProviderContainer container;

    setUp(() async {
      await signInAsDemo();
      container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(subjectsProvider.notifier).loadSubjects(rethrowErrors: true);
    });

    test('a new grade is saved and changes the weighted average', () async {
      final notifier = container.read(gradesProvider('his').notifier);
      await notifier.loadGrades(rethrowErrors: true);
      expect(container.read(averageProvider('his')), closeTo((3 * 3 + 4.5) / 4, 0.001));

      await notifier.addGrade(6, 2, 'Projekt|2|6');
      expect(container.read(averageProvider('his')), closeTo((3 * 3 + 4.5 + 6 * 2) / 6, 0.001));

      final stored = await SupabaseService().getGrades('his');
      expect(stored.first.type, 'Projekt');
      expect(stored.first.semester, 2);
    });

    test('deleting a subject deletes its grades and exams', () async {
      await container.read(subjectsProvider.notifier).deleteSubject('mat');
      expect(container.read(subjectsProvider).map((s) => s.name), isNot(contains('Matematyka')));
      expect(await SupabaseService().getGrades('mat'), isEmpty);
      expect((await SupabaseService().getExams()).map((e) => e.subjectId), isNot(contains('mat')));
    });

    test('importing the school journal twice does not duplicate anything', () async {
      final data = processLibrusData(demoLibrusData(DateTime.now()));
      final result = SchoolSyncResult(
        subjects: (data['subjects'] as List).cast(),
        grades: (data['grades'] as List).cast(),
        exams: (data['exams'] as List).cast(),
      );
      final import = container.read(schoolImportProvider).import;

      expect(await import(result), (grades: 4, exams: 1));
      expect(await import(result), (grades: 0, exams: 0));

      final biology = container.read(subjectsProvider).singleWhere((s) => s.name == 'Biologia');
      expect(container.read(averageProvider(biology.id)), closeTo((4 * 3 + 3.5 * 2) / 5, 0.001));
      final physics = await SupabaseService().getGrades('fiz');
      expect((physics.first.points, physics.first.maxPoints), (17, 20));
    });

    test('another account does not see this data', () async {
      await SupabaseService().signUp('nowy@example.com', 'password');
      expect(await SupabaseService().getSubjects(), isEmpty);
      expect((await SupabaseService().getProfile()).displayName, 'nowy');
    });

    test('changes survive a restart', () async {
      await container.read(subjectsProvider.notifier).addSubject('Chemia');
      final restarted = DemoBackend(await SharedPreferences.getInstance());
      final client = SupabaseClient(DemoBackend.url, 'demo', httpClient: restarted.client);
      await client.auth.signInWithPassword(email: DemoBackend.email, password: DemoBackend.password);
      final names = (await client.from('subjects').select('name')).map((row) => row['name']);
      expect(names, contains('Chemia'));
      await client.dispose();
    });
  });
}
