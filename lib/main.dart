import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';

void main() {
  // It's good practice to initialize services that might be needed globally here,
  // or use a proper dependency injection solution for larger apps.
  final AuthService authService = AuthService();
  runApp(MainApp(authService: authService));
}

class MainApp extends StatelessWidget {
  final AuthService authService;

  const MainApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuizCard App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // You can define a more detailed theme here
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(150, 40), // Common button size
          ),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 1, // Subtle shadow for app bars
          centerTitle: true,
        ),
      ),
      debugShowCheckedModeBanner: false, // Hides the debug banner
      home: LoginScreen(authService: authService),
      // You might want to define routes for named navigation later:
      // routes: {
      //   '/login': (context) => LoginScreen(authService: authService),
      //   '/deckList': (context) => DeckListScreen(authService: authService),
      //   // etc.
      // },
    );
  }
}
