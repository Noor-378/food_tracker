import 'package:flutter/material.dart';

class MainColorSwatch extends StatelessWidget {
  const MainColorSwatch({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.icon,
  });

  static const double size = 44;

  static const List<Color> rainbow = [
    Color(0xFFF44336),
    Color(0xFFFFEB3B),
    Color(0xFF4CAF50),
    Color(0xFF00BCD4),
    Color(0xFF3F51B5),
    Color(0xFF9C27B0),
    Color(0xFFF44336),
  ];

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color;
    final onFill = fill == null
        ? Colors.white
        : ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: Container(
          width: size + 8,
          height: size + 8,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 2,
            ),
          ),
          child: Material(
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            color: fill ?? Colors.transparent,
            child: Ink(
              decoration: fill == null
                  ? const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(colors: rainbow),
                    )
                  : null,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Center(
                  child: selected
                      ? Icon(Icons.check, color: onFill)
                      : icon == null
                          ? null
                          : Icon(icon, color: onFill),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
