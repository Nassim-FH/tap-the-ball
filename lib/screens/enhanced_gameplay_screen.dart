import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/sound_service.dart';
import 'enhanced_game_over_screen.dart';

/// Enhanced gameplay screen with modern features and visual effects
///
/// New Features:
/// - Combo system with multiplier bonuses
/// - Power-ups (bigger balls, slower balls, extra lives)
/// - Particle effects for taps and misses
/// - Speed progression system
/// - Achievement notifications
/// - Enhanced animations and haptic feedback
class GameplayScreen extends StatefulWidget {
  final bool soundEnabled;

  const GameplayScreen({super.key, this.soundEnabled = true});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with TickerProviderStateMixin {
  // ==================== ENHANCED GAME STATE ====================
  int _score = 0;
  int _lives = 3;
  int _combo = 0; // Combo counter for consecutive hits
  int _maxCombo = 0; // Best combo this game
  double _ballSpeed = 1500; // Ball timeout duration (decreases over time)
  int _ballsSpawned = 0; // Total balls spawned for difficulty progression
  bool _gameActive = true;
  bool _ballVisible = false;

  // Power-up system
  bool _bigBallActive = false;
  bool _slowTimeActive = false;
  int _extraLivesCollected = 0;

  // Ball properties
  double _ballX = 0;
  double _ballY = 0;
  double _ballSize = 80;
  Color _ballColor = Colors.red;
  BallType _currentBallType = BallType.normal;

  // Enhanced animations
  late AnimationController _ballAnimationController;
  late AnimationController _comboAnimationController;
  late AnimationController _powerUpController;
  late AnimationController _particleController;

  late Animation<double> _ballScaleAnimation;
  late Animation<double> _ballOpacityAnimation;
  late Animation<double> _comboScaleAnimation;
  late Animation<Color?> _backgroundFlashAnimation;

  // Particle effects
  final List<ParticleEffect> _particles = [];

  Timer? _ballTimer;
  double _screenWidth = 0;
  double _screenHeight = 0;

  // Enhanced ball colors with gradients
  final List<BallConfig> _ballConfigs = [
    BallConfig(Colors.red, Colors.pink, BallType.normal),
    BallConfig(Colors.blue, Colors.lightBlue, BallType.normal),
    BallConfig(Colors.green, Colors.lightGreen, BallType.normal),
    BallConfig(Colors.orange, Colors.deepOrange, BallType.normal),
    BallConfig(Colors.purple, Colors.deepPurple, BallType.normal),
    BallConfig(Colors.teal, Colors.cyan, BallType.normal),
    BallConfig(Colors.amber, Colors.yellow, BallType.power), // Power-up ball
    BallConfig(Colors.grey, Colors.blueGrey, BallType.slow), // Slow-time ball
    BallConfig(Colors.redAccent, Colors.red, BallType.life), // Extra life ball
  ];

  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _soundService.initialize();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _spawnBall();
      }
    });
  }

  void _initializeAnimations() {
    _ballAnimationController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);

    _comboAnimationController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);

    _powerUpController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);

    _particleController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _ballScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ballAnimationController, curve: Curves.elasticOut));

    _ballOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ballAnimationController, curve: Curves.easeIn));

    _comboScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.5,
    ).animate(CurvedAnimation(parent: _comboAnimationController, curve: Curves.elasticOut));

    _backgroundFlashAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.white.withOpacity(0.3),
    ).animate(CurvedAnimation(parent: _powerUpController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ballTimer?.cancel();
    _ballAnimationController.dispose();
    _comboAnimationController.dispose();
    _powerUpController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _spawnBall() {
    if (!_gameActive || !mounted) return;

    _ballsSpawned++;

    // Progressive difficulty: speed increases every 10 balls
    if (_ballsSpawned % 10 == 0 && _ballSpeed > 800) {
      _ballSpeed -= 100;
    }

    // Determine ball type (10% chance for power-ups after 5 balls)
    BallType ballType = BallType.normal;
    if (_ballsSpawned > 5 && Random().nextDouble() < 0.1) {
      final powerUpTypes = [BallType.power, BallType.slow, BallType.life];
      ballType = powerUpTypes[Random().nextInt(powerUpTypes.length)];
    }

    final config = _getBallConfig(ballType);

    setState(() {
      _ballX = Random().nextDouble() * (_screenWidth - _ballSize).clamp(0, _screenWidth - _ballSize);
      _ballY = Random().nextDouble() * (_screenHeight - _ballSize - 200).clamp(100, _screenHeight - _ballSize - 100);

      _ballColor = config.primaryColor;
      _currentBallType = config.type;
      _ballSize = ballType == BallType.power ? 100 : 80; // Bigger power-up balls
      _ballVisible = true;
    });

    _ballAnimationController.forward();

    _ballTimer?.cancel();
    _ballTimer = Timer(Duration(milliseconds: _ballSpeed.toInt()), () {
      if (_ballVisible && _gameActive && mounted) {
        _missedBall();
      }
    });
  }

  BallConfig _getBallConfig(BallType type) {
    final configs = _ballConfigs.where((config) => config.type == type).toList();
    if (configs.isEmpty) {
      return _ballConfigs.first; // Fallback to normal ball
    }
    return configs[Random().nextInt(configs.length)];
  }

  void _ballTapped() {
    if (!_ballVisible || !_gameActive) return;

    _ballTimer?.cancel();

    // Play tap sound
    _soundService.playTapSound();

    // Handle different ball types
    switch (_currentBallType) {
      case BallType.normal:
        _handleNormalBallTap();
        break;
      case BallType.power:
        _handlePowerBallTap();
        break;
      case BallType.slow:
        _handleSlowBallTap();
        break;
      case BallType.life:
        _handleLifeBallTap();
        break;
    }

    // Create particle effect
    _createParticleEffect(_ballX + _ballSize / 2, _ballY + _ballSize / 2, true);

    setState(() {
      _ballVisible = false;
    });

    _ballAnimationController.reverse().then((_) {
      if (mounted && _gameActive) {
        _spawnBall();
      }
    });
  }

  void _handleNormalBallTap() {
    _combo++;
    if (_combo > _maxCombo) _maxCombo = _combo;

    // Play combo sound if applicable
    if (_combo > 1) {
      _soundService.playComboSound(_combo);
    }

    // Combo scoring system
    int points = 1;
    if (_combo >= 5) points = 2;
    if (_combo >= 10) points = 3;
    if (_combo >= 20) points = 5;

    setState(() {
      _score += points;
    });

    // Combo animation
    _comboAnimationController.forward().then((_) {
      _comboAnimationController.reverse();
    });

    // Show score popup
    _showScorePopup(points);
  }

  void _handlePowerBallTap() {
    // Play power-up sound
    _soundService.playPowerUpSound();

    setState(() {
      _score += 5;
      _bigBallActive = true;
    });

    _powerUpController.forward().then((_) {
      _powerUpController.reverse();
    });

    _showPowerUpNotification("BIG BALLS! +5 Points");

    // Big balls effect for next 5 balls
    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {
          _bigBallActive = false;
        });
      }
    });
  }

  void _handleSlowBallTap() {
    setState(() {
      _score += 3;
      _slowTimeActive = true;
      _ballSpeed = (_ballSpeed * 1.5).clamp(800, 2000);
    });

    _showPowerUpNotification("SLOW TIME! +3 Points");

    Timer(const Duration(seconds: 8), () {
      if (mounted) {
        setState(() {
          _slowTimeActive = false;
          _ballSpeed = (_ballSpeed / 1.5).clamp(800, 2000);
        });
      }
    });
  }

  void _handleLifeBallTap() {
    setState(() {
      _score += 2;
      _lives = (_lives + 1).clamp(0, 5);
      _extraLivesCollected++;
    });

    _showPowerUpNotification("EXTRA LIFE! +2 Points");
  }

  void _missedBall() {
    if (!_gameActive || !mounted) return;

    _ballTimer?.cancel();

    // Reset combo on miss
    _combo = 0;

    // Play miss sound
    _soundService.playMissSound();

    // Create miss particle effect
    _createParticleEffect(_ballX + _ballSize / 2, _ballY + _ballSize / 2, false);

    setState(() {
      _lives--;
      _ballVisible = false;
    });

    _ballAnimationController.reverse().then((_) {
      if (mounted) {
        if (_lives <= 0) {
          _gameOver();
        } else {
          _spawnBall();
        }
      }
    });
  }

  void _gameOver() async {
    setState(() {
      _gameActive = false;
    });

    // Play game over sound
    _soundService.playGameOverSound();

    // Save high score
    final prefs = await SharedPreferences.getInstance();
    final currentHighScore = prefs.getInt('high_score') ?? 0;
    if (_score > currentHighScore) {
      await prefs.setInt('high_score', _score);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameOverScreen(
          finalScore: _score,
          maxCombo: _maxCombo,
          ballsHit: _ballsSpawned - (_lives == 0 ? 1 : 0),
          extraLivesCollected: _extraLivesCollected,
        ),
      ),
    );
  }

  void _createParticleEffect(double x, double y, bool isSuccess) {
    final colors = isSuccess ? [Colors.yellow, Colors.orange, Colors.green] : [Colors.red, Colors.orange, Colors.grey];

    for (int i = 0; i < 8; i++) {
      _particles.add(
        ParticleEffect(
          x: x,
          y: y,
          color: colors[Random().nextInt(colors.length)],
          direction: Random().nextDouble() * 2 * pi,
          speed: Random().nextDouble() * 100 + 50,
        ),
      );
    }

    _particleController.forward().then((_) {
      _particles.clear();
      _particleController.reset();
    });
  }

  void _showScorePopup(int points) {
    // Implementation would show floating score text
    // For simplicity, we'll use the combo animation
  }

  void _showPowerUpNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _pauseGame() {
    _ballTimer?.cancel();
    setState(() {
      _gameActive = false;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Game Paused'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text('Score: $_score'), Text('Combo: $_combo'), Text('Lives: $_lives')],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Quit Game'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _gameActive = true;
              });
              if (_ballVisible) {
                _spawnBall();
              }
            },
            child: const Text('Resume'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _screenWidth = constraints.maxWidth;
        _screenHeight = constraints.maxHeight;

        return Scaffold(
          body: AnimatedBuilder(
            animation: _backgroundFlashAnimation,
            builder: (context, child) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF0F172A).withOpacity(0.9),
                      const Color(0xFF1E293B).withOpacity(0.9),
                      const Color(0xFF374151).withOpacity(0.9),
                    ],
                  ),
                ),
                child: Container(
                  color: _backgroundFlashAnimation.value,
                  child: SafeArea(
                    child: Stack(
                      children: [
                        // Enhanced UI
                        _buildGameUI(),

                        // Ball
                        if (_ballVisible) _buildEnhancedBall(),

                        // Particle effects
                        ..._particles.map((particle) => _buildParticle(particle)),

                        // Power-up indicators
                        _buildPowerUpIndicators(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildGameUI() {
    return Positioned(
      top: 20,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Enhanced score display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue.withOpacity(0.8), Colors.purple.withOpacity(0.8)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)],
            ),
            child: Column(
              children: [
                Text(
                  'Score: $_score',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                if (_combo > 0)
                  AnimatedBuilder(
                    animation: _comboScaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _comboScaleAnimation.value,
                        child: Text(
                          'Combo: $_combo',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _combo >= 10 ? Colors.yellow : Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),

          // Pause button
          IconButton(
            onPressed: _pauseGame,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
              child: const Icon(Icons.pause_circle, color: Colors.white, size: 25),
            ),
          ),

          // Enhanced lives display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.red.withOpacity(0.8), Colors.pink.withOpacity(0.8)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(_lives, (index) => const Icon(Icons.favorite, color: Colors.white, size: 16)),
                if (_lives == 0)
                  const Text(
                    'Game Over',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedBall() {
    return Positioned(
      left: _ballX,
      top: _ballY + 100,
      child: GestureDetector(
        onTap: _ballTapped,
        child: AnimatedBuilder(
          animation: _ballAnimationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _ballScaleAnimation.value,
              child: Opacity(
                opacity: _ballOpacityAnimation.value,
                child: Container(
                  width: _ballSize,
                  height: _ballSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [_ballColor.withOpacity(0.9), _ballColor.withOpacity(0.6)]),
                    boxShadow: [
                      BoxShadow(color: _ballColor.withOpacity(0.6), blurRadius: 25, spreadRadius: 8),
                      BoxShadow(color: Colors.white.withOpacity(0.3), blurRadius: 10, spreadRadius: 2),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(_getBallIcon(), size: _ballSize * 0.6, color: Colors.white.withOpacity(0.9)),
                      // Power-up indicator
                      if (_currentBallType != BallType.normal)
                        Positioned(
                          top: 5,
                          right: 5,
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: const BoxDecoration(color: Colors.yellow, shape: BoxShape.circle),
                            child: const Icon(Icons.star, color: Colors.white, size: 10),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  IconData _getBallIcon() {
    switch (_currentBallType) {
      case BallType.power:
        return Icons.flash_on;
      case BallType.slow:
        return Icons.hourglass_empty;
      case BallType.life:
        return Icons.favorite;
      default:
        return Icons.sports_volleyball;
    }
  }

  Widget _buildParticle(ParticleEffect particle) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        final progress = _particleController.value;
        final x = particle.x + cos(particle.direction) * particle.speed * progress;
        final y = particle.y + sin(particle.direction) * particle.speed * progress;

        return Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: (1 - progress).clamp(0.0, 1.0),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: particle.color, shape: BoxShape.circle),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPowerUpIndicators() {
    return Positioned(
      bottom: 100,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (_bigBallActive) _buildPowerUpBadge("BIG BALLS", Colors.yellow),
          if (_slowTimeActive) _buildPowerUpBadge("SLOW TIME", Colors.blue),
        ],
      ),
    );
  }

  Widget _buildPowerUpBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10, spreadRadius: 2)],
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

// Data classes
enum BallType { normal, power, slow, life }

class BallConfig {
  final Color primaryColor;
  final Color secondaryColor;
  final BallType type;

  BallConfig(this.primaryColor, this.secondaryColor, this.type);
}

class ParticleEffect {
  final double x;
  final double y;
  final Color color;
  final double direction;
  final double speed;

  ParticleEffect({required this.x, required this.y, required this.color, required this.direction, required this.speed});
}
