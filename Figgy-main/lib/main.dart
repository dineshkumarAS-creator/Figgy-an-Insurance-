import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:figgy_app/screens/onboarding_screen.dart';
import 'package:figgy_app/screens/main_wrapper.dart';
import 'package:shared_preferences/shared_preferences.dart';
=======
import 'package:flutter/foundation.dart';
import 'package:figgy_app/screens/onboarding_screen.dart';
import 'package:figgy_app/screens/registration_screen.dart';
import 'package:figgy_app/app/main_wrapper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:figgy_app/routes.dart';

import 'package:figgy_app/services/navigation_service.dart';
<<<<<<< HEAD
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
=======
import 'package:firebase_core/firebase_core.dart';
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }
  final prefs = await SharedPreferences.getInstance();
<<<<<<< HEAD
  final bool hasOnboarded = false; // Always show onboarding for hackathon demo
  
  runApp(MyApp(initialHome: const OnboardingScreen()));
=======
  
  // For hackathon demo: You can comment this back in to force onboarding if needed
  // await prefs.setBool('has_onboarded', false); 
  
  final String launchUrl = Uri.base.toString().toLowerCase();
  final bool forceRegistration = kIsWeb &&
      (launchUrl.contains('registration=1') ||
          launchUrl.contains('register=1') ||
          launchUrl.contains('/register'));
  final bool hasOnboarded = forceRegistration ? false : (prefs.getBool('has_onboarded') ?? false);
  
  runApp(MyApp(
    initialHome: forceRegistration
        ? const RegistrationScreen()
        : hasOnboarded
            ? const MainWrapper(initialIndex: 1) // Shield timeline tab
            : const OnboardingScreen(), // Start at Welcome flow
  ));
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
}

class MyApp extends StatelessWidget {
  final Widget initialHome;
  const MyApp({super.key, required this.initialHome});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
<<<<<<< HEAD
=======
      navigatorKey: NavigationService.navigatorKey,
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
      title: 'Figgy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF6B35)),
        useMaterial3: true,
      ),
      home: initialHome,
<<<<<<< HEAD
=======
      onGenerateRoute: AppRoutes.generateRoute,
>>>>>>> c1e1f2def721be1fc3d20f535bf225954df0a00f
    );
  }
}
