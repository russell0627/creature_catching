import 'package:creature_catching/models/swipe_direction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef OnSwipeCallback = void Function({
  required SwipeDirection direction,
  required Offset startPosition,
  required Offset endPosition,
  required Duration duration,
});

class SwipeArea extends ConsumerStatefulWidget {
  const SwipeArea({
    super.key,
    required this.onSwipe,
    this.displayIcon = Icons.arrow_upward,
    this.displayText = 'Swipe to throw!',
  });

  final OnSwipeCallback onSwipe;
  final IconData displayIcon;
  final String displayText;

  @override
  ConsumerState<SwipeArea> createState() => _SwipeAreaState();
}

class _SwipeAreaState extends ConsumerState<SwipeArea> {
  DateTime? _dragStartTime;
  Offset? _dragStartPosition;
  Offset? _dragEndPosition;

  SwipeDirection _getSwipeDirection(Offset start, Offset end) {
    // Add a threshold to prevent accidental micro-swipes
    const double minSwipeDistance = 50.0;
    if ((end - start).distance < minSwipeDistance) {
      return SwipeDirection.invalid;
    }

    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;

    if (dx.abs() > dy.abs()) {
      return dx > 0 ? SwipeDirection.right : SwipeDirection.left;
    } else {
      return dy > 0 ? SwipeDirection.down : SwipeDirection.up;
    }
  }

  void _processSwipe() {
    if (_dragStartTime == null || _dragStartPosition == null || _dragEndPosition == null) return;

    final duration = DateTime.now().difference(_dragStartTime!);
    final direction = _getSwipeDirection(_dragStartPosition!, _dragEndPosition!);

    widget.onSwipe(
      direction: direction,
      startPosition: _dragStartPosition!,
      endPosition: _dragEndPosition!,
      duration: duration,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        _dragStartTime = DateTime.now();
        _dragStartPosition = details.localPosition;
        _dragEndPosition = null;
      },
      onPanUpdate: (details) {
        if (_dragStartPosition != null) {
          _dragEndPosition = details.localPosition;
        }
      },
      onPanEnd: (details) {
        if (_dragStartPosition != null && _dragEndPosition != null) {
          _processSwipe();
        }
        _dragStartTime = null;
        _dragStartPosition = null;
        _dragEndPosition = null;
      },
      child: Container(
        color: Colors.grey.shade800,
        width: double.infinity,
        height: double.infinity,
        child:
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.displayIcon, size: 80, color: Colors.grey),
              SizedBox(height: 20),
              Text(widget.displayText, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}