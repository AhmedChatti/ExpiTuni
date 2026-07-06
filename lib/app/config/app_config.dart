/// Application environment flavors.
enum AppFlavor {
  dev,
  staging,
  prod,
}

/// Runtime configuration for the active flavor.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.firebaseProjectId,
    required this.enableCrashlytics,
    required this.enableAnalytics,
  });

  final AppFlavor flavor;
  final String appName;
  final String firebaseProjectId;
  final bool enableCrashlytics;
  final bool enableAnalytics;

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;

  /// Default dev configuration — replace [firebaseProjectId] after Firebase setup.
  static const AppConfig dev = AppConfig(
    flavor: AppFlavor.dev,
    appName: 'Tunisia Explorer (Dev)',
    firebaseProjectId: 'expituni',
    enableCrashlytics: false,
    enableAnalytics: false,
  );

  static const AppConfig staging = AppConfig(
    flavor: AppFlavor.staging,
    appName: 'Tunisia Explorer (Staging)',
    firebaseProjectId: 'expituni',
    enableCrashlytics: true,
    enableAnalytics: true,
  );

  static const AppConfig prod = AppConfig(
    flavor: AppFlavor.prod,
    appName: 'Tunisia Explorer',
    firebaseProjectId: 'expituni',
    enableCrashlytics: true,
    enableAnalytics: true,
  );
}
