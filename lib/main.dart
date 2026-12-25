import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'router/app_router.dart';

void main() => runApp(const CargoApp());

class CargoApp extends StatefulWidget {
  const CargoApp({super.key});

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  final auth = AuthProvider();
  late final router = createRouter(auth);

  @override
  void dispose() {
    router.dispose();
    auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: auth,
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
