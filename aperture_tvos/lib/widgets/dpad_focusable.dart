import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class DpadFocusable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ValueChanged<bool>? onFocusChanged;
  final bool autoFocus;
  final FocusNode? focusNode;
  final BorderRadius? borderRadius;
  final Color focusColor;
  final Color focusGlowColor;

  const DpadFocusable({
    super.key,
    required this.child,
    this.onPressed,
    this.onFocusChanged,
    this.autoFocus = false,
    this.focusNode,
    this.borderRadius,
    this.focusColor = AppTheme.focusGold,
    this.focusGlowColor = AppTheme.focusGold,
  });

  @override
  State<DpadFocusable> createState() => _DpadFocusableState();
}

class _DpadFocusableState extends State<DpadFocusable> {
  late FocusNode _effectiveFocusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode = widget.focusNode ?? FocusNode();
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_effectiveFocusNode.hasFocus != _isFocused) {
      setState(() {
        _isFocused = _effectiveFocusNode.hasFocus;
      });
      if (widget.onFocusChanged != null) {
        widget.onFocusChanged!(_isFocused);
      }
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _effectiveFocusNode.dispose();
    } else {
      _effectiveFocusNode.removeListener(_handleFocusChange);
    }
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.select ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      widget.onPressed?.call();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      FocusScope.of(context).focusInDirection(TraversalDirection.up);
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      FocusScope.of(context).focusInDirection(TraversalDirection.down);
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      FocusScope.of(context).focusInDirection(TraversalDirection.left);
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      FocusScope.of(context).focusInDirection(TraversalDirection.right);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final borderRad = widget.borderRadius ?? BorderRadius.circular(16.0);

    return Focus(
      focusNode: _effectiveFocusNode,
      autofocus: widget.autoFocus,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: borderRad,
            border: Border.all(
              color: _isFocused ? widget.focusColor : Colors.transparent,
              width: _isFocused ? 4.0 : 0.0,
            ),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: widget.focusGlowColor.withOpacity(0.6),
                      blurRadius: 24.0,
                      spreadRadius: 4.0,
                    ),
                  ]
                : [],
          ),
          child: AnimatedScale(
            scale: _isFocused ? 1.03 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
