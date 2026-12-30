import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../bloc/prediction_bloc.dart';
import '../models/prediction_response.dart';
import '../widgets/research_card.dart';
import '../widgets/shap_chart.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result, required this.request});
  final PredictionResponse result;
  final AnalysisRequested request;

  Widget metric(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label)),
      Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700))),
    ]),
  );
  Widget heading(String label) => Text(label, style: const TextStyle(
    fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink));
  @override
  Widget build(BuildContext context) {
    final shap = result.shap;
    final positive = result.target == 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Analysis results')),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          ResearchCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Model classification', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(children: [
              Icon(positive ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: AppColors.teal, size: 32),
              const SizedBox(width: 10),
              Expanded(child: Text(result.classification, style: const TextStyle(
                fontSize: 23, fontWeight: FontWeight.w800, color: AppColors.ink))),
            ]),
            const SizedBox(height: 16),
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
              color: AppColors.canvas, borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                metric('Positive-class score', result.score.toStringAsFixed(6)),
                metric('Validation threshold', result.threshold.toStringAsFixed(6)),
                LayoutBuilder(builder: (context, c) => SizedBox(height: 20, child: Stack(children: [
                  Positioned.fill(child: Align(alignment: Alignment.centerLeft,
                    child: Container(height: 8, decoration: BoxDecoration(color: AppColors.line,
                      borderRadius: BorderRadius.circular(5))))),
                  Positioned(left: 0, top: 6, child: Container(width: c.maxWidth * result.score,
                    height: 8, decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(5)))),
                  Positioned(left: (c.maxWidth - 2) * result.threshold,
                    top: 0, bottom: 0, child: Container(width: 2, color: AppColors.ink)),
                ]))),
                const Text('Bar: model score · Marker: threshold', style: TextStyle(fontSize: 11)),
              ])),
            const SizedBox(height: 10),
            metric('Model', result.model),
            metric('Partition / seed', '${result.protocol.replaceAll('_','/')} / ${result.seed}'),
            if (result.usesDemographics) ...[
              metric('Entered age', request.age == null ? 'Unavailable' : request.age.toString()),
              metric('Recorded sex', request.sex ?? 'Unavailable'),
              if (result.ageImputed == true) const Text('Age imputed using training median.'),
            ],
            const SizedBox(height: 8),
            const Text('The score is not a calibrated clinical probability.', style: TextStyle(fontSize: 12)),
          ])),
          const SizedBox(height: 14),
          ResearchCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            heading('Grad-CAM explanation'), const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(children: [
                AspectRatio(aspectRatio: 1, child: Image.memory(request.image, fit: BoxFit.contain)),
                const SizedBox(height: 6), const Text('Input X-ray', style: TextStyle(fontSize: 12)),
              ])),
              const SizedBox(width: 10),
              Expanded(child: Column(children: [
                AspectRatio(aspectRatio: 1, child: result.gradcam == null
                  ? const Center(child: Text('Not requested', textAlign: TextAlign.center))
                  : Image.memory(result.gradcam!, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(child: Text('Invalid heatmap')))),
                const SizedBox(height: 6), const Text('Activation overlay', style: TextStyle(fontSize: 12)),
              ])),
            ]),
            if (result.zeroHeatmap == true) const Text('Zero activation map returned.'),
            const SizedBox(height: 8),
          const Text(
            'Grad-CAM highlights image regions associated with '
                'the positive-class prediction. It does not confirm '
                'the location of pulmonary opacity.',
            style: TextStyle(fontSize: 12),
          ),
          ])),
          if (shap != null) ...[
            const SizedBox(height: 14),
            ResearchCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              heading('Demographic SHAP'), const SizedBox(height: 12),
              ShapChart(shap: shap), const Divider(height: 28),
              metric('Baseline logit', shap.baseValue.toStringAsFixed(6)),
              metric('Model logit', shap.modelLogit.toStringAsFixed(6)),
              metric('Additivity error', shap.additivityError.toStringAsExponential(2)),
              metric('Training background', '${shap.backgroundPatients} patients'),
              const SizedBox(height: 6),
              const Text('Image held fixed; contributions are relative to the training background, not causal effects.',
                style: TextStyle(fontSize: 12)),
            ])),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back), label: const Text('Return to analysis')),
          const SizedBox(height: 12),
          const Text(
            'Research demonstration only. Not intended for '
                'clinical diagnosis or decision-making.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),        ]),
      ))),
    );
  }
}
