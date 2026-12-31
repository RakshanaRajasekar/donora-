import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebase = FirebaseService();
  await firebase.initialize();
  runApp(const DonoraApp());
}
