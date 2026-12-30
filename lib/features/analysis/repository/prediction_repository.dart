import 'dart:typed_data';
import '../../../core/network/api.dart';
import '../models/prediction_response.dart';

class PredictionRepository {
  Future<void> checkHealth(String url) async {
    final api = ResearchApi(url);
    try {
      final result = await api.health();
      final files = result['files_available'];
      if (result['status'] != 'running' || files is! Map ||
          files.values.any((value) => value != true)) {
        throw Exception('Server reached; model files are missing.');
      }
    } finally { api.close(); }
  }

  Future<PredictionResponse> predict({
    required String url, required Uint8List image, required String filename,
    required String model, double? age, String? sex,
    required bool gradcam, required bool shap,
  }) async {
    final api = ResearchApi(url);
    try {
      final result = await api.predict(bytes: image, filename: filename, model: model,
        age: age, sex: sex, gradcam: gradcam, shap: shap);
      final parsed = PredictionResponse.fromJson(result);
      if (parsed.model != model || parsed.seed != 42 || parsed.protocol != '60_30_10') {
        throw const FormatException('Unexpected model or experiment returned.');
      }
      return parsed;
    } finally { api.close(); }
  }
}
