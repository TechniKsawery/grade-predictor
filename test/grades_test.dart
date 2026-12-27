import 'package:flutter_test/flutter_test.dart';
import 'package:gradepredictor/models/grade.dart';
import 'package:gradepredictor/providers/grade_provider.dart';
import 'package:gradepredictor/services/school_import_service.dart';
import 'package:gradepredictor/services/school_integration_service.dart';

Grade grade(double value, {double weight = 1, int semester = 1, String? rawText, DateTime? date}) => Grade(
  id: 'id', subjectId: 's', grade: value, weight: weight, type: 'Kartkówka',
  semester: semester, rawText: rawText, date: date ?? DateTime(2026, 1, 10),
);

Map<String, dynamic> raw(String text, {int semester = 1, double weight = 1, String date = '2026-01-10 10:00:00'}) => {
  'type': 'Kartkówka|$semester|$text', 'grade': 5.0, 'weight': weight, 'date': date,
};

void main() {
  group('weightedAverage', () {
    test('uses weights', () {
      expect(weightedAverage([grade(5, weight: 3), grade(1)]), 4.0);
    });
    test('ignores entries without a grade value', () {
      expect(weightedAverage([grade(5), grade(0, weight: 10)]), 5.0);
      expect(weightedAverage([grade(0)]), 0.0);
      expect(weightedAverage([]), 0.0);
    });
  });

  group('findNewGrades', () {
    test('importing the same list again adds nothing', () {
      expect(findNewGrades([raw('5')], [grade(5, rawText: '5', date: DateTime(2026, 1, 10))]), isEmpty);
    });
    test('recognises grades saved with the import date by older versions', () {
      expect(findNewGrades([raw('5')], [grade(5, rawText: '5', date: DateTime(2026, 3, 1))]), isEmpty);
    });
    test('keeps two identical grades received on different days', () {
      final result = findNewGrades(
        [raw('5'), raw('5', date: '2026-02-01')],
        [grade(5, rawText: '5', date: DateTime(2026, 1, 10))],
      );
      expect(result.single['date'], '2026-02-01');
    });
    test('does not bring back a value corrected by the user', () {
      expect(findNewGrades([raw('5')], [grade(4, rawText: '5')]), isEmpty);
    });
    test('distinguishes semester, weight and grades typed by hand', () {
      expect(findNewGrades([raw('5', semester: 2)], [grade(5, rawText: '5')]), hasLength(1));
      expect(findNewGrades([raw('5', weight: 3)], [grade(5, rawText: '5')]), hasLength(1));
      expect(findNewGrades([raw('5')], [grade(5)]), hasLength(1));
    });
  });

  test('processLibrusData reads grades, points and exams', () {
    final result = processLibrusData({
      'rawSubjects': [{'Id': 1, 'Name': 'Matematyka'}, {'Id': 2, 'Name': 'Fizyka'}],
      'rawCategories': [{'Id': 7, 'Name': 'Sprawdzian', 'Weight': 3}, {'Id': 8, 'Name': 'Test', 'Weight': 1}],
      'rawGrades': [
        {'Subject': {'Id': 1}, 'Category': {'Id': 7}, 'Grade': '4+', 'Semester': 2, 'Date': '2026-02-03'},
        {'Subject': {'Id': 1}, 'Category': {'Id': 7}, 'Grade': '5-', 'Semester': 1, 'Date': '2026-01-03'},
        {'Subject': {'Id': 1}, 'Category': {'Id': 7}, 'Grade': 'np', 'Semester': 1, 'Date': '2026-01-04'},
        {'Subject': {'Id': 2}, 'Category': {'Id': 8}, 'Grade': '12/15', 'Semester': 1, 'Date': '2026-01-05'},
      ],
      'rawHomeWorks': [{'Subject': {'Id': 1}, 'Content': 'Funkcje', 'Date': '2026-03-01'}],
    });
    final grades = (result['grades'] as List).cast<Map<String, dynamic>>();
    expect(grades.map((g) => g['grade']), [4.5, 4.75, 0.0, 0.0]);
    expect(grades[0]['weight'], 3.0);
    expect(grades[0]['type'], 'Sprawdzian|2|4+');
    expect(grades[3]['points'], 12.0);
    expect(grades[3]['max_points'], 15.0);
    expect((result['exams'] as List).single['title'], 'Funkcje');
  });
}
