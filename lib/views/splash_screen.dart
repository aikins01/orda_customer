import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:orda_customer/commands/base_command.dart';
import 'package:orda_customer/utils/constants.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _wipeController;
  late Animation<double> _wipeAnimation;
  late AnimationController _logoController;
  late Animation<double> _logoOpacity;
  late Animation<Offset> _logoSlide;
  late AnimationController _taglineController;
  late Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initialize();
  }

  void _setupAnimations() {
    _wipeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _wipeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _wipeController,
      curve: Curves.easeInOut,
    ));

    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _logoOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    ));

    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.08),
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
    ));

    _taglineController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _taglineOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeIn,
    ));

    _wipeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _logoController.forward();
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      _taglineController.forward();
    });
  }

  Future<void> _initialize() async {
    await Future.delayed(const Duration(seconds: 2));

    final baseCommand = ref.read(baseCommandProvider);
    await baseCommand.initializeApp();
  }

  @override
  void dispose() {
    _wipeController.dispose();
    _logoController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_logoOpacity, _logoSlide]),
              builder: (context, child) {
                return SlideTransition(
                  position: _logoSlide,
                  child: Opacity(
                    opacity: _logoOpacity.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/images/orda-logo.svg',
                          width: 180,
                          height: 180,
                        ),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: _taglineOpacity,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _taglineOpacity.value,
                              child: Column(
                                children: [
                                  Text(
                                    'Your Order,',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: ordaPrimary,
                                      letterSpacing: 1.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    'Your Ride,',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: ordaPrimary,
                                      letterSpacing: 1.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    'Your Town.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: ordaAccent,
                                      letterSpacing: 1.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          AnimatedBuilder(
            animation: _wipeAnimation,
            builder: (context, child) {
              return ClipPath(
                clipper: HorizontalWipeClipper(_wipeAnimation.value),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: ordaPrimary,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_logoOpacity, _logoSlide]),
                      builder: (context, child) {
                        return SlideTransition(
                          position: _logoSlide,
                          child: Opacity(
                            opacity: _logoOpacity.value,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/images/orda-logo.svg',
                                  width: 180,
                                  height: 180,
                                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                                ),
                                const SizedBox(height: 8),
                                AnimatedBuilder(
                                  animation: _taglineOpacity,
                                  builder: (context, child) {
                                    return Opacity(
                                      opacity: _taglineOpacity.value,
                                      child: Column(
                                        children: [
                                          Text(
                                            'Your Order,',
                                            style: GoogleFonts.poppins(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              letterSpacing: 1.2,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Text(
                                            'Your Ride,',
                                            style: GoogleFonts.poppins(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              letterSpacing: 1.2,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Text(
                                            'Your Town.',
                                            style: GoogleFonts.poppins(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                              color: ordaAccent,
                                              letterSpacing: 1.2,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class HorizontalWipeClipper extends CustomClipper<Path> {
  final double animationValue;

  HorizontalWipeClipper(this.animationValue);

  @override
  Path getClip(Size size) {
    final path = Path();
    final wipeWidth = size.width * animationValue;
    
    path.addRect(Rect.fromLTWH(0, 0, wipeWidth, size.height));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return oldClipper != this;
  }
}