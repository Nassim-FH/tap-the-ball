import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'enhanced_gameplay_screen.dart';
import 'home_screen.dart';

/// Enhanced Game Over screen with detailed statistics and achievements
class GameOverScreen extends StatefulWidget {
  final int finalScore;
  final int maxCombo;
  final int ballsHit;
  final int extraLivesCollected;

  const GameOverScreen({super.key, required this.finalScore, this.maxCombo = 0, this.ballsHit = 0, this.extraLivesCollected = 0});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _statsAnimationController;
  late AnimationController _achievementController;

  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _statsSlideAnimation;

  final List<Achievement> _achievements = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _calculateAchievements();
    _startAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    _statsAnimationController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);

    _achievementController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _slideAnimation = Tween<double>(begin: -50, end: 0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.bounceOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.elasticOut),
      ),
    );

    _statsSlideAnimation = Tween<double>(
      begin: 100,
      end: 0,
    ).animate(CurvedAnimation(parent: _statsAnimationController, curve: Curves.elasticOut));
  }

  void _startAnimations() {
    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 800), () {
      _statsAnimationController.forward();
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      _achievementController.forward();
    });
  }

  void _calculateAchievements() {
    if (widget.finalScore >= 50) {
      _achievements.add(Achievement("🏆 LEGEND", "Score 50+ points", const Color(0xFFFFD700)));
    }
    if (widget.finalScore >= 25) {
      _achievements.add(Achievement("🌟 MASTER", "Score 25+ points", Colors.orange));
    }
    if (widget.maxCombo >= 10) {
      _achievements.add(Achievement("🔥 COMBO MASTER", "10+ combo streak", Colors.red));
    }
    if (widget.maxCombo >= 20) {
      _achievements.add(Achievement("⚡ LIGHTNING", "20+ combo streak", Colors.yellow));
    }
    if (widget.ballsHit >= 50) {
      _achievements.add(Achievement("🎯 SHARPSHOOTER", "Hit 50+ balls", Colors.green));
    }
    if (widget.extraLivesCollected >= 3) {
      _achievements.add(Achievement("💖 LIFE SAVER", "Collect 3+ extra lives", Colors.pink));
    }
    if (widget.finalScore > 0 && widget.ballsHit > 0) {
      double accuracy = (widget.ballsHit / (widget.ballsHit + (3 - widget.extraLivesCollected))) * 100;
      if (accuracy >= 90) {
        _achievements.add(Achievement("🎪 PERFECT AIM", "90%+ accuracy", Colors.purple));
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _statsAnimationController.dispose();
    _achievementController.dispose();
    super.dispose();
  }

  String _getPerformanceMessage() {
    if (widget.finalScore >= 100) {
      return "🚀 ABSOLUTELY LEGENDARY! 🚀";
    } else if (widget.finalScore >= 50) {
      return "🏆 INCREDIBLE MASTER! 🏆";
    } else if (widget.finalScore >= 30) {
      return "🌟 AMAZING SKILL! 🌟";
    } else if (widget.finalScore >= 20) {
      return "💫 EXCELLENT WORK! 💫";
    } else if (widget.finalScore >= 10) {
      return "👏 GREAT JOB! 👏";
    } else if (widget.finalScore >= 5) {
      return "👍 GOOD EFFORT! 👍";
    } else {
      return "💪 KEEP PRACTICING! 💪";
    }
  }

  Color _getPerformanceColor() {
    if (widget.finalScore >= 50) {
      return const Color(0xFFFFD700); // Gold
    } else if (widget.finalScore >= 30) {
      return Colors.orange;
    } else if (widget.finalScore >= 20) {
      return Colors.green;
    } else if (widget.finalScore >= 10) {
      return Colors.blue;
    } else {
      return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF374151), Color(0xFF4B5563)],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Column(
                  children: [
                    const SizedBox(height: 40),

                    // Game Over Title
                    Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Colors.red, Colors.orange]),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.4), blurRadius: 20, spreadRadius: 5)],
                          ),
                          child: const Text(
                            'GAME OVER',
                            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 3),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Performance Message
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        _getPerformanceMessage(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _getPerformanceColor(),
                          letterSpacing: 1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Enhanced Score Display
                    Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [_getPerformanceColor().withOpacity(0.8), _getPerformanceColor().withOpacity(0.4)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: _getPerformanceColor().withOpacity(0.4), blurRadius: 25, spreadRadius: 5)],
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.emoji_events, size: 50, color: Colors.white),
                            const SizedBox(height: 10),
                            const Text(
                              'FINAL SCORE',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${widget.finalScore}',
                              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Enhanced Statistics
                    AnimatedBuilder(
                      animation: _statsAnimationController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _statsSlideAnimation.value),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, spreadRadius: 2)],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '📊 GAME STATISTICS',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                const SizedBox(height: 15),
                                _buildStatRow('🎯 Balls Hit:', '${widget.ballsHit}'),
                                _buildStatRow('🔥 Max Combo:', '${widget.maxCombo}'),
                                _buildStatRow('💖 Extra Lives:', '${widget.extraLivesCollected}'),
                                if (widget.ballsHit > 0)
                                  _buildStatRow(
                                    '🎪 Accuracy:',
                                    '${((widget.ballsHit / (widget.ballsHit + (3 - widget.extraLivesCollected))) * 100).toStringAsFixed(1)}%',
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Achievements Section
                    if (_achievements.isNotEmpty)
                      AnimatedBuilder(
                        animation: _achievementController,
                        builder: (context, child) {
                          return FadeTransition(
                            opacity: _achievementController,
                            child: Column(
                              children: [
                                const Text(
                                  '🏅 ACHIEVEMENTS UNLOCKED',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: _achievements.map((achievement) => _buildAchievementBadge(achievement)).toList(),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 20),

                    // Action Buttons
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          // Play Again Button
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                Navigator.pushReplacement(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, _) => const GameplayScreen(),
                                    transitionsBuilder: (context, animation, _, child) {
                                      return ScaleTransition(scale: animation, child: child);
                                    },
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                elevation: 0,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.replay, size: 24),
                                  SizedBox(width: 10),
                                  Text(
                                    'PLAY AGAIN',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Home Button
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            child: OutlinedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, _) => const HomeScreen(),
                                    transitionsBuilder: (context, animation, _, child) {
                                      return FadeTransition(opacity: animation, child: child);
                                    },
                                  ),
                                  (route) => false,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white, width: 2),
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.home, size: 24),
                                  SizedBox(width: 10),
                                  Text('HOME', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(Achievement achievement) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: achievement.color.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: achievement.color, width: 2),
        boxShadow: [BoxShadow(color: achievement.color.withOpacity(0.3), blurRadius: 8, spreadRadius: 1)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            achievement.title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            achievement.description,
            style: const TextStyle(fontSize: 10, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class Achievement {
  final String title;
  final String description;
  final Color color;

  Achievement(this.title, this.description, this.color);
}
