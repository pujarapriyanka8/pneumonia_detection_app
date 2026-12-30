import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/prediction_repository.dart';
import '../models/prediction_response.dart';

sealed class PredictionEvent {}
class HealthRequested extends PredictionEvent {
  HealthRequested(this.url);
  final String url;
}
class AnalysisRequested extends PredictionEvent {
  AnalysisRequested({required this.url, required this.image, required this.filename,
    required this.model, this.age, this.sex, required this.gradcam, required this.shap});
  final String url, filename, model;
  final Uint8List image;
  final double? age;
  final String? sex;
  final bool gradcam, shap;
}

sealed class PredictionState {}
class PredictionInitial extends PredictionState {}
class PredictionBusy extends PredictionState {
  PredictionBusy(this.message);
  final String message;
}
class HealthPassed extends PredictionState {}
class PredictionFailed extends PredictionState {
  PredictionFailed(this.message);
  final String message;
}
class PredictionSucceeded extends PredictionState {
  PredictionSucceeded(this.result, this.request);
  final PredictionResponse result;
  final AnalysisRequested request;
}

class PredictionBloc extends Bloc<PredictionEvent, PredictionState> {
  PredictionBloc(this.repository) : super(PredictionInitial()) {
    on<HealthRequested>((event, emit) async {
      if (state is PredictionBusy) return;
      emit(PredictionBusy('Checking local server…'));
      try {
        await repository.checkHealth(event.url);
        emit(HealthPassed());
      } catch (error) {
        emit(PredictionFailed(error.toString()));
      }
    });
    on<AnalysisRequested>((event, emit) async {
      if (state is PredictionBusy) return;
      emit(PredictionBusy('Generating prediction and explanations…'));
      try {
        final result = await repository.predict(url: event.url, image: event.image,
          filename: event.filename, model: event.model, age: event.age, sex: event.sex,
          gradcam: event.gradcam, shap: event.shap);
        emit(PredictionSucceeded(result, event));
      } catch (error) {
        emit(PredictionFailed(error.toString()));
      }
    });
  }
  final PredictionRepository repository;
}
