import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/machine_provider.dart';
import 'providers/prediction_provider.dart';
import 'screens/splash_screen.dart';
import 'config/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.resolveBaseUrl();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MachineProvider()),
        ChangeNotifierProvider(create: (_) => PredictionProvider()),
      ],
      child: MaterialApp(
        title: 'Predictive Maintenance',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark, // Defaulting to dark mode for the premium look
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          primaryColor: const Color(0xFF6A11CB),
          scaffoldBackgroundColor: const Color(0xFFEFF6FF),
          cardColor: Colors.white,
          textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme),
          colorScheme: ColorScheme.light(
            primary: const Color(0xFF6A11CB),
            secondary: const Color(0xFF2575FC),
            background: const Color(0xFFEFF6FF),
            surface: Colors.white,
            error: Colors.redAccent,
          ),
          appBarTheme: AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.transparent,
            titleTextStyle: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            iconTheme: const IconThemeData(color: Colors.black87),
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF6A11CB),
          scaffoldBackgroundColor: const Color(0xFF0F0C20),
          cardColor: const Color(0xFF1E1E2E),
          textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFF6A11CB),
            secondary: const Color(0xFF2575FC),
            background: const Color(0xFF0F0C20),
            surface: const Color(0xFF1E1E2E),
            error: Colors.redAccent,
          ),
          appBarTheme: AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.transparent,
            titleTextStyle: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            iconTheme: const IconThemeData(color: Colors.white),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
