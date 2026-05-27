import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Playful3DButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color shadowColor;
  final Color borderColor;
  final double borderRadius;
  final double height;
  final double width;
  final EdgeInsetsGeometry? padding;

  const Playful3DButton({
    super.key,
    required this.child,
    this.onPressed,
    this.backgroundColor = const Color(0xFF58CC02),
    this.shadowColor = const Color(0xFF3C8B01),
    this.borderColor = const Color(0xFF3C3C3C),
    this.borderRadius = 16,
    this.height = 50,
    this.width = double.infinity,
    this.padding,
  });

  @override
  State<Playful3DButton> createState() => _Playful3DButtonState();
}

class _Playful3DButtonState extends State<Playful3DButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double offset = _isPressed ? 4.0 : 0.0;

    return GestureDetector(
      onTapDown: (_) {
        if (widget.onPressed != null) {
          setState(() => _isPressed = true);
        }
      },
      onTapUp: (_) {
        if (widget.onPressed != null) {
          setState(() => _isPressed = false);
          widget.onPressed!();
        }
      },
      onTapCancel: () {
        if (widget.onPressed != null) {
          setState(() => _isPressed = false);
        }
      },
      child: SizedBox(
        width: widget.width,
        height: widget.height + 4, // Make room for 4px shadow
        child: Stack(
          children: [
            // Shadow/base layer
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: widget.height,
                decoration: BoxDecoration(
                  color: widget.shadowColor,
                  borderRadius: BorderRadius.circular(widget.borderRadius.r),
                  border: Border.all(color: widget.borderColor, width: 2),
                ),
              ),
            ),
            // Front surface layer
            AnimatedPositioned(
              duration: const Duration(milliseconds: 50),
              left: 0,
              right: 0,
              top: offset,
              child: Container(
                height: widget.height,
                padding: widget.padding ?? EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: BorderRadius.circular(widget.borderRadius.r),
                  border: Border.all(color: widget.borderColor, width: 2),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
