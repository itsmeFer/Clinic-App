import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'components/home_wrapper.dart'; 
import 'screens/login_screen.dart'; 
import 'screens/OnboardingScreen.dart'; 

void main() {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  
  // Handle splash screen di sini
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RoyalClinic',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2C7D67)),
        useMaterial3: true,
        fontFamily: GoogleFonts.montserrat().fontFamily,
      ),
      home: const InitialScreenWrapper(), 
    );
  }
}

class InitialScreenWrapper extends StatefulWidget {
  const InitialScreenWrapper({super.key});

  @override
  State<InitialScreenWrapper> createState() => _InitialScreenWrapperState();
}

class _InitialScreenWrapperState extends State<InitialScreenWrapper> {
  late Future<List<bool>> _initialChecksFuture;

  @override
  void initState() {
    super.initState();
    _initialChecksFuture = _performInitialChecks();
  }

  Future<List<bool>> _performInitialChecks() async {
    final prefs = await SharedPreferences.getInstance();
    
    final bool isFinished = prefs.getBool('onboarding_finished') ?? false; 
    final bool isLoggedIn = prefs.getString('authToken') != null;

    // Remove splash screen setelah checks selesai
    await Future.delayed(const Duration(milliseconds: 500));
    FlutterNativeSplash.remove();

    return [isFinished, isLoggedIn];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<bool>>(
      future: _initialChecksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF2C7D67)),
            ),
          );
        }
        
        final bool isFinished = snapshot.data![0];
        final bool isLoggedIn = snapshot.data![1];

        if (!isFinished) {
          return const OnboardingScreen();
        } 
        
        if (isLoggedIn) {
          return const HomeWrapper();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}