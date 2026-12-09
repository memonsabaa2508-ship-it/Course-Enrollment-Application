import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // =====================================================
  // COLORS
  // =====================================================

  static const Color backgroundColor = Color(0xFFF3EBDD);
  static const Color primaryColor = Color(0xFFA67C52);
  static const Color darkColor = Color(0xFF5C4632);
  static const Color accentColor = Color(0xFFC19A6B);

  @override
  void initState() {
    super.initState();

    // =====================================================
    // ANIMATION
    // =====================================================

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();

    // =====================================================
    // OPEN LOGIN AFTER 3 SECONDS
    // =====================================================

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // =====================================================
    // SCREEN SIZE
    // =====================================================

    final Size screenSize = MediaQuery.of(context).size;

    // =====================================================
    // RESPONSIVE LOGO SIZE
    // =====================================================

    final double logoSize =
    (screenSize.width * 0.38).clamp(120.0, 170.0);

    return Scaffold(
      backgroundColor: backgroundColor,

      body: SizedBox(
        width: double.infinity,
        height: double.infinity,

        child: Stack(
          children: [

            // =================================================
            // FULL SCREEN BACKGROUND IMAGE
            // =================================================

            Positioned.fill(
              child: Image.asset(
                'assets/images/ssbg.png',

                // IMPORTANT:
                // Full image will cover complete screen
                width: double.infinity,
                height: double.infinity,

                // Do not keep the original small size
                fit: BoxFit.fill,

                alignment: Alignment.center,

                filterQuality: FilterQuality.high,

                // If image is not found
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: backgroundColor,
                  );
                },
              ),
            ),

            // =================================================
            // LIGHT OVERLAY
            // =================================================

            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.12),
              ),
            ),

            // =================================================
            // MAIN CONTENT
            // =================================================

            SafeArea(
              child: Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,

                  child: ScaleTransition(
                    scale: _scaleAnimation,

                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          // ===================================
                          // LOGO
                          // ===================================

                          SizedBox(
                            width: logoSize,
                            height: logoSize,

                            child: Image.asset(
                              'assets/images/logo.png',

                              fit: BoxFit.contain,

                              errorBuilder:
                                  (context, error, stackTrace) {
                                return Icon(
                                  Icons.school_rounded,
                                  color: primaryColor,
                                  size: logoSize * 0.65,
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ===================================
                          // APP NAME
                          // ===================================

                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                            ),

                            child: Text(
                              'COURSE ENROLLMENT',

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: darkColor,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ===================================
                          // ACCENT LINE
                          // ===================================

                          Container(
                            width: 55,
                            height: 3,

                            decoration: BoxDecoration(
                              color: accentColor,
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // ===================================
                          // TAGLINE
                          // ===================================

                          const Text(
                            'Learn • Enroll • Grow',

                            textAlign: TextAlign.center,

                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.5,
                            ),
                          ),

                          const SizedBox(height: 35),

                          // ===================================
                          // LOADING
                          // ===================================

                          const SizedBox(
                            width: 25,
                            height: 25,

                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: primaryColor,
                            ),
                          ),

                          const SizedBox(height: 15),

                          // ===================================
                          // LOADING TEXT
                          // ===================================

                          const Text(
                            'Loading...',

                            style: TextStyle(
                              color: darkColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}