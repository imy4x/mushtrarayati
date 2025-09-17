import 'package:flutter/material.dart';
import 'dart:async';
import 'home_page.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;

  final Duration _entryDuration = const Duration(seconds: 1);
  final Duration _exitDuration = const Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: _entryDuration,
      vsync: this,
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      }
    });

    final Duration delayBeforeExitAnimation = const Duration(seconds: 5) - _entryDuration - _exitDuration;

    Future.delayed(delayBeforeExitAnimation, () {
      _controller.duration = _exitDuration;
      _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isPortrait = screenSize.height > screenSize.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE0F7FA),
              Color(0xFFF1F8E9),
              Color(0xFFFFFDE7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isPortrait ? screenSize.width * 0.05 : screenSize.height * 0.05,
              vertical: isPortrait ? screenSize.height * 0.05 : screenSize.width * 0.05,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _opacityAnimation,
                    child: Image.asset(
                      'assets/images/icon.png',
                      width: isPortrait ? screenSize.width * 0.6 : screenSize.height * 0.6,
                      height: isPortrait ? screenSize.width * 0.6 : screenSize.height * 0.6,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                // SizedBox(height: isPortrait ? screenSize.height * 0.01 : screenSize.width * 0.01),
                // ScaleTransition(
                //   scale: _scaleAnimation,
                //   child: FadeTransition(
                //     opacity: _opacityAnimation,
                //     child: Text(
                //       'مُشترياتي', // تم تغيير اسم التطبيق
                //       style: GoogleFonts.marhey(
                //         fontSize: isPortrait ? screenSize.width * 0.12 : screenSize.height * 0.12,
                //         fontWeight: FontWeight.w700,
                //         color: const Color(0xFF00695C),
                //         shadows: [
                //           Shadow(
                //             blurRadius: 7.0,
                //             color: Colors.black.withOpacity(0.2),
                //             offset: const Offset(2.0, 2.0),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),
                // ),
                // SizedBox(height: isPortrait ? screenSize.height * 0.02 : screenSize.width * 0.02),
                // ScaleTransition(
                //   scale: _scaleAnimation,
                //   child: FadeTransition(
                //     opacity: _opacityAnimation,
                //     child: Text(
                //       'لتنظيم طلعات التسوق الخاصة بك', // تم تغيير الشعار
                //       style: TextStyle(
                //         fontSize: isPortrait ? screenSize.width * 0.05 : screenSize.height * 0.05,
                //         color: Colors.grey[700],
                //         shadows: [
                //           Shadow(
                //             blurRadius: 4.0,
                //             color: Colors.black.withOpacity(0.15),
                //             offset: const Offset(1.0, 1.0),
                //           ),
                //         ],
                //       ),
                //       textAlign: TextAlign.center,
                //     ),
                //   ),
                // ),
              
              ],
            ),
          ),
        ),
      ),
    );
  }
}
