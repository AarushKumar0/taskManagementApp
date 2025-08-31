import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../data/hive_data_store.dart';
import '../view/auth/login_screen.dart';
import '../view/home/home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register all adapters
  Hive.registerAdapter<TaskPriority>(TaskPriorityAdapter()); // typeId 0
  Hive.registerAdapter<RepeatPattern>(RepeatPatternAdapter()); // typeId 1
  Hive.registerAdapter<Task>(TaskAdapter()); // typeId 2
  Hive.registerAdapter<User>(UserAdapter()); // typeId 3

  final authService = AuthService();
  await authService.init();

  final dataStore = HiveDataStore();
  await dataStore.init();

  runApp(MyApp(authService: authService, dataStore: dataStore));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  final HiveDataStore dataStore;

  const MyApp({Key? key, required this.authService, required this.dataStore}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String? currentUser = authService.getCurrentUser();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Hive Todo App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          elevation: 2,
          backgroundColor: Colors.blue,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
          bodyMedium: TextStyle(fontSize: 14, color: Colors.black54),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue.shade700),
            borderRadius: BorderRadius.circular(6),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
      home: currentUser == null
          ? LoginScreen(
              authService: authService,
              dataStore: dataStore,
            )
          : HomeView(
              currentUsername: currentUser,
              dataStore: dataStore,
            ),
    );
  }
}

