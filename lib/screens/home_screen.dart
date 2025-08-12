import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/sound_service.dart';
import 'enhanced_gameplay_screen.dart';

/// Enhanced Home screen with animations and high score display
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _titleAnimationController;
  late AnimationController _buttonAnimationController;
  late AnimationController _floatingBallController;

  late Animation<double> _titleSlideAnimation;
  late Animation<double> _titleFadeAnimation;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _floatingAnimation;

  int _highScore = 0;
  bool _soundEnabled = true;

  final List<FloatingBall> _floatingBalls = [];

  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadGameData();
    _createFloatingBalls();
    _startAnimations();
    _soundService.initialize();
  }

  void _initializeAnimations() {
    _titleAnimationController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);

    _buttonAnimationController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _floatingBallController = AnimationController(duration: const Duration(seconds: 8), vsync: this);

    _titleSlideAnimation = Tween<double>(
      begin: -100,
      end: 0,
    ).animate(CurvedAnimation(parent: _titleAnimationController, curve: Curves.elasticOut));

    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _titleAnimationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    _buttonScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _buttonAnimationController, curve: Curves.bounceOut));

    _floatingAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _floatingBallController, curve: Curves.linear));
  }

  void _startAnimations() {
    _titleAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 600), () {
      _buttonAnimationController.forward();
    });
    _floatingBallController.repeat();
  }

  void _createFloatingBalls() {
    for (int i = 0; i < 5; i++) {
      _floatingBalls.add(
        FloatingBall(
          color: _getBallColors()[i % _getBallColors().length],
          startX: (i * 80.0) + 20,
          startY: 200.0 + (i * 50),
          endX: (i * 60.0) + 100,
          endY: 600.0 - (i * 30),
        ),
      );
    }
  }

  List<Color> _getBallColors() {
    return [
      Colors.red.withOpacity(0.3),
      Colors.blue.withOpacity(0.3),
      Colors.green.withOpacity(0.3),
      Colors.orange.withOpacity(0.3),
      Colors.purple.withOpacity(0.3),
    ];
  }

  Future<void> _loadGameData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _highScore = prefs.getInt('high_score') ?? 0;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    });
  }

  Future<void> _toggleSound() async {
    await _soundService.toggleSound();
    setState(() {
      _soundEnabled = _soundService.soundEnabled;
    });

    // Play confirmation sound
    if (_soundEnabled) {
      _soundService.playTapSound();
    }
  }

  @override
  void dispose() {
    _titleAnimationController.dispose();
    _buttonAnimationController.dispose();
    _floatingBallController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea), // Purple-blue
              Color(0xFF764ba2), // Purple
              Color(0xFF667eea), // Purple-blue
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Floating background balls
            AnimatedBuilder(
              animation: _floatingAnimation,
              builder: (context, child) {
                return Stack(
                  children: _floatingBalls.map((ball) {
                    final progress = _floatingAnimation.value;
                    final x = ball.startX + (ball.endX - ball.startX) * progress;
                    final y = ball.startY + (ball.endY - ball.startY) * progress;

                    return Positioned(
                      left: x,
                      top: y,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ball.color,
                          boxShadow: [BoxShadow(color: ball.color.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    // Top bar with settings
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // High Score
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                '$_highScore',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
                          ),
                        ),

                        // Sound toggle
                        GestureDetector(
                          onTap: _toggleSound,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Icon(_soundEnabled ? Icons.volume_up : Icons.volume_off, color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    ),

                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Animated Game Title
                          AnimatedBuilder(
                            animation: _titleAnimationController,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, _titleSlideAnimation.value),
                                child: FadeTransition(
                                  opacity: _titleFadeAnimation,
                                  child: Column(
                                    children: [
                                      // Glowing ball icon
                                      Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(colors: [Colors.white.withOpacity(0.3), Colors.transparent]),
                                          boxShadow: [
                                            BoxShadow(color: Colors.white.withOpacity(0.3), blurRadius: 30, spreadRadius: 10),
                                          ],
                                        ),
                                        child: const Icon(Icons.sports_volleyball, size: 80, color: Colors.white),
                                      ),

                                      const SizedBox(height: 30),

                                      // Game title with glow effect
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(15),
                                          boxShadow: [
                                            BoxShadow(color: Colors.white.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
                                          ],
                                        ),
                                        child: const Text(
                                          'TAP THE BALL',
                                          style: TextStyle(
                                            fontSize: 40,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            letterSpacing: 3,
                                            shadows: [Shadow(blurRadius: 10.0, color: Colors.white, offset: Offset(0, 0))],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 50),

                          // Enhanced Game Instructions
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.white.withOpacity(0.15), Colors.white.withOpacity(0.05)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, spreadRadius: 2)],
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  '🎯 HOW TO PLAY',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                const SizedBox(height: 15),
                                _buildInstructionRow('⚡', 'Tap balls within 1.5 seconds'),
                                const SizedBox(height: 8),
                                _buildInstructionRow('🏆', 'Each tap increases your score'),
                                const SizedBox(height: 8),
                                _buildInstructionRow('❤️', 'You start with 3 lives'),
                                const SizedBox(height: 8),
                                _buildInstructionRow('💀', 'Missing a ball costs 1 life'),
                              ],
                            ),
                          ),

                          const SizedBox(height: 60),

                          // Animated Start Button
                          AnimatedBuilder(
                            animation: _buttonScaleAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _buttonScaleAnimation.value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(color: Colors.orange.withOpacity(0.6), blurRadius: 20, spreadRadius: 2),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          pageBuilder: (context, animation, secondaryAnimation) =>
                                              GameplayScreen(soundEnabled: _soundEnabled),
                                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                            return FadeTransition(
                                              opacity: animation,
                                              child: ScaleTransition(scale: animation, child: child),
                                            );
                                          },
                                          transitionDuration: const Duration(milliseconds: 500),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                      elevation: 0,
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.play_arrow, size: 28),
                                        SizedBox(width: 10),
                                        Text(
                                          'START GAME',
                                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionRow(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.3)),
        ),
      ],
    );
  }
}

class FloatingBall {
  final Color color;
  final double startX;
  final double startY;
  final double endX;
  final double endY;

  FloatingBall({required this.color, required this.startX, required this.startY, required this.endX, required this.endY});
}
