import 'package:flutter/material.dart';
import '../../core/themes/colors.dart';

class ScanOverlay extends StatelessWidget {
  final AnimationController? laserController;
  final AnimationController pulseController;
  final double frameSize;
  final double cornerRadius;
  final ThemeData theme;

  const ScanOverlay({
    super.key,
    this.laserController,
    required this.pulseController,
    required this.frameSize,
    required this.cornerRadius,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: Stack(
        children: [
          // Dark overlay with cutout
          _buildDarkOverlay(),

          // Scan frame
          _buildScanFrame(),

          // Laser animation
          if (laserController != null) _buildLaserAnimation(),

          // Corner indicators
          _buildCornerIndicators(),

          // Instructions
          _buildInstructions(),
        ],
      ),
    );
  }

  Widget _buildDarkOverlay() {
    return CustomPaint(
      painter: DarkOverlayPainter(frameSize),
      size: Size.infinite,
    );
  }

  Widget _buildScanFrame() {
    return Center(
      child: Container(
        width: frameSize,
        height: frameSize,
        decoration: BoxDecoration(
          border: Border.all(color: _getFrameColor(), width: 2),
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(cornerRadius),
            gradient: _getFrameGradient(),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLaserAnimation() {
    return Center(
      child: AnimatedBuilder(
        animation: laserController!,
        builder: (context, child) {
          return CustomPaint(
            painter: LaserPainter(
              progress: laserController!.value,
              frameSize: frameSize,
              cornerRadius: cornerRadius,
            ),
            size: Size(frameSize, frameSize),
          );
        },
      ),
    );
  }

  Widget _buildCornerIndicators() {
    return Center(
      child: SizedBox(
        width: frameSize,
        height: frameSize,
        child: Stack(
          children: [
            // Top-left corner
            Positioned(top: 0, left: 0, child: _buildCornerIndicator(0)),
            // Top-right corner
            Positioned(top: 0, right: 0, child: _buildCornerIndicator(90)),
            // Bottom-right corner
            Positioned(bottom: 0, right: 0, child: _buildCornerIndicator(180)),
            // Bottom-left corner
            Positioned(bottom: 0, left: 0, child: _buildCornerIndicator(270)),
          ],
        ),
      ),
    );
  }

  Widget _buildCornerIndicator(double rotation) {
    return AnimatedBuilder(
      animation: pulseController,
      builder: (context, child) {
        return Transform.rotate(
          angle: rotation * 3.14159 / 180,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              border: Border.all(
                color: _getFrameColor().withValues(
                  alpha: 0.8 + (pulseController.value * 0.2),
                ),
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: _getFrameColor().withValues(
                    alpha: 0.3 + (pulseController.value * 0.4),
                  ),
                  blurRadius: 8 + (pulseController.value * 4),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Horizontal line
                Positioned(
                  top: 10,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: _getFrameColor(),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: _getFrameColor().withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                // Vertical line
                Positioned(
                  left: 10,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: _getFrameColor(),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: _getFrameColor().withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstructions() {
    return Positioned(
      bottom: 100,
      left: 16,
      right: 16,
      child: AnimatedBuilder(
        animation: pulseController,
        builder: (context, child) {
          return Opacity(
            opacity: 0.7 + (pulseController.value * 0.3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Position the code within the frame',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _getTextColor(),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getFrameColor() {
    // Check if it's hacker theme
    if (theme.brightness == Brightness.dark &&
        theme.scaffoldBackgroundColor == AppColors.hackerBackground) {
      return AppColors.hackerAccent;
    }
    return theme.colorScheme.primary;
  }

  Color _getTextColor() {
    if (theme.brightness == Brightness.dark &&
        theme.scaffoldBackgroundColor == AppColors.hackerBackground) {
      return AppColors.hackerText;
    }
    return Colors.white;
  }

  Gradient _getFrameGradient() {
    if (theme.brightness == Brightness.dark &&
        theme.scaffoldBackgroundColor == AppColors.hackerBackground) {
      return LinearGradient(
        colors: [
          AppColors.hackerAccent.withValues(alpha: 0.1),
          AppColors.hackerAccent.withValues(alpha: 0.3),
          AppColors.hackerAccent.withValues(alpha: 0.1),
        ],
        stops: const [0.0, 0.5, 1.0],
      );
    }

    return LinearGradient(
      colors: [
        theme.colorScheme.primary.withValues(alpha: 0.1),
        theme.colorScheme.primary.withValues(alpha: 0.3),
        theme.colorScheme.primary.withValues(alpha: 0.1),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }
}

class DarkOverlayPainter extends CustomPainter {
  final double frameSize;

  DarkOverlayPainter(this.frameSize);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.black.withValues(alpha: 0.5)
          ..style = PaintingStyle.fill;

    final path =
        Path()
          ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(size.width / 2, size.height / 2),
                width: frameSize,
                height: frameSize,
              ),
              const Radius.circular(24),
            ),
          )
          ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LaserPainter extends CustomPainter {
  final double progress;
  final double frameSize;
  final double cornerRadius;

  LaserPainter({
    required this.progress,
    required this.frameSize,
    required this.cornerRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate laser position
    final y = progress * frameSize;

    // Create gradient for laser line
    final gradient = LinearGradient(
      colors: [
        Colors.transparent,
        AppColors.hackerAccent,
        AppColors.hackerAccent,
        Colors.transparent,
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );

    // Draw main laser line with gradient
    final paint =
        Paint()
          ..shader = gradient.createShader(
            Rect.fromLTWH(0, y - 2, frameSize, 4),
          )
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(0, y), Offset(frameSize, y), paint);

    // Add multiple glow effects for better visibility
    final glowPaints = [
      Paint()
        ..color = AppColors.hackerAccent.withValues(alpha: 0.4)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      Paint()
        ..color = AppColors.hackerAccent.withValues(alpha: 0.2)
        ..strokeWidth = 12
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    ];

    for (final glowPaint in glowPaints) {
      canvas.drawLine(Offset(0, y), Offset(frameSize, y), glowPaint);
    }

    // Add scanning particles effect
    final particleCount = 3;
    final particlePaint =
        Paint()
          ..color = AppColors.hackerAccent.withValues(alpha: 0.8)
          ..style = PaintingStyle.fill;

    for (int i = 0; i < particleCount; i++) {
      final particleX =
          (frameSize / particleCount) * i + (frameSize / particleCount) * 0.5;
      final particleY = y + (i % 2 == 0 ? -2 : 2);
      canvas.drawCircle(Offset(particleX, particleY), 2, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
