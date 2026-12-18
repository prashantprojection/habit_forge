import 'dart:math';
import 'package:material_ui/material_ui.dart';

class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final bool shouldExplode;
  final VoidCallback onExplosionComplete;

  const ConfettiOverlay({
    super.key,
    required this.child,
    required this.shouldExplode,
    required this.onExplosionComplete,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_ConfettiParticle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onExplosionComplete();
        _particles.clear();
      }
    });
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldExplode && !oldWidget.shouldExplode) {
      _explode();
    }
  }

  void _explode() {
    _particles.clear();
    for (int i = 0; i < 20; i++) {
      _particles.add(_ConfettiParticle(_random));
    }
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (_controller.isAnimating)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _ConfettiPainter(
                    particles: _particles,
                    progress: _controller.value,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ConfettiParticle {
  late double angle;
  late double distance;
  late double size;
  late Color color;
  late double rotationSpeed;

  _ConfettiParticle(Random random) {
    angle = random.nextDouble() * 2 * pi;
    distance = random.nextDouble() * 100 + 50; // Explosion radius
    size = random.nextDouble() * 4 + 2;
    rotationSpeed = (random.nextDouble() - 0.5) * 4 * pi;

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
    ];
    color = colors[random.nextInt(colors.length)];
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;

    for (var particle in particles) {
      final currentDistance =
          particle.distance * Curves.easeOut.transform(progress);
      final dx = center.dx + cos(particle.angle) * currentDistance;
      final dy = center.dy + sin(particle.angle) * currentDistance;

      // Gravity effect
      final gravityY = dy + (progress * progress * 100);

      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      paint.color = particle.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(dx, gravityY);
      canvas.rotate(particle.rotationSpeed * progress);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => true;
}
