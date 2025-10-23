import 'package:flutter/material.dart';

class NeumorphicButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final bool isIconButton;
  final double? width;
  final double? height;

  const NeumorphicButton({
    super.key,
    required this.child,
    this.onPressed,
    this.style,
    this.isIconButton = false,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (isIconButton) {
      return SizedBox(
        width: width ?? 48,
        height: height ?? 48,
        child: IconButton(onPressed: onPressed, style: style, icon: child),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style:
            style ??
            ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
        child: child,
      ),
    );
  }
}

class NeumorphicIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  const NeumorphicIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: color, size: size),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(12),
      ),
    );
  }
}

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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                widget.value
                    ? (widget.activeColor ??
                        Theme.of(context).colorScheme.primary)
                    : Theme.of(context).colorScheme.outline,
            width: 2,
          ),
        ),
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
    );
  }
}

class NeumorphicSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final Color? activeColor;
  final Color? inactiveColor;

  const NeumorphicSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.label,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  State<NeumorphicSlider> createState() => _NeumorphicSliderState();
}

class _NeumorphicSliderState extends State<NeumorphicSlider> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
        ],
        Slider(
          value: widget.value,
          onChanged: widget.onChanged,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          activeColor:
              widget.activeColor ?? Theme.of(context).colorScheme.primary,
          inactiveColor:
              widget.inactiveColor ?? Theme.of(context).colorScheme.outline,
        ),
      ],
    );
  }
}
