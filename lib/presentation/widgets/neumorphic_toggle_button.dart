import 'package:flutter/material.dart';

class NeumorphicToggleButton extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final IconData? icon;
  final Color? activeColor;
  final Color? inactiveColor;

  const NeumorphicToggleButton({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.icon,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  State<NeumorphicToggleButton> createState() => _NeumorphicToggleButtonState();
}

class _NeumorphicToggleButtonState extends State<NeumorphicToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    if (widget.value) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(NeumorphicToggleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.onChanged != null) {
          widget.onChanged!(!widget.value);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color:
                      widget.value
                          ? (widget.activeColor ??
                              Theme.of(context).colorScheme.primary)
                          : (widget.inactiveColor ??
                              Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(width: 8),
              ],
              if (widget.label != null)
                Text(
                  widget.label!,
                  style: TextStyle(
                    color:
                        widget.value
                            ? (widget.activeColor ??
                                Theme.of(context).colorScheme.primary)
                            : (widget.inactiveColor ??
                                Theme.of(context).colorScheme.onSurface),
                    fontWeight:
                        widget.value ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              const SizedBox(width: 8),
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color:
                          widget.value
                              ? (widget.activeColor ??
                                  Theme.of(context).colorScheme.primary)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            widget.value
                                ? (widget.activeColor ??
                                    Theme.of(context).colorScheme.primary)
                                : Theme.of(context).colorScheme.outline,
                        width: 2,
                      ),
                    ),
                    child:
                        widget.value
                            ? Icon(Icons.check, size: 12, color: Colors.white)
                            : null,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
