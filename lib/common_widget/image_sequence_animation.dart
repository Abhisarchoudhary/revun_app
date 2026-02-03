//
// import 'package:flutter/material.dart';
//
// class ImageSequenceAnimation extends StatefulWidget {
//   final List<String> imagePaths;
//   final Duration frameDuration;
//
//   const ImageSequenceAnimation({
//     Key? key,
//     required this.imagePaths,
//     required this.frameDuration,
//   }) : super(key: key);
//
//   @override
//   _ImageSequenceAnimationState createState() => _ImageSequenceAnimationState();
// }
//
// class _ImageSequenceAnimationState extends State<ImageSequenceAnimation>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//   late final Animation<double> _animation;
//   late final Animation<double> _scaleAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//
//     final totalDuration =
//         widget.frameDuration * widget.imagePaths.length * 2;
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: totalDuration,
//     )..repeat();
//
//     _animation = CurvedAnimation(parent: _controller, curve: Curves.linear);
//
//     // Zoom in/out but never shrink below full size
//     _scaleAnimation = TweenSequence<double>([
//       TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1), weight: 50),
//       TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 50),
//     ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
//
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (context, child) {
//         final totalFrames = widget.imagePaths.length;
//         final progress = _animation.value * totalFrames;
//
//         int currentFrame = progress.floor() % totalFrames;
//         int nextFrame = (currentFrame + 1) % totalFrames;
//         double frameOpacity = progress - progress.floor();
//
//         return Transform.scale(
//           scale: _scaleAnimation.value, // Apply zoom effect
//           child: Stack(
//             fit: StackFit.expand,
//             children: [
//               Image.asset(
//                 widget.imagePaths[currentFrame],
//                 fit: BoxFit.cover,
//               ),
//               Opacity(
//                 opacity: frameOpacity,
//                 child: Image.asset(
//                   widget.imagePaths[nextFrame],
//                   fit: BoxFit.cover,
//                 ),
//               ),
//               // AppCacheImage(
//               //   url: widget.imagePaths[currentFrame],
//               //   fit: BoxFit.cover,
//               // ),
//               // Opacity(
//               //   opacity: frameOpacity,
//               //   child: AppCacheImage(
//               //     url: widget.imagePaths[nextFrame],
//               //     fit: BoxFit.cover,
//               //   ),
//               // ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }


import 'dart:async';

import 'package:flutter/material.dart';

class AutoOpacityZoomSlider extends StatefulWidget {
  final List<String> imagePaths;
  final Duration slideDuration;

  const AutoOpacityZoomSlider({
    Key? key,
    required this.imagePaths,
    this.slideDuration = const Duration(seconds: 5),
  }) : super(key: key);

  @override
  State<AutoOpacityZoomSlider> createState() => _AutoOpacityZoomSliderState();
}

class _AutoOpacityZoomSliderState extends State<AutoOpacityZoomSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zoomController;
  late final Animation<double> _scaleAnimation;

  int _currentIndex = 0;
  int _nextIndex = 1;
  double _opacity = 0.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Zoom animation
    _zoomController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _zoomController, curve: Curves.easeInOut));

    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.slideDuration, (_) {
      setState(() {
        _nextIndex = (_currentIndex + 1) % widget.imagePaths.length;
        _opacity = 0.0;
      });

      // Animate opacity from 0 → 1
      Future.microtask(() async {
        for (int i = 0; i <= 10; i++) {
          await Future.delayed(const Duration(milliseconds: 80));
          if (!mounted) return;
          setState(() => _opacity = i / 10);
        }
        setState(() {
          _currentIndex = _nextIndex;
          _opacity = 0.0;
        });
      });
    });
  }

  @override
  void dispose() {
    _zoomController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Swipe left/right manually
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! < 0) {
          // Swipe left → next
          setState(() {
            _nextIndex = (_currentIndex + 1) % widget.imagePaths.length;
          });
        } else if (details.primaryVelocity! > 0) {
          // Swipe right → previous
          setState(() {
            _nextIndex =
                (_currentIndex - 1 + widget.imagePaths.length) % widget.imagePaths.length;
          });
        }
        _currentIndex = _nextIndex;
      },
      child: AnimatedBuilder(
        animation: _zoomController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  widget.imagePaths[_currentIndex],
                  fit: BoxFit.cover,
                ),
                Opacity(
                  opacity: _opacity,
                  child: Image.asset(
                    widget.imagePaths[_nextIndex],
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

