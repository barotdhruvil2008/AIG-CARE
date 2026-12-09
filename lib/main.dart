
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'screens/home_screen.dart';
import 'screens/customer_features.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await CareData.load(); } catch (_) { /* Local storage unavailable. */ }
  runApp(const AIGCareApp());
}

// ================= MAIN APPLICATION =================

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
  Timer? splashTimer;

  static const Color brandBlue = Color(0xFF168FC5);

  // ================= INITIALIZATION =================

  @override
  void initState() {
    super.initState();

    splashTimer = Timer(
      const Duration(seconds: 3),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,

          PageRouteBuilder(
            transitionDuration: const Duration(
              milliseconds: 500,
            ),

            pageBuilder: (
              context,
              animation,
              secondaryAnimation,
            ) {
              return const HomeScreen();
            },

            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    splashTimer?.cancel();
    super.dispose();
  }

  // ================= SPLASH DESIGN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),

                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),

                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      crossAxisAlignment:
                          CrossAxisAlignment.center,

                      children: [

                        // ================= AIG CARE LOGO =================

                        Image.asset(
                          'assets/aig_care_logo.webp',

                          width: 280,
                          height: 280,

                          fit: BoxFit.contain,
                        ),

                        const SizedBox(height: 12),

                        // ================= TAGLINE =================

                        const Text(
                          "India's First Doorstep\n"
                          "Technician Service",

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: brandBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                            letterSpacing: 0.3,
                          ),
                        ),

                        const SizedBox(height: 60),

                        // ================= POWERED BY =================

                        const Text(
                          'Powered by',

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.black54,
                            letterSpacing: 0.5,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // ================= COMPANY NAME =================

                        const Text(
                          'AIG TECHNOLOGY',

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: brandBlue,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),

                        const SizedBox(height: 35),

                        // ================= ANIMATED LOADER =================

                        const SizedBox(
                          width: 38,
                          height: 38,

                          child: CircularProgressIndicator(
                            strokeWidth: 3.5,

                            backgroundColor: Color(
                              0xFFF0F5F8,
                            ),

                            valueColor:
                                AlwaysStoppedAnimation<Color>(
                              Color(0xFF80BED6),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
