import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/pick_date_time/pick_date_time_page.dart';
import 'package:revun/app_pages/add_property/pages/schedule_tour/schedule_tour_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PaymentSuccessPage extends StatefulWidget {
  final AssessmentType assessmentType;
  final DateTime selectedDate;
  final String selectedTime;
  final bool ownerPresent;
  final String? keyLocation;
  final String? doorCode;
  final String? locationAddress;

  const PaymentSuccessPage({
    super.key,
    required this.assessmentType,
    required this.selectedDate,
    required this.selectedTime,
    required this.ownerPresent,
    this.keyLocation,
    this.doorCode,
    this.locationAddress,
  });

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage>
    with TickerProviderStateMixin {
  late AnimationController _circleController;
  late AnimationController _checkController;
  late AnimationController _textController;
  
  late Animation<double> _circleScale;
  late Animation<double> _checkProgress;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    
    // Circle scale animation (pop in with bounce)
    _circleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _circleScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _circleController,
        curve: Curves.elasticOut,
      ),
    );
    
    // Checkmark drawing animation
    _checkController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _checkProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _checkController,
        curve: Curves.easeInOut,
      ),
    );
    
    // Text fade in animation
    _textController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeIn,
      ),
    );
    
    // Start animations in sequence
    _circleController.forward().then((_) {
      _checkController.forward().then((_) {
        _textController.forward();
      });
    });
    
    // Auto-navigate after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
          Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ScheduleTourPage(
              assessmentType: widget.assessmentType,
              selectedDate: widget.selectedDate,
              selectedTime: widget.selectedTime,
              ownerPresent: widget.ownerPresent,
              keyLocation: widget.keyLocation,
              doorCode: widget.doorCode,
              isPaid: true, // Payment has been completed
              locationAddress: widget.locationAddress,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _circleController.dispose();
    _checkController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated green checkmark circle with glow
            _buildAnimatedCheckmarkCircle(),
            40.verticalSpace,
            // Animated Payment Successful text
            AnimatedBuilder(
              animation: _textOpacity,
              builder: (context, child) {
                return Opacity(
                  opacity: _textOpacity.value,
                  child: Text(
                    AppLocalizations.of(context).addPropertyPaymentSuccessful,
                    style: AppTextStyleSU.semiBold24(
                      AppColors.primaryColor,
                      textHeight: 33 / 24,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCheckmarkCircle() {
    return AnimatedBuilder(
      animation: _circleScale,
      builder: (context, child) {
        return Transform.scale(
          scale: _circleScale.value,
          child: Container(
            width: 139.w,
            height: 139.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment.center,
                radius: 0.5,
                colors: [
                  Color(0xFFDDFFB0), // Light green
                  Color(0xFF5EA500), // Dark green
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5EA500).withValues(alpha: 0.75),
                  blurRadius: 30,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: _checkProgress,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(58.sp, 38.sp),
                    painter: AnimatedCheckPainter(
                      progress: _checkProgress.value,
                      color: Colors.white,
                      strokeWidth: 8.0,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

// Custom painter for animated checkmark drawing
class AnimatedCheckPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  AnimatedCheckPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Checkmark path points
    final start = Offset(size.width * 0.1, size.height * 0.5);
    final middle = Offset(size.width * 0.4, size.height * 0.85);
    final end = Offset(size.width * 0.9, size.height * 0.15);

    final path = Path();
    
    if (progress <= 0.5) {
      // Draw first stroke (from start to middle)
      final firstProgress = progress * 2;
      final currentEnd = Offset.lerp(start, middle, firstProgress)!;
      path.moveTo(start.dx, start.dy);
      path.lineTo(currentEnd.dx, currentEnd.dy);
    } else {
      // Draw full first stroke
      path.moveTo(start.dx, start.dy);
      path.lineTo(middle.dx, middle.dy);
      
      // Draw second stroke (from middle to end)
      final secondProgress = (progress - 0.5) * 2;
      final currentEnd = Offset.lerp(middle, end, secondProgress)!;
      path.lineTo(currentEnd.dx, currentEnd.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(AnimatedCheckPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
