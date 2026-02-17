import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Stack(
          children: [
            // YANGI CHIROYLI KECHKI OSMON BACKGROUND
            const StarryNightBackground(),
            // ASOSIY ANIMATSIYA
            const Center(
              child: AndroidThrowsApple(),
            ),
          ],
        ),
      ),
    );
  }
}

// ====================== BACKGROUND ======================
class StarryNightBackground extends StatefulWidget {
  const StarryNightBackground({super.key});

  @override
  State<StarryNightBackground> createState() => _StarryNightBackgroundState();
}

class _StarryNightBackgroundState extends State<StarryNightBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleController;

  @override
  void initState() {
    super.initState();
    _twinkleController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _twinkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _twinkleController,
      builder: (context, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: StarryNightPainter(_twinkleController.value),
        );
      },
    );
  }
}

class StarryNightPainter extends CustomPainter {
  final double animationValue;
  StarryNightPainter(this.animationValue);
  final List<Star> stars = List.generate(80, (_) => Star.random());

  @override
  void paint(Canvas canvas, Size size) {

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFF0D1B2A),
        Color(0xFF1B263B),
        Color(0xFF415A77),
      ],
      stops: const [0.0, 0.6, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final bgPaint = Paint()..shader = gradient;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);


    final ground = Paint()
      ..color = Colors.green.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);
    canvas.drawRect(
        Rect.fromLTWH(0, size.height - 120, size.width, 120), ground);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class Star {
  final double x, y, size, brightness, phase;
  Star({required this.x, required this.y, required this.size, required this.brightness, required this.phase});

  factory Star.random() {
    final r = math.Random();
    return Star(
      x: r.nextDouble(),
      y: r.nextDouble() * 0.6,
      size: r.nextDouble() * 2.2 + 0.6,
      brightness: r.nextDouble(),
      phase: r.nextDouble() * 6.28,
    );
  }
}

// ====================== ASOSIY ANIMATSIYA ======================
class AndroidThrowsApple extends StatefulWidget {
  const AndroidThrowsApple({super.key});

  @override
  State<AndroidThrowsApple> createState() => _AndroidThrowsAppleState();
}

class _AndroidThrowsAppleState extends State<AndroidThrowsApple>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasThrown = false;
  bool _isHoldingApple = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 3800),
      vsync: this,
    )..addListener(() => setState(() {}));
  }

  void _throwApple() {
    if (!_hasThrown && !_isHoldingApple) {
      setState(() => _isHoldingApple = true);

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _isHoldingApple) {
          setState(() => _hasThrown = true);
          _controller.forward(from: 0.0);
        }
      });
    }
  }

  void _reset() {
    setState(() {
      _hasThrown = false;
      _isHoldingApple = false;
    });
    _controller.reset();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double t = _controller.value;

    return Stack(
      children: [
        // 1. Misr idishi
        Positioned(
          right: 70,
          bottom: 100,
          child: Opacity(
            opacity: 0.94,
            child: Image.asset('assets/images/img_5.png', width: 150),
          ),
        ),

        // 2. Android robot
        Positioned(
          left: 50,
          bottom: 110,
          child: GestureDetector(
            onTap: _throwApple,
            child: Transform.rotate(
              angle: _armRotationAngle(t),
              origin: const Offset(50, 100),
              child: Image.asset('assets/images/img_1.png', width: 220),
            ),
          ),
        ),

        // 3. Qo‘lda turgan olma
        if (_isHoldingApple && t < 0.34)
          Positioned(
            left: 210,
            bottom: 315,
            child: Transform.rotate(
              angle: _armRotationAngle(t),
              origin: const Offset(50, 100),
              child: Image.asset('assets/images/img_3.png', width: 68),
            ),
          ),

        // 4. Uchayotgan olma
        if (t > 0.34) _buildFlyingApple(size, t),

        // 5. Ko‘rsatma matni
        if (!_hasThrown && !_isHoldingApple) _buildInstruction(),

        // 6. Replay tugmasi
        if (_hasThrown && _controller.isCompleted) _buildReplayButton(),
      ],
    );
  }

  double _armRotationAngle(double t) {
    if (t < 0.15) {
      return (t / 0.15) * -0.4;
    } else if (t < 0.35) {
      final p = (t - 0.15) / 0.20;
      return -0.4 + p * 1.4;
    } else if (t < 0.50) {
      final p = (t - 0.35) / 0.15;
      return 1.0 - p * 1.8;
    } else {
      final p = (t - 0.50) / 0.50;
      return -0.8 + p * 0.8;
    }
  }

  Widget _buildFlyingApple(Size size, double t) {
    final progress = ((t - 0.34) / 0.66).clamp(0.0, 1.0);
    final easedProgress = Curves.easeOutQuart.transform(progress);

    final height = 160 * 4 * easedProgress * (1 - easedProgress);
    final startX = size.width * 0.18;
    final endX = size.width - 160;
    final x = startX + (endX - startX) * easedProgress;
    final y = size.height * 0.70 - height;

    var scale = (1 - easedProgress * 0.8).clamp(0.3, 1.0);
    if (easedProgress > 0.92) {
      final last = (easedProgress - 0.92) / 0.08;
      scale = (1 - last * 1.8).clamp(0.0, 1.0);
    }

    final rotation = easedProgress * 5.5 * 2 * 3.14159;

    return Positioned(
      left: x - 50,
      top: y - 50,
      child: Transform.scale(
        scale: scale,
        child: Transform.rotate(
          angle: rotation,
          child: Opacity(
            opacity: scale,
            child: Image.asset('assets/images/img_3.png', width: 100),
          ),
        ),
      ),
    );
  }

  Widget _buildInstruction() {
    return Positioned(
      bottom: 140,
      left: 20,
      right: 20,
      child: Text(
        "Tap the Android!",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.green.shade700,
          shadows: const [
            Shadow(blurRadius: 6, color: Colors.black26, offset: Offset(2, 2))
          ],
        ),
      ),
    );
  }

  Widget _buildReplayButton() {
    return Positioned(
      bottom: 120,
      left: 0,
      right: 0,
      child: Center(
        child: ElevatedButton.icon(
          onPressed: _reset,
          icon: const Icon(Icons.refresh, size: 30),
          label: const Text("Throw Again", style: TextStyle(fontSize: 22)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            elevation: 10,
          ),
        ),
      ),
    );
  }
}