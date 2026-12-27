import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config.dart';
import '../models/subject.dart';
import '../models/grade.dart';
import '../models/profile.dart';
import '../models/exam.dart';

final supabaseServiceProvider = Provider((ref) => SupabaseService());

class SupabaseService {
  final SupabaseClient client = Supabase.instance.client;

  // Auth
  Future<AuthResponse> signUp(String email, String password) async {
    return await client.auth.signUp(email: email, password: password);
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<void> updatePassword(String newPassword) async {
    await client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> updateEmail(String newEmail) async {
    await client.auth.updateUser(UserAttributes(email: newEmail));
  }

  User? get currentUser => client.auth.currentUser;

  // Profiles
  Future<Profile> getProfile() async {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', currentUser!.id)
        .single();
    
    final profile = Profile.fromJson(response);
    String? displayName = profile.displayName;
    final email = currentUser?.email;

    // If name is missing OR is identical to full email, shorten it
    if (displayName == null || displayName.isEmpty || displayName == email) {
      if (email != null && email.contains('@')) {
        displayName = email.split('@')[0];
      }
    }

    return Profile(
      id: profile.id,
      displayName: displayName,
      avatarUrl: profile.avatarUrl,
    );
  }

  Future<void> updateProfile(Profile profile) async {
    await client
        .from('profiles')
        .update(profile.toJson())
        .eq('id', currentUser!.id);
  }

  /// Sends bytes instead of a file path, so it works in the browser too.
  Future<String> uploadAvatar(XFile image) async {
    final bytes = await image.readAsBytes();
    final type = image.mimeType ?? 'image/jpeg';
    if (AppConfig.isDemo) return 'data:$type;base64,${base64Encode(bytes)}';

    final fileExt = image.name.split('.').last;
    final filePath = '${currentUser!.id}.$fileExt';
    await client.storage.from('avatars').uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: image.mimeType),
        );

    // The file name never changes; without this the old photo stays in the cache
    final version = DateTime.now().millisecondsSinceEpoch;
    return '${client.storage.from('avatars').getPublicUrl(filePath)}?v=$version';
  }

  // Subjects
  Future<List<Subject>> getSubjects() async {
    final response = await client
        .from('subjects')
        .select()
        .order('name', ascending: true);
    return (response as List).map((json) => Subject.fromJson(json)).toList();
  }

  Future<Subject> addSubject(
    String name, {
    double? maxNormalPoints,
    double? maxBonusPoints,
    String? gradingMode,
    Map<String, double>? customGradingScale,
  }) async {
    final insertMap = {
      'name': name,
      'user_id': currentUser!.id,
      'max_normal_points': maxNormalPoints,
      'max_bonus_points': maxBonusPoints,
      'grading_mode': gradingMode,
      'custom_grading_scale': customGradingScale,
    };
    final response = await client
        .from('subjects')
        .insert(insertMap)
        .select()
        .single();
    return Subject.fromJson(response);
  }

  Future<void> updateSubject(
    String id,
    String name, {
    double? maxNormalPoints,
    double? maxBonusPoints,
    String? gradingMode,
    Map<String, double>? customGradingScale,
  }) async {
    final updateMap = {
      'name': name,
      'max_normal_points': maxNormalPoints,
      'max_bonus_points': maxBonusPoints,
      'grading_mode': gradingMode,
      'custom_grading_scale': customGradingScale,
    };
    // remove nulls so we don't overwrite existing values with null unintentionally, 
    // but keep custom_grading_scale if explicitly provided (even if empty map)
    updateMap.removeWhere((key, value) => value == null && key != 'custom_grading_scale');
    await client.from('subjects').update(updateMap).eq('id', id);
  }

  Future<void> deleteSubject(String id) async {
    await client.from('subjects').delete().eq('id', id);
  }

  // Grades
  Future<List<Grade>> getGrades(String subjectId) async {
    final response = await client
        .from('grades')
        .select()
        .eq('subject_id', subjectId)
        .order('date', ascending: false);
    return (response as List).map((json) => Grade.fromJson(json)).toList();
  }

  Future<Grade> addGrade(Grade grade) async {
    final response = await client
        .from('grades')
        .insert(grade.toJson())
        .select()
        .single();
    return Grade.fromJson(response);
  }

  Future<void> updateGrade(Grade grade) async {
    await client.from('grades').update(grade.toJson()).eq('id', grade.id);
  }

  Future<void> deleteGrade(String id) async {
    await client.from('grades').delete().eq('id', id);
  }

  // Exams (calendar)
  Future<List<Exam>> getExams() async {
    final response = await client
        .from('exams')
        .select()
        .order('date', ascending: true);
    return (response as List).map((json) => Exam.fromJson(json)).toList();
  }

  Future<Exam> addExam(Exam exam) async {
    final response = await client
        .from('exams')
        .insert(exam.toJson())
        .select()
        .single();
    return Exam.fromJson(response);
  }

  Future<void> updateExam(Exam exam) async {
    await client.from('exams').update(exam.toJson()).eq('id', exam.id);
  }

  Future<void> deleteExam(String id) async {
    await client.from('exams').delete().eq('id', id);
  }
}
