import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'core/firebase/firebase_options.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/set_new_password_screen.dart';
import 'features/auth/screens/signup_selection_screen.dart';
import 'features/auth/screens/firm_signup/basic_details_screen.dart';
import 'features/auth/screens/individual_signup/basic_details_screen.dart';
import 'features/auth/screens/labour_contractor_signup/basic_details_screen.dart';
import 'features/auth/screens/auth_wrapper_screen.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/labor_provider.dart';
import 'core/providers/project_provider.dart';
import 'features/home/screens/individual_home_screen.dart';
import 'features/home/screens/firm_home_screen.dart';
import 'features/home/screens/labour_contractor_home_screen.dart';
import 'features/hive_services/screens/hive_services_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/projects/screens/projects_screen.dart';
import 'features/projects/screens/project_details_screen.dart';
import 'features/projects/screens/create_project_screen.dart';
import 'features/projects/screens/edit_project_screen.dart';
import 'features/home/screens/labors_screen.dart';
import 'features/home/screens/labor_detail_screen.dart';

import 'features/home/screens/hands_screen.dart';
import 'features/home/screens/finance_screen.dart';
import 'features/home/screens/notifications_screen.dart';
import 'package:provider/provider.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/profile/screens/edit_profile_screen.dart';
import 'features/kallisto_hub/screens/kallisto_hub_screen.dart';
import 'features/kallisto_hub/screens/product_detail_screen.dart';
import 'features/kallisto_hub/screens/order_placement_screen.dart';
import 'features/kallisto_hub/screens/boq_detail_screen.dart';
import 'features/kallisto_hub/screens/cart_screen.dart';
import 'features/kallisto_hub/screens/admin_kallisto_hub_screen.dart';
import 'features/portfolio/screens/portfolio_screen.dart';
import 'features/portfolio/screens/portfolio_project_detail_screen.dart';
import 'features/portfolio/models/portfolio_project_model.dart';
import 'features/portfolio/screens/add_portfolio_project_screen.dart';
import 'features/portfolio/screens/edit_portfolio_project_screen.dart';
import 'features/portfolio/providers/portfolio_provider.dart';
import 'features/kallisto_hub/providers/hub_provider.dart';
import 'features/kallisto_hub/providers/supplier_provider.dart';
import 'core/models/project_model.dart';






void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using kallisto-db project
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Create all stream-based providers upfront so we can call startListening()
  // on them together in KallistoApp.initState() after Firebase is ready.
  final laborProvider     = LaborProvider();
  final projectProvider   = ProjectProvider();
  final portfolioProvider = PortfolioProvider();
  final hubProvider       = HubProvider();
  final supplierProvider  = SupplierProvider();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: laborProvider),
        ChangeNotifierProvider.value(value: projectProvider),
        ChangeNotifierProvider.value(value: portfolioProvider),
        ChangeNotifierProvider.value(value: hubProvider),
        ChangeNotifierProvider.value(value: supplierProvider),
      ],
      child: KallistoApp(
        laborProvider:     laborProvider,
        projectProvider:   projectProvider,
        portfolioProvider: portfolioProvider,
        hubProvider:       hubProvider,
        supplierProvider:  supplierProvider,
      ),
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const AuthWrapperScreen(),
    ),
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
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>? ?? {};
        return SignupSelectionScreen(signupData: data);
      },
    ),
    GoRoute(
      path: '/firm-basic-details',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>? ?? {};
        return BasicDetailsScreen(signupData: data);
      },
    ),
    GoRoute(
      path: '/individual-basic-details',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>? ?? {};
        return IndividualBasicDetailsScreen(signupData: data);
      },
    ),
    GoRoute(
      path: '/labour-contractor-basic-details',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>? ?? {};
        return LabourContractorBasicDetailsScreen(signupData: data);
      },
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
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/kallisto-hub',
      builder: (context, state) {
        final initialTab = state.uri.queryParameters['tab'];
        return KallistoHubScreen(initialTab: initialTab);
      },
    ),

    GoRoute(
      path: '/admin-hub',
      builder: (context, state) => const AdminKallistoHubScreen(),
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/product-detail',
      builder: (context, state) {
        final product = state.extra as Map<String, String>? ?? {};
        return ProductDetailScreen(product: product);
      },
    ),
    GoRoute(
      path: '/order-placement',
      builder: (context, state) {
        final product = state.extra as Map<String, String>? ?? {};
        return OrderPlacementScreen(product: product);
      },
    ),
    GoRoute(
      path: '/boq-detail',
      builder: (context, state) {
        final boq = state.extra as Map<String, dynamic>? ?? {};
        return BOQDetailScreen(boq: boq);
      },
    ),




    GoRoute(
      path: '/projects',
      builder: (context, state) => const ProjectsScreen(),
    ),
    GoRoute(
      path: '/hands',
      builder: (context, state) => const HandsScreen(),
    ),
    GoRoute(
      path: '/finance',
      builder: (context, state) => const FinanceScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/project-details/:id',
      builder: (context, state) {
        Project? project = state.extra as Project?;
        if (project == null) {
          final id = state.pathParameters['id'];
          if (id != null) {
            final projects = context.read<ProjectProvider>().projects;
            try {
              project = projects.firstWhere((p) => p.id == id);
            } catch (_) {}
          }
        }
        return ProjectDetailsScreen(project: project);
      },
    ),
    GoRoute(
      path: '/project-details',
      builder: (context, state) {
        final project = state.extra as Project?;
        return ProjectDetailsScreen(project: project);
      },
    ),
    GoRoute(
      path: '/create-project',
      builder: (context, state) => const CreateProjectScreen(),
    ),
    GoRoute(
      path: '/edit-project/:id',
      builder: (context, state) {
        final project = state.extra as Project?;
        return EditProjectScreen(project: project);
      },
    ),
    GoRoute(
      path: '/edit-project',
      builder: (context, state) {
        final project = state.extra as Project?;
        return EditProjectScreen(project: project);
      },
    ),
    GoRoute(
      path: '/labors',
      builder: (context, state) => const LaborsScreen(),
    ),
    GoRoute(
      path: '/labor-detail',
      builder: (context, state) {
        final labor = state.extra as Map<String, dynamic>? ?? {};
        return LaborDetailScreen(labor: labor);
      },
    ),
    GoRoute(
      path: '/portfolio',
      builder: (context, state) => const PortfolioScreen(),
    ),
    GoRoute(
      path: '/portfolio-detail',
      builder: (context, state) {
        final project = state.extra as PortfolioProject;
        return PortfolioProjectDetailScreen(project: project);
      },
    ),
    GoRoute(
      path: '/create-portfolio-project',
      builder: (context, state) => const AddPortfolioProjectScreen(),
    ),
    GoRoute(
      path: '/edit-portfolio-project',
      builder: (context, state) {
        final project = state.extra as PortfolioProject;
        return EditPortfolioProjectScreen(project: project);
      },
    ),
  ],
);

class KallistoApp extends StatefulWidget {
  final LaborProvider     laborProvider;
  final ProjectProvider   projectProvider;
  final PortfolioProvider portfolioProvider;
  final HubProvider       hubProvider;
  final SupplierProvider  supplierProvider;

  const KallistoApp({
    super.key,
    required this.laborProvider,
    required this.projectProvider,
    required this.portfolioProvider,
    required this.hubProvider,
    required this.supplierProvider,
  });

  @override
  State<KallistoApp> createState() => _KallistoAppState();
}

class _KallistoAppState extends State<KallistoApp> {
  bool _streamsStarted = false;

  @override
  void initState() {
    super.initState();
    // Listen to Firebase Auth state — start Firestore streams ONLY when
    // a user is authenticated. This prevents permission-denied errors on
    // anonymous/unauthenticated stream opens.
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null && !_streamsStarted) {
        _streamsStarted = true;
        widget.laborProvider.startListening();
        widget.projectProvider.startListening();
        widget.portfolioProvider.startListening();
        widget.hubProvider.startListening();
        widget.supplierProvider.startListening();
      } else if (user == null && _streamsStarted) {
        _streamsStarted = false;
        widget.laborProvider.stopListening();
        widget.projectProvider.stopListening();
        widget.portfolioProvider.stopListening();
        widget.hubProvider.stopListening();
        widget.supplierProvider.stopListening();
      }
    });
  }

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