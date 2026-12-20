class EnvironmentSettings {
  const EnvironmentSettings({
    this.baseUrl = const String.fromEnvironment(
      'BASE_URL',
      defaultValue: 'http://localhost:8080',
    ),
    this.isProduction = const bool.fromEnvironment('IS_PRODUCTION'),
    this.initialPath = const String.fromEnvironment('INITIAL_PATH'),
    this.firebaseApiKey = const String.fromEnvironment('FIREBASE_API_KEY'),
    this.authEmulatorHost = const String.fromEnvironment(
      'AUTH_EMULATOR_HOST',
    ),
    this.usesSandboxAuth = const bool.fromEnvironment('USES_SANDBOX_AUTH'),
  });

  final String baseUrl;

  final bool isProduction;

  final String initialPath;

  final String firebaseApiKey;

  final String authEmulatorHost;

  final bool usesSandboxAuth;
}
