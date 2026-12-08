
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AIGCareApp());
}

class AIGCareApp extends StatelessWidget {
  const AIGCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIG CARE',
      debugShowCheckedModeBanner: false,

      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('en', 'US'),
      ],

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF168BC5),
        ),
      ),

      home: const SplashScreen(),
    );
  }
}

// ================= SPLASH SCREEN =================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // ORIGINAL AIG CARE LOGO

                Image.asset(
                  'assets/aig_care_logo.webp',
                  width: 280,
                  height: 280,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 5),

                // TAGLINE

                const Text(
                  "India's First Doorstep\n"
                  "Technician Service",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF168BC5),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 60),

                // POWERED BY

                const Text(
                  'Powered by',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 8),

                // COMPANY NAME

                const Text(
                  'AIG TECHNOLOGY',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF07162C),
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
