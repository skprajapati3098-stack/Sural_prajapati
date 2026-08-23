import 'package:flutter/material.dart';

class CustomCursorWidget extends StatefulWidget {
  final Widget child;

  const CustomCursorWidget({Key? key, required this.child}) : super(key: key);

  @override
  State<CustomCursorWidget> createState() => _CustomCursorWidgetState();
}

class _CustomCursorWidgetState extends State<CustomCursorWidget> {
  Offset pointerOffset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    // Only show custom cursor on web/desktop
    if (Theme.of(context).platform == TargetPlatform.iOS || Theme.of(context).platform == TargetPlatform.android) {
      return widget.child;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.none,
      onHover: (event) {
        setState(() {
          pointerOffset = event.position;
        });
      },
      child: Stack(
        children: [
          widget.child,
          Positioned(
            left: pointerOffset.dx - 10,
            top: pointerOffset.dy - 10,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
