class AppConfig {
  /// Demo build: sample data kept in the browser instead of Supabase and Librus.
  static const bool isDemo = bool.fromEnvironment('DEMO');
}
