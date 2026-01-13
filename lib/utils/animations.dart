import 'package:flutter/material.dart';

class LikeAnimation extends StatefulWidget {
  final Widget child;
  final AnimationController controller;

  const LikeAnimation({
    super.key,
    required this.child,
    required this.controller,
  });

  @override
  State<LikeAnimation> createState() => _LikeAnimationState();
}

class _LikeAnimationState extends State<LikeAnimation> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.controller.value * 0.5 + 1.0,
          child: Opacity(
            opacity: widget.controller.value < 0.5
                ? widget.controller.value * 2
                : (1 - widget.controller.value) * 2,
            child: widget.child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class ScaleAnimation extends StatelessWidget {
  final Widget child;
  final bool animate;

  const ScaleAnimation({
    super.key,
    required this.child,
    required this.animate,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: animate ? 1.2 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: child,
    );
  }
}