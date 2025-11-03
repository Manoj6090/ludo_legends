import 'dart:ui';

import 'package:flutter/material.dart';

class PawnWidget extends StatefulWidget {
  final String colorImage;
  final double top;
  final double left;
  final double height;
  final bool isActive;
  final VoidCallback? onTap;
  final Duration moveDuration;
  final bool animateScale;

  const PawnWidget({
    super.key,
    required this.colorImage,
    required this.top,
    required this.left,
    required this.height,
    this.isActive = false,
    this.onTap,
    this.moveDuration = const Duration(milliseconds: 300),
    this.animateScale = false,
  });

  @override
  State<PawnWidget> createState() => _PawnWidgetState();
}

class _PawnWidgetState extends State<PawnWidget> with TickerProviderStateMixin {
  late final AnimationController _activeAnimationController;
  late final Animation<double> _scaleAnimation;
  late final AnimationController _safeZoneAnimationController;
  late final Animation<double> _safeZoneScaleAnimation;

  @override
  void initState() {
    super.initState();
    _activeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _activeAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _safeZoneAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _safeZoneScaleAnimation = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.8,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 0.8,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50.0,
      ),
    ]).animate(_safeZoneAnimationController);

    if (widget.isActive) {
      _activeAnimationController.forward();
    }
    if (widget.animateScale) {
      _safeZoneAnimationController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PawnWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _activeAnimationController.forward();
      } else {
        _activeAnimationController.reverse();
      }
    }
    if (widget.animateScale != oldWidget.animateScale) {
      if (widget.animateScale) {
        _safeZoneAnimationController.repeat();
      } else {
        _safeZoneAnimationController.stop();
        _safeZoneAnimationController.reset();
      }
    }
  }

  @override
  void dispose() {
    _activeAnimationController.dispose();
    _safeZoneAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: widget.moveDuration,
      curve: Curves.easeInOut,
      top: widget.top,
      left: widget.left,
      child: MouseRegion(
        cursor: widget.isActive
            ? SystemMouseCursors.grab
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: widget.onTap,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: ScaleTransition(
              scale: _safeZoneScaleAnimation,
              child: Stack(
                children: [
                  // Shadow
                  Transform.translate(
                    offset: const Offset(2, 2),
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                      child: Image.asset(
                        widget.colorImage,
                        width: widget.height,
                        height: widget.height,
                        color: Colors.black.withAlpha(128),
                        colorBlendMode: BlendMode.srcATop,
                      ),
                    ),
                  ),
                  // Actual pawn
                  Image.asset(
                    widget.colorImage,
                    width: widget.height,
                    height: widget.height,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
