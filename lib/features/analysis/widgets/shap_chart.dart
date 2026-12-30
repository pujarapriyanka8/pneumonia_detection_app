import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/prediction_response.dart';

class ShapChart extends StatelessWidget {
  const ShapChart({super.key, required this.shap});
  final DemographicShap shap;
  String signed(double value) => '${value >= 0 ? '+' : ''}${value.toStringAsFixed(5)}';

  @override
  Widget build(BuildContext context) {
    final maximum = shap.values.fold<double>(0, (a, b) => math.max(a, b.abs()));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Feature contributions (logit units)', style: TextStyle(fontSize: 13)),
      const SizedBox(height: 14),
      for (var i = 0; i < shap.values.length; i++) ...[
        Row(children: [
          Expanded(child: Text(shap.featureNames[i])),
          Text(signed(shap.values[i]), style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 6),
        LayoutBuilder(builder: (context, constraints) {
          final half = constraints.maxWidth / 2;
          final value = shap.values[i];
          final width = maximum == 0 ? 0.0 : half * value.abs() / maximum;
          return SizedBox(height: 25, child: Stack(children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
              color: AppColors.canvas, borderRadius: BorderRadius.circular(6)))),
            Positioned(left: half, top: 0, bottom: 0,
              child: Container(width: 1, color: AppColors.ink)),
            Positioned(left: value >= 0 ? half : half - width, top: 4, bottom: 4,
              child: Container(width: width, decoration: BoxDecoration(
                color: value >= 0 ? AppColors.positive : AppColors.negative,
                borderRadius: BorderRadius.circular(4)))),
          ]));
        }),
        const SizedBox(height: 12),
      ],
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Decreases logit', style: TextStyle(fontSize: 11, color: AppColors.negative)),
        Text('0', style: TextStyle(fontSize: 11)),
        Text('Increases logit', style: TextStyle(fontSize: 11, color: AppColors.positive)),
      ]),
    ]);
  }
}
