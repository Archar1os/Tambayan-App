// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import 'guest_welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  static const _pages = [
    _OPage(
      emoji: '🔍',
      title: 'Discover Your Perfect',
      highlight: 'Study Spot',
      body:
          'Stop wasting time searching. Find cafés, libraries, and quiet spaces near HAU that match exactly what you need.',
      bgColor: Color(0xFF1E3A8A),
    ),
    _OPage(
      emoji: '✨',
      title: 'Filter by What Matters',
      highlight: 'to You',
      body:
          'WiFi speed, power outlets, noise level, and AC — customize your search and find your perfect spot in seconds.',
      bgColor: Color(0xFF1D4ED8),
    ),
    _OPage(
      emoji: '📍',
      title: 'Your Next Tambayan,',
      highlight: 'One Tap Away',
      body:
          'Real reviews from HAU students. Know exactly what to expect before you even leave your classroom.',
      bgColor: Color(0xFF2563EB),
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    await AuthService().initSession();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const GuestWelcomeScreen()),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Page content
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: _pages.length,
            itemBuilder: (_, i) => _OnboardPage(data: _pages[i]),
          ),

          // Skip button
          if (_page < _pages.length - 1)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 20,
              child: SafeArea(
                child: TextButton(
                  onPressed: _finish,
                  child: Text('Skip',
                      style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                ),
              ),
            ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                  left: 28,
                  right: 28,
                  bottom: MediaQuery.of(context).padding.bottom + 28,
                  top: 24),
              child: Column(
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: _page == i ? 20 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _page == i
                              ? Colors.white
                              : Colors.white.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        textStyle: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      onPressed: () {
                        if (_page < _pages.length - 1) {
                          _ctrl.nextPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut);
                        } else {
                          _finish();
                        }
                      },
                      child: Text(
                          _page < _pages.length - 1 ? 'Next' : 'Get Started'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OPage {
  final String emoji;
  final String title;
  final String highlight;
  final String body;
  final Color bgColor;
  const _OPage(
      {required this.emoji,
      required this.title,
      required this.highlight,
      required this.body,
      required this.bgColor});
}

class _OnboardPage extends StatelessWidget {
  final _OPage data;
  const _OnboardPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [data.bgColor, data.bgColor.withBlue(220)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 60, 28, 180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.emoji, style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 28),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${data.title} ',
                      style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25),
                    ),
                    TextSpan(
                      text: data.highlight,
                      style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          height: 1.25),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(data.body,
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.82),
                      height: 1.6)),
            ],
          ),
        ),
      ),
    );
  }
}
