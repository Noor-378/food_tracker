import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';
import '../food_form_steps.dart';

class StepContent extends StatefulWidget {
  const StepContent({super.key});

  @override
  State<StepContent> createState() => _StepContentState();
}

class _StepContentState extends State<StepContent> {
  static const double _swipeDistance = 64;
  static const Duration _swipeTime = Duration(milliseconds: 700);

  Offset? _start;
  Duration? _startTime;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.stepId,
      builder: (controller) {
        final child = switch (controller.step) {
          FoodFormStep.basic => const BasicStep(),
          FoodFormStep.nutrition => const NutritionStep(),
          FoodFormStep.portion => const PortionStep(),
          FoodFormStep.details => const DetailsStep(),
        };
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final current = ValueKey(controller.step);
        return Listener(
          key: const ValueKey('food_form_swipe'),
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            _start = event.position;
            _startTime = event.timeStamp;
          },
          onPointerCancel: (_) => _start = null,
          onPointerUp: (event) => _onPointerUp(controller, event, isRtl),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (widget, animation) {
              if (widget.key != current) {
                return FadeTransition(opacity: animation, child: widget);
              }
              final side = controller.stepDirection * (isRtl ? -1.0 : 1.0);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                            begin: Offset(0.25 * side, 0),
                            end: Offset.zero,
                          )
                          .chain(CurveTween(curve: Curves.easeOutCubic))
                          .animate(animation),
                  child: widget,
                ),
              );
            },
            child: Form(
              key: current,
              autovalidateMode: controller.showErrors
                  ? AutovalidateMode.always
                  : AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [child],
              ),
            ),
          ),
        );
      },
    );
  }

  void _onPointerUp(
    FoodFormController controller,
    PointerUpEvent event,
    bool isRtl,
  ) {
    final start = _start;
    final startTime = _startTime;
    _start = null;
    if (start == null || startTime == null) return;
    final delta = event.position - start;
    if (delta.dx.abs() < _swipeDistance ||
        delta.dx.abs() < delta.dy.abs() * 2) {
      return;
    }
    if (event.timeStamp - startTime > _swipeTime) return;
    final forward = isRtl ? delta.dx > 0 : delta.dx < 0;
    FocusManager.instance.primaryFocus?.unfocus();
    if (forward) {
      controller.next();
    } else {
      controller.back();
    }
  }
}
