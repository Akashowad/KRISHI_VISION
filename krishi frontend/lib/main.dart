import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';

// Firebase options
import 'firebase_options.dart';

// Providers
import 'providers/app_language.dart';
import 'providers/auth_provider.dart';

// Screens
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/crops/select_crops_screen.dart';
import 'screens/tools/tools_screen.dart';
import 'screens/menu/menu_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/language/select_language_screen.dart';

// Core
import 'core/routes.dart';

// ✅ auth guard
import 'screens/auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppLanguage()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const KrishiVision(),
    ),
  );
}

////////////////////////////////////////////////////////////
/// ROOT APP WIDGET
////////////////////////////////////////////////////////////

class KrishiVision extends StatelessWidget {
  const KrishiVision({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Krishi Vision',
      debugShowCheckedModeBanner: false,
      locale: context.watch<AppLanguage>().locale,

      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('mr'),
        Locale('te'),
        Locale('ta'),
        Locale('bn'),
      ],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F8F5F),
          primary: const Color(0xFF1F8F5F),
          secondary: const Color(0xFFE8A321),
          surface: Colors.white,
        ),
        primaryColor: const Color(0xFF1F8F5F),
        scaffoldBackgroundColor: const Color(0xFFF5F8F1),
        fontFamily: 'Poppins',
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFFF5F8F1),
          foregroundColor: Color(0xFF12261D),
          titleTextStyle: TextStyle(
            color: Color(0xFF12261D),
            fontFamily: 'Poppins',
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        useMaterial3: true,
      ),

      onGenerateRoute: AppRoutes.generateRoute,

      routes: {
        AppRoutes.dashboard: (context) => const MainHome(),
        AppRoutes.tools: (context) => const ToolsScreen(),
        AppRoutes.menu: (context) => const MenuScreen(),
        AppRoutes.settings: (context) => const SettingsScreen(),
        AppRoutes.language: (context) => const SelectLanguageScreen(),
      },

      // ✅ FINAL AUTO LOGIN SYSTEM (NO CONSUMER NEEDED)
      home: const AuthGate(),
    );
  }
}

////////////////////////////////////////////////////////////
/// MAIN HOME (BOTTOM NAV)
////////////////////////////////////////////////////////////

class MainHome extends StatefulWidget {
  const MainHome({super.key});

  @override
  State<MainHome> createState() => _MainHomeState();
}

class _MainHomeState extends State<MainHome> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardScreen(),
    SelectCropsScreen(),
    ToolsScreen(),
    MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF1F8F5F),
        unselectedItemColor: const Color(0xFF8B9A91),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        showUnselectedLabels: true,
        elevation: 16,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.grass_rounded), label: "Crops"),
          BottomNavigationBarItem(icon: Icon(Icons.tune_rounded), label: "Tools"),
          BottomNavigationBarItem(icon: Icon(Icons.menu_rounded), label: "Menu"),
        ],
      ),
    );
  }
}
