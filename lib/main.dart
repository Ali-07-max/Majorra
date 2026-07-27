import 'package:Majorra/forget_password.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:Majorra/providers/wish_list_provider.dart';
import 'package:Majorra/views/cart/cart_view.dart';
import 'package:Majorra/views/home/coustomer_care.dart';
import 'package:Majorra/views/home/wish_list_screen.dart';
import 'package:Majorra/views/order/order_history_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'services/auth_service.dart';
import 'utils/app_theme.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/home/home_view.dart';


void main() async {
    WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate after animation completes
    Future.delayed(const Duration(seconds: 3), () {
      context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
  child: LayoutBuilder(
    builder: (context, constraints) {
      // Get screen dimensions
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie Animation with responsive constraints
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: screenWidth * 0.8,
              maxHeight: screenHeight * 0.6,
            ),
            child: Lottie.asset(
              'assets/animations/splash_animation.json',
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: screenHeight * 0.03),
          // App Logo/Image with responsive sizing
          Image.asset(
            'assets/images/home_logo.png',
            width: screenWidth * 0.4,  // 40% of screen width
            height: screenWidth * 0.2,  // Maintain aspect ratio (2:1)
            fit: BoxFit.contain,
          ),
        ],
      );
    },
  ),
),
    );
  }
}
class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late GoRouter _router;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _setupRouter();
  }

  void _setupRouter() {
    _router = GoRouter(
      initialLocation: '/splash',
      redirect: _handleRedirect,
      routes: [
        // Auth routes
         GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(path: "/orders", builder: (context, state) => OrderHistoryScreen()),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterView(),
        ),
        
        // Main routes
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeView(),
        ),
        GoRoute(
          path: "/support",
          builder: (context, state) => const CustomerSupportScreen(),
        ),
        GoRoute(
          path: "/wishlist",
          builder: (context, state) => const WishlistScreen(),
        ),
        GoRoute( path: "/home", builder: (context, state) => const HomeView()),
        // GoRoute(
        //   path: '/product-details',
        //   builder: (context, state) {
        //     final product = state.extra as Product;
        //     return //ProductDetailsView(product: product);
        //   },
        // ),
        GoRoute(
          path: '/cart',
          builder: (context, state) => const CartScreen(),
        ),
      ],
      errorBuilder: (context, state) => const Scaffold(
        body: Center(
          child: Text('Page not found'),
        ),
      ),
    );
  }

  Future<String?> _handleRedirect(BuildContext context, GoRouterState state) async {
    final isLoggedIn = await _authService.isAuthenticated();
    final isGoingToLogin = state.matchedLocation == '/login';
    final isGoingToRegister = state.matchedLocation == '/register';
      final isSplashScreen = state.matchedLocation == '/splash';
      if (isSplashScreen) return null;
    // If not logged in and not going to login or register pages, redirect to login
    if (!isLoggedIn && !isGoingToLogin && !isGoingToRegister && 
        state.matchedLocation != '/') {
      return '/login';
    }
    
    // If logged in and going to login page, redirect to home
    if (isLoggedIn && (isGoingToLogin || isGoingToRegister)) {
      return '/';
    }
    
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Majorra',
      theme: AppTheme.lightTheme,
      routerDelegate: _router.routerDelegate,
      routeInformationParser: _router.routeInformationParser,
      routeInformationProvider: _router.routeInformationProvider,
      debugShowCheckedModeBanner: false,
    );
  }
}