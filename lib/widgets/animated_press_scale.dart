import 'package:flutter/material.dart';

/// Adds a quick scale response to an existing interactive control.
class AnimatedPressScale extends StatefulWidget {
  const AnimatedPressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.95,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<AnimatedPressScale> createState() => _AnimatedPressScaleState();
}

class _AnimatedPressScaleState extends State<AnimatedPressScale> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (!widget.enabled || _isPressed == pressed) return;
    setState(() => _isPressed = pressed);
  }

  @override
  void didUpdateWidget(covariant AnimatedPressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _isPressed = false;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: widget.enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: widget.enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: _isPressed && widget.enabled ? widget.pressedScale : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
