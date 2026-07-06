import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';

/// Active app configuration — override per flavor entry point later.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.dev);
