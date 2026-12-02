import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/initial_binding.dart';
import 'config/api_config.dart';
import 'utils/app_clock.dart';

/// Servidor: `flutter run --dart-define=API_URL=http://<ip-do-servidor>:3000`
/// Demonstração (sem servidor): `flutter run --dart-define=DEMO=true`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A demonstração usa uma hora fixa (24 set · 09:10) para corresponder ao design
  if (!ApiConfig.demo) AppClock.useSystemTime();
  await InitialBinding.preparar();
  runApp(const GestaoEscolarApp());
}
