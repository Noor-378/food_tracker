import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';

class ColorSliderRow extends StatelessWidget {
  const ColorSliderRow({
    super.key,
    required this.sliderKey,
    required this.label,
    required this.value,
    required this.max,
    required this.gradient,
    required this.thumbColor,
    required this.onChanged,
  });

  final Key sliderKey;
  final String label;
  final double value;
  final double max;
  final List<Color> gradient;
  final Color thumbColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: gradient,
              ),
            ),
          ),
        ),
        Slider(
          key: sliderKey,
          value: value.clamp(0, max),
          max: max,
          thumbColor: thumbColor,
          activeColor: thumbColor,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
