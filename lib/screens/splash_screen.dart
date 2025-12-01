import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../services/firebase_auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _plateController;
  late AnimationController _barController;
  late Animation<double> _leftPlateAnimation;
  late Animation<double> _rightPlateAnimation;
  late Animation<double> _barScaleAnimation;

  @override
  void initState() {
    super.initState();

    // Plate sliding animation
    _plateController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Bar pulsing animation
    _barController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _leftPlateAnimation = Tween<double>(
      begin: -100.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _plateController,
      curve: Curves.easeOutBack,
    ));

    _rightPlateAnimation = Tween<double>(
      begin: 100.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _plateController,
      curve: Curves.easeOutBack,
    ));

    _barScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _barController,
      curve: Curves.easeInOut,
    ));

    _plateController.forward();

    // Check authentication and navigate
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    final authService = Provider.of<FirebaseAuthService>(context, listen: false);
    final user = authService.currentUser;

    if (user != null) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/onboarding');
    }
  }

  @override
  void dispose() {
    _plateController.dispose();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Barbell animation
            SizedBox(
              height: 100,
              child: AnimatedBuilder(
                animation: Listenable.merge([_plateController, _barController]),
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Bar
                      Transform.scale(
                        scale: _barScaleAnimation.value,
                        child: Container(
                          width: 120,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      // Left plates
                      Transform.translate(
                        offset: Offset(_leftPlateAnimation.value - 60, 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPlate(height: 50, width: 12, color: const Color(0xFF9CA3AF)),
                            const SizedBox(width: 4),
                            _buildPlate(height: 50, width: 12, color: const Color(0xFF9CA3AF)),
                          ],
                        ),
                      ),
                      // Right plates
                      Transform.translate(
                        offset: Offset(_rightPlateAnimation.value + 60, 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPlate(height: 50, width: 12, color: const Color(0xFF9CA3AF)),
                            const SizedBox(width: 4),
                            _buildPlate(height: 50, width: 12, color: const Color(0xFF9CA3AF)),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
            // "Warming up..." text
            const Text(
              'Warming up...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlate({required double height, required double width, required Color color}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
