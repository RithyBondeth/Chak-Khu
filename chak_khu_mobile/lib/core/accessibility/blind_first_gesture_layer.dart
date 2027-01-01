import 'package:flutter/widgets.dart';

/// Full-screen non-visual gesture layer supporting:
/// - Horizontal swipe left/right to cycle operating modes
/// - Double-tap anywhere to repeat the last announcement
/// - 3-finger tap anywhere to toggle Discreet Haptic-Only Mode
class BlindFirstGestureLayer extends StatefulWidget {
  const BlindFirstGestureLayer({
    required this.child,
    required this.onSwipeNext,
    required this.onSwipePrevious,
    required this.onDoubleTap,
    required this.onThreeFingerTap,
    this.swipeVelocityThreshold = 250,
    super.key,
  });

  final Widget child;
  final VoidCallback onSwipeNext;
  final VoidCallback onSwipePrevious;
  final VoidCallback onDoubleTap;
  final VoidCallback onThreeFingerTap;
  final double swipeVelocityThreshold;

  @override
  State<BlindFirstGestureLayer> createState() => _BlindFirstGestureLayerState();
}

class _BlindFirstGestureLayerState extends State<BlindFirstGestureLayer> {
  final Map<int, Offset> _activePointers = <int, Offset>{};
  int _maxPointersInGesture = 0;
  bool _pointerMovedTooFar = false;
  DateTime? _gestureStart;

  static const double _maxTapSlop = 32;
  static const Duration _maxThreeFingerTapDuration = Duration(
    milliseconds: 600,
  );

  void _handlePointerDown(PointerDownEvent event) {
    if (_activePointers.isEmpty) {
      _maxPointersInGesture = 0;
      _pointerMovedTooFar = false;
      _gestureStart = DateTime.now();
    }
    _activePointers[event.pointer] = event.position;
    if (_activePointers.length > _maxPointersInGesture) {
      _maxPointersInGesture = _activePointers.length;
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final start = _activePointers[event.pointer];
    if (start != null && (event.position - start).distance > _maxTapSlop) {
      _pointerMovedTooFar = true;
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.isEmpty) {
      final startedAt = _gestureStart;
      final isQuick =
          startedAt != null &&
          DateTime.now().difference(startedAt) <= _maxThreeFingerTapDuration;
      if (_maxPointersInGesture == 3 && !_pointerMovedTooFar && isQuick) {
        widget.onThreeFingerTap();
      }
      _resetPointerTracking();
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.isEmpty) {
      _resetPointerTracking();
    }
  }

  void _resetPointerTracking() {
    _maxPointersInGesture = 0;
    _pointerMovedTooFar = false;
    _gestureStart = null;
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity;
    if (velocity == null) return;
    if (velocity <= -widget.swipeVelocityThreshold) {
      widget.onSwipeNext();
    } else if (velocity >= widget.swipeVelocityThreshold) {
      widget.onSwipePrevious();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _handleHorizontalDragEnd,
        onDoubleTap: widget.onDoubleTap,
        child: widget.child,
      ),
    );
  }
}
