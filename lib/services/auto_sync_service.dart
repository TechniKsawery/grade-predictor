import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'school_import_service.dart';
import 'school_integration_service.dart';
import 'secure_store.dart';

class AutoSyncStatus {
  final bool isSyncing;
  final bool isEnabled;
  final DateTime? lastSync;
  final String? lastError;
  final int newGradesCount;
  final int newExamsCount;

  const AutoSyncStatus({
    this.isSyncing = false,
    this.isEnabled = false,
    this.lastSync,
    this.lastError,
    this.newGradesCount = 0,
    this.newExamsCount = 0,
  });

  AutoSyncStatus copyWith({
    bool? isSyncing,
    bool? isEnabled,
    DateTime? lastSync,
    String? lastError,
    bool clearError = false,
    int? newGradesCount,
    int? newExamsCount,
  }) => AutoSyncStatus(
    isSyncing: isSyncing ?? this.isSyncing,
    isEnabled: isEnabled ?? this.isEnabled,
    lastSync: lastSync ?? this.lastSync,
    lastError: clearError ? null : lastError ?? this.lastError,
    newGradesCount: newGradesCount ?? this.newGradesCount,
    newExamsCount: newExamsCount ?? this.newExamsCount,
  );
}

class AutoSyncNotifier extends StateNotifier<AutoSyncStatus> {
  final Ref _ref;
  Timer? _timer;
  static const Duration _syncInterval = Duration(minutes: 15);

  static const String _prefEmail = 'librus_email';
  static const String _prefPassword = 'librus_password';
  static const String _prefEnabled = 'librus_auto_sync';
  static const String _prefProvider = 'librus_provider';
  static const String _prefOwner = 'librus_owner';

  AutoSyncNotifier(this._ref) : super(const AutoSyncStatus()) {
    _init();
  }

  String? get _currentUserId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_prefEnabled) ?? false;
    if (enabled && mounted) {
      state = state.copyWith(isEnabled: true);
      _startTimer();
    }
  }

  Future<void> saveCredentials({
    required String email,
    required String password,
    required SchoolProvider provider,
    required bool enableAutoSync,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefEmail, email);
    final passwordSaved = await SecureStore.write(_prefPassword, password);
    await prefs.setString(_prefProvider, provider.name);
    // Grades go only to the app account that connected the journal
    final userId = _currentUserId;
    if (userId != null) await prefs.setString(_prefOwner, userId);

    // Without a stored password there is nothing to sync with
    final enabled = enableAutoSync && passwordSaved;
    await prefs.setBool(_prefEnabled, enabled);
    state = state.copyWith(isEnabled: enabled);

    if (enabled) {
      _startTimer();
    } else {
      _stopTimer();
    }
  }

  Future<(String?, String?, SchoolProvider)> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_prefEmail);
    final password = await SecureStore.read(_prefPassword);
    final providerName = prefs.getString(_prefProvider) ?? 'librus';
    final provider = providerName == 'vulcan' ? SchoolProvider.vulcan : SchoolProvider.librus;
    return (email, password, provider);
  }

  Future<bool> hasCredentials() async {
    final (email, password, _) = await loadCredentials();
    return email != null && email.isNotEmpty && password != null && password.isNotEmpty;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_syncInterval, (_) => syncNow());
    // Schedule first sync shortly after start to avoid blocking startup
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && state.isEnabled) syncNow();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Downloads the journal and saves new grades and exams.
  Future<SchoolSyncResult?> syncNow() async {
    if (state.isSyncing) return null;

    final userId = _currentUserId;
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString(_prefOwner);
    if (userId == null || (owner != null && owner != userId)) return null;

    final (email, password, provider) = await loadCredentials();
    if (email == null || password == null) return null;

    state = state.copyWith(isSyncing: true, clearError: true);
    try {
      final service = SchoolIntegrationService(
        email: email,
        password: password,
        provider: provider,
      );
      final result = await service.sync();
      // The user may have signed out or switched accounts in the meantime
      if (!mounted) return null;
      if (_currentUserId != userId) {
        state = state.copyWith(isSyncing: false);
        return null;
      }
      // Credentials saved by older versions have no owner: show the result, but let the
      // user confirm the import on the sync screen
      final imported = owner == null
          ? (grades: 0, exams: 0)
          : await _ref.read(schoolImportProvider).import(result);
      if (!mounted) return null;

      state = state.copyWith(
        isSyncing: false,
        lastSync: DateTime.now(),
        newGradesCount: imported.grades,
        newExamsCount: imported.exams,
      );
      return result;
    } catch (e) {
      if (!mounted) return null;
      state = state.copyWith(
        isSyncing: false,
        lastError: e.toString(),
      );
      debugPrint('[AutoSync] Error: $e');
      return null;
    }
  }

  Future<void> disableAutoSync() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, false);
    _stopTimer();
    state = state.copyWith(isEnabled: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final autoSyncProvider = StateNotifierProvider<AutoSyncNotifier, AutoSyncStatus>((ref) {
  return AutoSyncNotifier(ref);
});
