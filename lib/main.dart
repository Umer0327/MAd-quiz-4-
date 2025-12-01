import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repositories/activity_repository.dart';
import 'data/remote_api.dart';
import 'data/local_storage.dart';
import 'providers/activity_provider.dart';
import 'ui/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // For testing with the provided mock server use the emulator host:
  // - Android emulator: use http://10.0.2.2:4000
  // - iOS simulator / desktop: use http://localhost:4000
  final remote = RemoteApi(baseUrl: 'http://10.0.2.2:4000'); // Replace with real API when deploying
  final local = await LocalStorage.create();
  final repo = ActivityRepository(remoteApi: remote, localStorage: local);

  runApp(MyApp(repository: repo));
}

class MyApp extends StatelessWidget {
  final ActivityRepository repository;
  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => ActivityProvider(repository: repository)),
      ],
      child: MaterialApp(
        title: 'SmartTracker',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const HomePage(),
      ),
    );
  }
}
