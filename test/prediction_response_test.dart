import 'package:flutter_test/flutter_test.dart';
import 'package:rsna_research_app/features/analysis/models/prediction_response.dart';

void main() {
  test('Parses synthetic combined-model response with logit SHAP', () {
    // Synthetic fixture only; not dissertation experimental results.
    final response = PredictionResponse.fromJson({
      'model':'M2','seed':42,'protocol':'60_30_10',
      'positive_score':0.2,'threshold':0.7,'predicted_target':0,
      'classification':'Negative lung-opacity classification',
      'uses_demographics':true,'age_imputed':false,'zero_heatmap':null,
      'gradcam_overlay_base64':null,
      'demographic_shap':{
        'base_value':-1.5,'values':[0.2,-0.1],'model_logit':-1.4,
        'additivity_error':0,'feature_names':['Scaled age','Recorded sex'],
        'background_patients':100,
      },
    });
    expect(response.target, 0);
    expect(response.shap!.values, [0.2,-0.1]);
    expect(response.gradcam, isNull);
  });
  test('Inconsistent decision is rejected', () {
    expect(() => PredictionResponse.fromJson({
      'positive_score':0.8,'threshold':0.7,'predicted_target':0,
    }), throwsFormatException);
  });
}
