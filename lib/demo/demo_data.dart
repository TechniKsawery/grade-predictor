import 'demo_backend.dart';

const _userId = 'demo-user';

/// Sample tables. Dates are counted from [now], so the calendar is never empty.
Map<String, List<Map<String, dynamic>>> demoTables(DateTime now) {
  String day(int offset, [int hour = 9]) => DateTime(now.year, now.month, now.day + offset, hour).toIso8601String();

  Map<String, dynamic> subject(String id, String name, {String mode = 'grades', double? max, double? bonus}) => {
    'id': id,
    'user_id': _userId,
    'name': name,
    'grading_mode': mode,
    'max_normal_points': max,
    'max_bonus_points': bonus,
    'custom_grading_scale': null,
    'created_at': day(-120),
  };

  var gradeNumber = 0;
  Map<String, dynamic> grade(String subject, double value, double weight, String type, String text, int daysAgo,
          {int semester = 1, double? points, double? max}) =>
      {
        'id': 'grade-${++gradeNumber}',
        'subject_id': subject,
        'grade': value,
        'weight': weight,
        'type': '$type|$semester|$text',
        'date': day(-daysAgo),
        'points': points,
        'max_points': max,
      };

  var examNumber = 0;
  Map<String, dynamic> exam(String subject, String title, int offset, {double weight = 3}) => {
    'id': 'exam-${++examNumber}',
    'subject_id': subject,
    'title': title,
    'date': day(offset),
    'weight': weight,
    'max_points': null,
  };

  return {
    'users': [
      {'id': _userId, 'email': DemoBackend.email},
    ],
    'profiles': [
      {'id': _userId, 'display_name': 'Uczeń Demo', 'avatar_url': null},
    ],
    'subjects': [
      subject('mat', 'Matematyka'),
      subject('pol', 'Język polski'),
      subject('ang', 'Język angielski'),
      subject('inf', 'Informatyka'),
      subject('fiz', 'Fizyka', mode: 'mixed', max: 70, bonus: 10),
      subject('his', 'Historia'),
    ],
    'grades': [
      grade('mat', 4, 3, 'Sprawdzian', '4', 96),
      grade('mat', 3.5, 2, 'Kartkówka', '3+', 80),
      grade('mat', 5, 1, 'Odpowiedź ustna', '5', 61),
      grade('mat', 2, 3, 'Sprawdzian', '2', 40),
      grade('mat', 4.5, 3, 'Sprawdzian', '4+', 26, semester: 2),
      grade('mat', 5, 2, 'Kartkówka', '5', 9, semester: 2),
      grade('pol', 3, 3, 'Sprawdzian', '3', 88),
      grade('pol', 4, 2, 'Kartkówka', '4', 55),
      grade('pol', 4.75, 3, 'Wypracowanie', '5-', 21, semester: 2),
      grade('ang', 5, 3, 'Sprawdzian', '5', 90),
      grade('ang', 5.5, 1, 'Odpowiedź ustna', '5+', 47),
      grade('ang', 4, 2, 'Kartkówka', '4', 12, semester: 2),
      grade('inf', 6, 3, 'Projekt', '6', 70),
      grade('inf', 5, 2, 'Kartkówka', '5', 33),
      grade('inf', 6, 3, 'Projekt', '6', 6, semester: 2),
      grade('fiz', 0, 1, 'Sprawdzian', '31/40', 75, points: 31, max: 40),
      grade('fiz', 0, 1, 'Kartkówka', '12/15', 44, points: 12, max: 15),
      grade('fiz', 4, 2, 'Odpowiedź ustna', '4', 30),
      grade('fiz', 0, 1, 'Kartkówka', '9/15', 15, semester: 2, points: 9, max: 15),
      grade('his', 3, 3, 'Sprawdzian', '3', 66),
      grade('his', 4.5, 1, 'Odpowiedź ustna', '4+', 29),
    ],
    'exams': [
      exam('mat', 'Funkcja kwadratowa', 3),
      exam('ang', 'Słówka, dział 5', 5, weight: 1),
      exam('his', 'Druga wojna światowa', 9),
      exam('fiz', 'Prąd elektryczny', 12, weight: 2),
      exam('pol', 'Lalka: test ze znajomości lektury', 18, weight: 2),
    ],
  };
}

/// A made-up answer of the Librus API. It goes through the same parser as real data.
Map<String, dynamic> demoLibrusData(DateTime now) {
  String day(int offset) => DateTime(now.year, now.month, now.day + offset, 9).toString().split('.').first;
  Map<String, dynamic> ref(int id) => {'Id': id};
  return {
    'rawSubjects': [
      {'Id': 1, 'Name': 'Matematyka'},
      {'Id': 2, 'Name': 'Fizyka'},
      {'Id': 3, 'Name': 'Biologia'},
    ],
    'rawCategories': [
      {'Id': 11, 'Name': 'Sprawdzian', 'Weight': 3},
      {'Id': 12, 'Name': 'Kartkówka', 'Weight': 2},
      {'Id': 13, 'Name': 'Praca na punkty', 'Weight': 1},
    ],
    'rawComments': [
      {'Id': 21, 'Text': 'max: 20 pkt'},
    ],
    'rawGrades': [
      {'Subject': ref(1), 'Category': ref(12), 'Grade': '5-', 'Semester': 2, 'AddDate': day(-2)},
      {'Subject': ref(2), 'Category': ref(13), 'Grade': '17', 'Comments': [ref(21)], 'Semester': 2, 'AddDate': day(-3)},
      {'Subject': ref(3), 'Category': ref(11), 'Grade': '4', 'Semester': 2, 'AddDate': day(-8)},
      {'Subject': ref(3), 'Category': ref(12), 'Grade': '3+', 'Semester': 2, 'AddDate': day(-4)},
    ],
    'rawPointGrades': <dynamic>[],
    'rawHomeWorks': [
      {'Subject': ref(3), 'Content': 'Budowa komórki', 'Date': day(7)},
    ],
    'rawEvents': <dynamic>[],
  };
}
