import 'dart:convert';
import 'dart:typed_data';

class DemographicShap {
  const DemographicShap({
    required this.baseValue, required this.values, required this.modelLogit,
    required this.additivityError, required this.featureNames,
    required this.backgroundPatients, required this.note,
  });
  final double baseValue, modelLogit, additivityError;
  final List<double> values;
  final List<String> featureNames;
  final int backgroundPatients;
  final String note;

  factory DemographicShap.fromJson(Map<String, dynamic> json) {
    final values = (json['values'] as List).map((e) => (e as num).toDouble()).toList();
    final names = (json['feature_names'] as List).cast<String>();
    if (values.length != names.length || values.length != 2 ||
        values.any((v) => !v.isFinite)) {
      throw const FormatException('Unexpected SHAP data.');
    }
    return DemographicShap(
      baseValue: (json['base_value'] as num).toDouble(), values: values,
      modelLogit: (json['model_logit'] as num).toDouble(),
      additivityError: (json['additivity_error'] as num).toDouble(),
      featureNames: names, backgroundPatients: json['background_patients'] as int,
      note: json['note'] as String? ?? '',
    );
  }
}

class PredictionResponse {
  const PredictionResponse({
    required this.model, required this.seed, required this.protocol,
    required this.score, required this.threshold, required this.target,
    required this.classification, required this.usesDemographics,
    required this.ageImputed, required this.gradcam, required this.zeroHeatmap,
    required this.shap, required this.note,
  });
  final String model, protocol, classification, note;
  final int seed, target;
  final double score, threshold;
  final bool usesDemographics;
  final bool? ageImputed, zeroHeatmap;
  final Uint8List? gradcam;
  final DemographicShap? shap;

  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    final image = json['gradcam_overlay_base64'] as String?;
    final explanation = json['demographic_shap'];
    final score = (json['positive_score'] as num).toDouble();
    final threshold = (json['threshold'] as num).toDouble();
    final target = json['predicted_target'] as int;
    if (!score.isFinite || !threshold.isFinite || score < 0 || score > 1 ||
        threshold < 0 || threshold > 1 || target != (score >= threshold ? 1 : 0)) {
      throw const FormatException('Invalid classification response.');
    }
    return PredictionResponse(
      model: json['model'] as String, seed: json['seed'] as int,
      protocol: json['protocol'] as String, score: score, threshold: threshold,
      target: target, classification: json['classification'] as String,
      usesDemographics: json['uses_demographics'] as bool,
      ageImputed: json['age_imputed'] as bool?,
      gradcam: image == null || image.isEmpty ? null : base64Decode(image),
      zeroHeatmap: json['zero_heatmap'] as bool?,
      shap: explanation == null ? null : DemographicShap.fromJson(
        Map<String, dynamic>.from(explanation as Map)),
      note: json['note'] as String? ?? '',
    );
  }
}
