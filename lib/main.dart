import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/set_new_password_screen.dart';
import 'features/auth/screens/signup_selection_screen.dart';
import 'features/auth/screens/firm_signup/basic_details_screen.dart';
import 'features/auth/screens/individual_signup/basic_details_screen.dart';
import 'features/auth/screens/labour_contractor_signup/basic_details_screen.dart';
import 'features/home/screens/individual_home_screen.dart';
import 'features/home/screens/firm_home_screen.dart';
import 'features/home/screens/labour_contractor_home_screen.dart';
import 'features/hive_services/screens/hive_services_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/projects/screens/projects_screen.dart';
import 'features/projects/screens/project_details_screen.dart';
import 'features/projects/screens/create_project_screen.dart';
import 'features/projects/screens/edit_project_screen.dart';






void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const KallistoApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => const SetNewPasswordScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/signup-selection',
      builder: (context, state) => const SignupSelectionScreen(),
    ),
    GoRoute(
      path: '/firm-basic-details',
      builder: (context, state) => const BasicDetailsScreen(),
    ),
    GoRoute(
      path: '/individual-basic-details',
      builder: (context, state) => const IndividualBasicDetailsScreen(),
    ),
    GoRoute(
      path: '/labour-contractor-basic-details',
      builder: (context, state) => const LabourContractorBasicDetailsScreen(),
    ),
    GoRoute(
      path: '/individual-home',
      builder: (context, state) => const IndividualHomeScreen(),
    ),
    GoRoute(
      path: '/firm-home',
      builder: (context, state) => const FirmHomeScreen(),
    ),
    GoRoute(
      path: '/labour-contractor-home',
      builder: (context, state) => const LabourContractorHomeScreen(),
    ),
    GoRoute(
      path: '/hive-services',
      builder: (context, state) => const HiveServicesScreen(),
    ),




    GoRoute(
      path: '/projects',
      builder: (context, state) => const ProjectsScreen(),
    ),
    GoRoute(
      path: '/project-details',
      builder: (context, state) => const ProjectDetailsScreen(),
    ),
    GoRoute(
      path: '/create-project',
      builder: (context, state) => const CreateProjectScreen(),
    ),
    GoRoute(
      path: '/edit-project',
      builder: (context, state) => const EditProjectScreen(),
    ),
  ],
);

class KallistoApp extends StatelessWidget {
  const KallistoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kallisto',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6DB88A),
          background: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8F8F8),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide:
                const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          hintStyle: const TextStyle(
            color: Color(0xFFAAAAAA),
            fontSize: 13,
          ),
          labelStyle: const TextStyle(
            color: Color(0xFF555555),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}