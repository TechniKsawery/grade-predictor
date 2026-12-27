import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exam.dart';
import '../models/grade.dart';
import '../providers/grade_provider.dart';
import 'school_integration_service.dart';

final schoolImportProvider = Provider((ref) => SchoolImportService(ref));

/// Splits the stored `category|semester|raw text` form of a grade type.
({String type, int semester, String? rawText}) splitGradeType(String value) {
  final parts = value.split('|');
  return (
    type: parts[0],
    semester: parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1,
    rawText: parts.length > 2 ? parts[2] : null,
  );
}

bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

DateTime _parseDate(dynamic raw) => DateTime.tryParse(raw?.toString() ?? '') ?? DateTime.now();

/// Returns the journal grades that are not in the app yet.
///
/// The journal always sends the full list, so every incoming grade is paired with one
/// stored grade that has the same category, semester, weight and original text. The date
/// only decides which pair is preferred: older versions saved the import date instead of
/// the grade date. The numeric value is ignored, because the user may have corrected it.
List<Map<String, dynamic>> findNewGrades(List<Map<String, dynamic>> incoming, List<Grade> existing) {
  final unmatched = [...existing];
  final remaining = <Map<String, dynamic>>[];

  bool matches(Map<String, dynamic> raw, Grade g) {
    final parts = splitGradeType(raw['type']?.toString() ?? 'test');
    return g.type == parts.type &&
        g.semester == parts.semester &&
        g.rawText == parts.rawText &&
        g.weight == ((raw['weight'] as num?)?.toDouble() ?? 1);
  }

  for (final raw in incoming) {
    final date = _parseDate(raw['date']);
    final index = unmatched.indexWhere((g) => matches(raw, g) && _isSameDay(g.date, date));
    if (index >= 0) {
      unmatched.removeAt(index);
    } else {
      remaining.add(raw);
    }
  }

  return remaining.where((raw) {
    final index = unmatched.indexWhere((g) => matches(raw, g));
    if (index < 0) return true;
    unmatched.removeAt(index);
    return false;
  }).toList();
}

/// Saves the data downloaded from the school journal, skipping what is already stored.
class SchoolImportService {
  static const int _batchSize = 10;
  final Ref _ref;
  SchoolImportService(this._ref);

  Future<({int grades, int exams})> import(
    SchoolSyncResult result, {
    String defaultSubject = 'Przedmiot',
    String defaultExamTitle = 'Sprawdzian',
  }) async {
    // Without the current list every subject would look new and be added twice
    await _ref.read(subjectsProvider.notifier).loadSubjects(rethrowErrors: true);
    final known = _ref.read(subjectsProvider).map((s) => s.name).toSet();
    for (final raw in result.subjects) {
      final name = raw['name']?.toString() ?? defaultSubject;
      if (!known.add(name)) continue;
      await _ref.read(subjectsProvider.notifier).addSubjectWithPoints(
        name,
        gradingMode: (raw['grading_mode'] ?? 'mixed').toString(),
        maxNormalPoints: (raw['max_normal_points'] as num?)?.toDouble(),
        maxBonusPoints: (raw['max_bonus_points'] as num?)?.toDouble(),
      );
    }

    final subjectIds = <String, String>{
      for (final s in _ref.read(subjectsProvider)) s.name: s.id,
    };

    final tasks = <Future<void> Function()>[];
    var gradeCount = 0;
    final incomingBySubject = <String, List<Map<String, dynamic>>>{};
    for (final raw in result.grades) {
      final subjectId = subjectIds[raw['subject_name']?.toString() ?? ''];
      if (subjectId != null) (incomingBySubject[subjectId] ??= []).add(raw);
    }
    for (final entry in incomingBySubject.entries) {
      final notifier = _ref.read(gradesProvider(entry.key).notifier);
      await notifier.loadGrades(rethrowErrors: true);
      for (final raw in findNewGrades(entry.value, _ref.read(gradesProvider(entry.key)))) {
        gradeCount++;
        tasks.add(() => notifier.addGrade(
          (raw['grade'] as num?)?.toDouble() ?? 0,
          (raw['weight'] as num?)?.toDouble() ?? 1,
          raw['type']?.toString() ?? 'test',
          date: _parseDate(raw['date']),
          points: (raw['points'] as num?)?.toDouble(),
          maxPoints: (raw['max_points'] as num?)?.toDouble(),
        ));
      }
    }

    var examCount = 0;
    final examsNotifier = _ref.read(examsProvider.notifier);
    await examsNotifier.loadExams(rethrowErrors: true);
    final exams = [..._ref.read(examsProvider)];
    for (final raw in result.exams) {
      final subjectId = subjectIds[raw['subject_name']?.toString() ?? ''];
      if (subjectId == null) continue;
      final exam = Exam(
        id: '',
        subjectId: subjectId,
        title: raw['title']?.toString() ?? defaultExamTitle,
        date: _parseDate(raw['date']),
        weight: (raw['weight'] as num?)?.toDouble() ?? 1.0,
        maxPoints: (raw['max_points'] as num?)?.toDouble(),
      );
      final isDuplicate = exams.any((e) =>
        e.subjectId == exam.subjectId &&
        e.title.toLowerCase().trim() == exam.title.toLowerCase().trim() &&
        _isSameDay(e.date, exam.date)
      );
      if (isDuplicate) continue;
      exams.add(exam);
      examCount++;
      tasks.add(() => examsNotifier.addExam(exam));
    }

    for (var i = 0; i < tasks.length; i += _batchSize) {
      await Future.wait(tasks.skip(i).take(_batchSize).map((task) => task()));
    }
    return (grades: gradeCount, exams: examCount);
  }
}
