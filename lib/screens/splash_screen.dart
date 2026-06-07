import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/app_text_styles.dart';
import 'main_screen.dart';

/// Branded splash shown for 2 seconds, then auto-navigates to the home shell.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) AppRoutes.replace(context, const MainScreen());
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
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo: stacked cards + lightning bolt.
            SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.style, size: 80, color: Colors.white),
                  Icon(Icons.bolt, size: 40, color: AppColors.accent),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('FlipIQ',
                style: AppTextStyles.h1(color: Colors.white)
                    .copyWith(fontSize: 36, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Flip. Learn. Conquer.',
                style: AppTextStyles.body(
                    color: Colors.white.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }
}
