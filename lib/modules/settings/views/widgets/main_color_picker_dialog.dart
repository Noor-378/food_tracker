import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import 'color_slider_row.dart';

class MainColorPickerDialog extends StatefulWidget {
  const MainColorPickerDialog({super.key, required this.initial});

  final Color initial;

  static String hexOf(Color color) =>
      (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  static Color? parseHex(String value) {
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)) return null;
    return Color(0xFF000000 | int.parse(value, radix: 16));
  }

  @override
  State<MainColorPickerDialog> createState() => _MainColorPickerDialogState();
}

class _MainColorPickerDialogState extends State<MainColorPickerDialog> {
  late HSVColor _hsv;
  late final TextEditingController _hex;

  Color get _color => _hsv.toColor();

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initial.withAlpha(0xFF));
    _hex = TextEditingController(text: MainColorPickerDialog.hexOf(_color));
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _setHsv(HSVColor value) {
    setState(() => _hsv = value);
    _hex.text = MainColorPickerDialog.hexOf(_color);
  }

  void _onHexChanged(String value) {
    final parsed = MainColorPickerDialog.parseHex(value);
    if (parsed == null) return;
    setState(() => _hsv = HSVColor.fromColor(parsed));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _color;
    final scheme = ColorScheme.fromSeed(seedColor: color, brightness: theme.brightness);
    final hueStops = [for (var hue = 0.0; hue <= 360; hue += 60) HSVColor.fromAHSV(1, hue, 1, 1).toColor()];
    return AlertDialog(
      title: Text('main_color_picker_title'.tr),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    key: const ValueKey('main_color_picker_preview'),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('main_color_preview'.tr, style: theme.textTheme.labelMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final tone in [scheme.primary, scheme.primaryContainer, scheme.secondary, scheme.tertiary])
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: tone,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ColorSliderRow(
                sliderKey: const ValueKey('main_color_hue'),
                label: 'main_color_hue'.tr,
                value: _hsv.hue,
                max: 360,
                gradient: hueStops,
                thumbColor: color,
                onChanged: (value) => _setHsv(_hsv.withHue(value)),
              ),
              ColorSliderRow(
                sliderKey: const ValueKey('main_color_saturation'),
                label: 'main_color_saturation'.tr,
                value: _hsv.saturation,
                max: 1,
                gradient: [
                  _hsv.withSaturation(0).toColor(),
                  _hsv.withSaturation(1).toColor(),
                ],
                thumbColor: color,
                onChanged: (value) => _setHsv(_hsv.withSaturation(value)),
              ),
              ColorSliderRow(
                sliderKey: const ValueKey('main_color_brightness'),
                label: 'main_color_brightness'.tr,
                value: _hsv.value,
                max: 1,
                gradient: [
                  _hsv.withValue(0).toColor(),
                  _hsv.withValue(1).toColor(),
                ],
                thumbColor: color,
                onChanged: (value) => _setHsv(_hsv.withValue(value)),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const ValueKey('main_color_hex'),
                controller: _hex,
                textDirection: TextDirection.ltr,
                maxLength: 6,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]'))],
                decoration: InputDecoration(
                  labelText: 'main_color_hex'.tr,
                  prefixText: '#',
                  counterText: '',
                ),
                onChanged: _onHexChanged,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('action_cancel'.tr),
        ),
        FilledButton(
          key: const ValueKey('main_color_picker_save'),
          onPressed: () => Navigator.of(context).pop(color),
          child: Text('action_save'.tr),
        ),
      ],
    );
  }
}
