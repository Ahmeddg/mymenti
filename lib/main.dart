import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/results_service.dart';
import 'controllers/theme_controller.dart';
import 'utils/app_theme.dart';
import 'screens/presenter/create_session_screen.dart';
import 'screens/presenter/edit_slides_screen.dart';
import 'screens/presenter/add_question_screen.dart';
import 'screens/presenter/presenter_dashboard_screen.dart';
import 'screens/presenter/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/audience/join_session_screen.dart';
import 'screens/audience/waiting_room_screen.dart';
import 'screens/audience/slide_viewer_screen.dart';
import 'screens/shared/leaderboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Warning: .env file not found. Ensure it exists if needed.");
  }
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Global States via GetX
  Get.put(AuthService());
  Get.put(FirestoreService());
  Get.put(ResultsService());
  Get.put(ThemeController());
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    
    return Obx(() {
      return GetMaterialApp(
        title: 'MyMenti',
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: themeController.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const AuthWrapper()),
          GetPage(name: '/create-session', page: () => const CreateSessionScreen(), transition: Transition.fadeIn),
          GetPage(
            name: '/edit-slides', 
            page: () => EditSlidesScreen(sessionId: Get.arguments as String),
            transition: Transition.fadeIn
          ),
          GetPage(
            name: '/add-question', 
            page: () {
              final params = Get.arguments as Map<String, dynamic>;
              return AddQuestionScreen(
                sessionId: params['sessionId'] as String,
                slideIndex: params['slideIndex'] as int?,
                slide: params['slide'],
              );
            },
            transition: Transition.fadeIn
          ),
          GetPage(
            name: '/presenter-dashboard', 
            page: () => PresenterDashboardScreen(sessionId: Get.arguments as String),
            transition: Transition.fadeIn
          ),
          GetPage(name: '/join-session', page: () => const JoinSessionScreen(), transition: Transition.fadeIn),
          GetPage(
            name: '/waiting-room', 
            page: () {
              final params = Get.arguments as Map<String, dynamic>;
              return WaitingRoomScreen(
                sessionId: params['sessionId'] as String,
                userName: params['userName'] as String,
              );
            },
            transition: Transition.downToUp
          ),
          GetPage(
            name: '/slide-viewer', 
            page: () {
              final params = Get.arguments as Map<String, dynamic>;
              return SlideViewerScreen(
                sessionId: params['sessionId'] as String,
                userName: params['userName'] as String,
              );
            },
            transition: Transition.downToUp
          ),
          GetPage(
            name: '/leaderboard', 
            page: () => const LeaderboardScreen(),
            transition: Transition.zoom,
          ),
        ],
      );
    });
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: Get.find<AuthService>().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
