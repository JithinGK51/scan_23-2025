import 'package:flutter/material.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/neumorphic_styles.dart';
import '../../core/constants/app_constants.dart';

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
      color: Colors.black.withOpacity(0.5),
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
                color: Colors.black.withOpacity(0.3),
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
    return Transform.rotate(
      angle: rotation * 3.14159 / 180,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          border: Border.all(color: _getFrameColor(), width: 3),
        ),
        child: Stack(
          children: [
            // Horizontal line
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Container(height: 3, color: _getFrameColor()),
            ),
            // Vertical line
            Positioned(
              left: 8,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: _getFrameColor()),
            ),
          ],
        ),
      ),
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
                color: Colors.black.withOpacity(0.7),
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
          AppColors.hackerAccent.withOpacity(0.1),
          AppColors.hackerAccent.withOpacity(0.3),
          AppColors.hackerAccent.withOpacity(0.1),
        ],
        stops: const [0.0, 0.5, 1.0],
      );
    }

    return LinearGradient(
      colors: [
        theme.colorScheme.primary.withOpacity(0.1),
        theme.colorScheme.primary.withOpacity(0.3),
        theme.colorScheme.primary.withOpacity(0.1),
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
          ..color = Colors.black.withOpacity(0.5)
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
    final paint =
        Paint()
          ..color = AppColors.hackerAccent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    // Calculate laser position
    final y = progress * frameSize;

    // Draw laser line
    canvas.drawLine(Offset(0, y), Offset(frameSize, y), paint);

    // Add glow effect
    final glowPaint =
        Paint()
          ..color = AppColors.hackerAccent.withOpacity(0.3)
          ..strokeWidth = 6
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawLine(Offset(0, y), Offset(frameSize, y), glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
