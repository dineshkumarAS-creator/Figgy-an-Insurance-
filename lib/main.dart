import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:figgy_app/screens/onboarding_screen.dart';
import 'package:figgy_app/screens/registration_screen.dart';
import 'package:figgy_app/screens/splash_screen.dart';
import 'package:figgy_app/app/main_wrapper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:figgy_app/routes.dart';

import 'package:figgy_app/services/navigation_service.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }
  final prefs = await SharedPreferences.getInstance();
  
  final String launchUrl = Uri.base.toString().toLowerCase();
  final bool forceRegistration = kIsWeb &&
      (launchUrl.contains('registration=1') ||
          launchUrl.contains('register=1') ||
          launchUrl.contains('/register'));
  final bool hasOnboarded = forceRegistration ? false : (prefs.getBool('has_onboarded') ?? false);
  
  runApp(const MyApp(
    initialHome: SplashScreen(),
  ));
}

class MyApp extends StatelessWidget {
  final Widget initialHome;
  const MyApp({super.key, required this.initialHome});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: NavigationService.navigatorKey,
      title: 'Figgy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF6B35)),
        useMaterial3: true,
      ),
      builder: (context, child) {
        // Force mobile aspect ratio on web/desktop
        final mq = MediaQuery.of(context);
        const double maxWidth = 450;
        if (mq.size.width > maxWidth) {
          return Container(
            color: const Color(0xFFF3F4F6), // Soft grey background for surrounding area
            child: Center(
              child: ClipRRect(
                child: Container(
                  width: maxWidth,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 40,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: child,
                ),
              ),
            ),
          );
        }
        return child!;
      },
      home: initialHome,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
