import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_form_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  
  // Initialize localization
  await EasyLocalization.ensureInitialized();
  
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('hi')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => UserService()),
      ],
      child: MaterialApp(
        title: 'QuickCheck',
        debugShowCheckedModeBanner: false,
        debugShowMaterialGrid: false,
        showPerformanceOverlay: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          textTheme: GoogleFonts.interTextTheme(),
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/home': (context) => const HomeScreen(),
          '/profile-form': (context) => const ProfileFormScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  String? _lastCheckedUserId;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        return Consumer<UserService>(
          builder: (context, userService, _) {
            // Show loading only during initial auth check
            if (authService.isInitializing) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            
            final user = authService.currentUser;
            
            if (user != null) {
              // Check if user changed or we haven't checked this user yet
              final needsCheck = _lastCheckedUserId != user.uid;
              
              if (needsCheck) {
                _checkUserProfile(user, userService);
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              
              // Show loading while fetching user data
              if (userService.isLoading) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              
              // Check profile completion - if profileCompleted is false, show form
              final profileCompleted = userService.userData?['profileCompleted'] ?? false;
              final isComplete = userService.isProfileComplete;
              
              debugPrint('Profile check - profileCompleted: $profileCompleted, isComplete: $isComplete');
              
              // If user data is null (user doesn't exist in backend or fetch failed),
              // or profile is not complete, show profile form
              if (userService.userData == null || !isComplete || profileCompleted == false) {
                debugPrint('Showing profile form. userData null: ${userService.userData == null}, isComplete: $isComplete, profileCompleted: $profileCompleted');
                return const ProfileFormScreen();
              }
              
              // Profile is complete, show home
              debugPrint('Profile complete. Showing home.');
              return const HomeScreen();
            }
            
            // User logged out, reset check
            _lastCheckedUserId = null;
            return const LoginScreen();
          },
        );
      },
    );
  }

  Future<void> _checkUserProfile(user, UserService userService) async {
    if (_lastCheckedUserId == user.uid) return;
    
    debugPrint('Checking user profile for: ${user.email}');
    
    try {
      final success = await userService.fetchUser(
        email: user.email,
        firebaseUid: user.uid,
      );
      
      debugPrint('User profile fetch result: $success');
      debugPrint('User data: ${userService.userData}');
      
      if (!success && userService.userData == null) {
        // User doesn't exist in backend, create them
        debugPrint('User not found in backend, creating...');
        await ApiService.createOrGetUser(
          email: user.email!,
          firebaseUid: user.uid,
        );
        // Fetch again after creation
        await userService.fetchUser(
          email: user.email,
          firebaseUid: user.uid,
        );
      }
      
      debugPrint('Final profile check - profileCompleted: ${userService.userData?['profileCompleted']}, isComplete: ${userService.isProfileComplete}');
    } catch (e) {
      debugPrint('Error checking user profile: $e');
    } finally {
      if (mounted) {
        setState(() {
          _lastCheckedUserId = user.uid;
        });
      }
    }
  }
}

