import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/app.dart';
import 'core/di/injection_container.dart';
import 'shared/local/hive_service.dart';

/// PathUrlStrategy that silences pushState/replaceState errors thrown by
/// the DDC debug-mode iframe sandbox (document becomes null after hot-restart).
class _SafePathUrlStrategy extends PathUrlStrategy {
  @override
  void pushState(Object? state, String title, String url) {
    try {
      super.pushState(state, title, url);
    } catch (_) {}
  }

  @override
  void replaceState(Object? state, String title, String url) {
    try {
      super.replaceState(state, title, url);
    } catch (_) {}
  }
}

void main() async {
  setUrlStrategy(_SafePathUrlStrategy());
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final hiveService = HiveService();
  await hiveService.init();

  await initDependencies();

  runApp(const App());
}
