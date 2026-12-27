import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/cloud_sync.dart';
import 'data/parcel_repository.dart';
import 'data/user_repository.dart';
import 'firebase_options.dart';
import 'providers/admin_parcels_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/user_parcels_provider.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Давхаргууд: repository (SQL) -> provider (төлөв) -> дэлгэц (UI)
  // CloudSync: өөрчлөлт бүрийг Firebase руу хуулна.
  final parcelRepository = ParcelRepository();
  final cloud = CloudSync(parcelRepository);
  final auth = AuthProvider(UserRepository(), cloud);

  // Апп асахаас өмнө өмнөх нэвтрэлтийг сэргээнэ.
  await auth.loadSavedLogin();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => UserParcelsProvider(parcelRepository, cloud),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminParcelsProvider(parcelRepository, cloud),
        ),
      ],
      child: CargoApp(router: createRouter(auth)),
    ),
  );
}

class CargoApp extends StatelessWidget {
  const CargoApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Карго',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      routerConfig: router,
    );
  }
}
