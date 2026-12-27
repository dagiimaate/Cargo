import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/shipment_provider.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final auth = AuthProvider();

  await auth.restoreSession();

  runApp(CargoApp(auth: auth));
}

class CargoApp extends StatefulWidget {
  final AuthProvider? auth;

  const CargoApp({super.key, this.auth});

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final auth = widget.auth ?? AuthProvider();
  late final router = createRouter(auth);

  @override
  void dispose() {
    router.dispose();
    auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => ShipmentProvider(auth)),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'КАРГО',
        theme: ThemeData(
          colorSchemeSeed: const Color(0xff193B68),
          scaffoldBackgroundColor: const Color(0xffEAF2FF),
          useMaterial3: true,
        ),
        routerConfig: router,
      ),
    );
  }
}
