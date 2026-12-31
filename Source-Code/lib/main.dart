import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServiceLocator.instance.init();
  runApp(SplitraApp(localStorage: ServiceLocator.instance.localStorage));
}
