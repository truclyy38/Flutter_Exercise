import 'package:flutter/material.dart';

import '../../theme/colors_theme.dart';

class CircularCheckbox extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  const CircularCheckbox(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Checkbox(
        activeColor: Colors.transparent,
        checkColor: AppColors.complete,
        shape: const CircleBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
              width: 1.0,
              color: value == true ? AppColors.complete : AppColors.neutral50),
        ),
        value: value,
        onChanged: onChanged);
  }
}
