import 'package:material_ui/material_ui.dart';

import 'app/app_root.dart';
import 'app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await bootstrap();
  runApp(AppRoot(dependencies: dependencies));
}
