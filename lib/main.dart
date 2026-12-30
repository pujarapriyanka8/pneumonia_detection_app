import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'features/analysis/bloc/prediction_bloc.dart';
import 'features/analysis/repository/prediction_repository.dart';
import 'features/analysis/screens/upload_screen.dart';

void main() => runApp(const ResearchApp());

class ResearchApp extends StatelessWidget {
  const ResearchApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Opacity Research', debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: BlocProvider(
      create: (_) => PredictionBloc(PredictionRepository()),
      child: const UploadScreen(),
    ),
  );
}
