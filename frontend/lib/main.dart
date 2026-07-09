// ignore_for_file: prefer_const_constructors, depend_on_referenced_packages

// Importing necessary modulesza
import 'package:appointment_app/main_layout.dart';
import 'package:appointment_app/models/auth_model.dart';
import 'package:appointment_app/screens/auth/login_page.dart';
import 'package:appointment_app/screens/auth/signup_page.dart';
import 'package:appointment_app/screens/splash_screen.dart';
import 'package:appointment_app/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

// Running the main application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This is for push navigator - to change pages
  static final navigatorKey = GlobalKey<NavigatorState>();

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // Define ThemeData here
    return ChangeNotifierProvider<AuthModel>(
      create: (context) => AuthModel(),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Gaze2Speech',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Pre-define input decoration
          inputDecorationTheme: const InputDecorationTheme(
            focusColor: Config.primaryColor,
            border: Config.outlinedBorder,
            focusedBorder: Config.focusBorder,
            errorBorder: Config.errorBorder,
            enabledBorder: Config.outlinedBorder,
            floatingLabelStyle: TextStyle(color: Config.primaryColor),
            prefixIconColor: Colors.black38,
          ),
          scaffoldBackgroundColor: Colors.white,
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: Config.primaryColor,
            selectedItemColor: Colors.white,
            showSelectedLabels: true,
            showUnselectedLabels: false,
            unselectedItemColor: Colors.grey.shade700,
            elevation: 10,
            type: BottomNavigationBarType.fixed,
          ),
        ),
        initialRoute: 'splash',
        routes: {
          // This is Login page
          'login': (context) => const LoginPage(),
          // This is Signup page
          'signup': (context) => const SignupPage(),
          // This is for Main layout after login
          'main': (context) => MainLayout(),
          // This is for Opening Splash Screen
          'splash': (context) => SplashScreen(),
        },
      ),
    );
  }
}
