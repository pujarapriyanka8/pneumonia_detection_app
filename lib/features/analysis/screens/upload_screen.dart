import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api.dart';
import '../../../core/theme/app_theme.dart';

import '../../../core/utils/api_constants.dart';
import '../bloc/prediction_bloc.dart';
import '../widgets/research_card.dart';
import 'result_screen.dart';

const modelNames = {
  'M1': 'DenseNet121 · Image only',
  'M2': 'DenseNet121 · Image + demographics',
  'M3': 'ResNet50 · Image only',
  'M4': 'ResNet50 · Image + demographics',
};

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() =>
      _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _ageController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  Uint8List? _image;

  String _filename = '';

  String _model = 'M2';

  String? _sex;

  String? _imageError;

  bool _gradcam = true;

  bool _shap = true;

  bool get isCombinedModel =>
      _model == 'M2' || _model == 'M4';

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  // Select prepared chest X-ray image

  Future<void> pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png'],
        withData: true,
      );

      if (!mounted || result == null) return;

      final file = result.files.single;

      final bytes = file.bytes;

      final error = bytes == null
          ? 'Unable to read image.'
          : validatePreparedPng(bytes);

      setState(() {
        _image = error == null ? bytes : null;

        _filename = error == null ? file.name : '';

        _imageError = error;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _imageError = 'Image selection failed: $error';
        });
      }
    }
  }

  // Submit prediction request

  void submit() {
    FocusScope.of(context).unfocus();

    final formValid =
        _formKey.currentState?.validate() ?? false;

    if (_image == null) {
      setState(() {
        _imageError = 'Select a prepared dataset PNG.';
      });
    }

    if (!formValid || _image == null) return;

    context.read<PredictionBloc>().add(
      AnalysisRequested(
        url: ApiConstants.baseUrl,

        image: _image!,

        filename: _filename,

        model: _model,

        age: isCombinedModel
            ? double.tryParse(
          _ageController.text.trim(),
        )
            : null,

        sex: isCombinedModel ? _sex : null,

        gradcam: _gradcam,

        shap: isCombinedModel && _shap,
      ),
    );
  }

  // Section heading

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Text(
        title,

        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }

  // Image upload card

  Widget buildImageCard(bool busy) {
    return ResearchCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          sectionTitle('Chest X-ray image'),

          GestureDetector(
            onTap: busy ? null : pickImage,

            child: Container(
              width: double.infinity,

              decoration: BoxDecoration(
                color: AppColors.canvas,

                borderRadius: BorderRadius.circular(16),
              ),

              child: _image == null
                  ? const Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 12,
                ),

                child: Column(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 44,
                      color: AppColors.teal,
                    ),

                    SizedBox(height: 12),

                    Text(
                      'Select dataset image',

                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      '224 × 224 PNG · Maximum 8 MB',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(16),

                child: Image.memory(
                  _image!,

                  height: 210,

                  fit: BoxFit.contain,

                  errorBuilder: (_, __, ___) {
                    return const Center(
                      child: Text(
                        'Image preview unavailable',
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          if (_filename.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),

              child: Text(
                _filename,

                overflow: TextOverflow.ellipsis,
              ),
            ),

          if (_imageError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),

              child: Text(
                _imageError!,

                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),

          if (_image != null)
            TextButton.icon(
              onPressed: busy ? null : pickImage,

              icon: const Icon(Icons.swap_horiz),

              label: const Text('Change image'),
            ),
        ],
      ),
    );
  }

  // Model configuration card

  Widget buildModelCard(bool busy) {
    return ResearchCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          sectionTitle('Model configuration'),

          DropdownButtonFormField<String>(
            initialValue: _model,

            isExpanded: true,

            decoration: const InputDecoration(
              labelText: 'Select model',

              prefixIcon: Icon(Icons.layers_outlined),
            ),

            items: modelNames.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,

                child: Text(
                  '${entry.key} · ${entry.value}',

                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),

            onChanged: busy
                ? null
                : (value) {
              if (value == null) return;

              setState(() {
                _model = value;
              });
            },
          ),

          const SizedBox(height: 16),

          if (isCombinedModel) ...[
            sectionTitle('Demographic information'),

            // Age input

            TextFormField(
              controller: _ageController,

              enabled: !busy,

              keyboardType:
              const TextInputType.numberWithOptions(
                decimal: true,
              ),

              decoration: const InputDecoration(
                labelText: 'Age (years)',

                hintText: 'Enter age',

                helperText: 'Leave blank if unavailable.',

                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }

                final age = double.tryParse(value.trim());

                if (age == null ||
                    !age.isFinite ||
                    age < 0 ||
                    age > 120) {
                  return 'Enter a valid age from 0 to 120.';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            // Recorded sex input

            DropdownButtonFormField<String>(
              initialValue: _sex,

              decoration: const InputDecoration(
                labelText: 'Recorded sex',

                prefixIcon: Icon(Icons.person_outline),
              ),

              items: const [
                DropdownMenuItem(
                  value: 'F',

                  child: Text('Female (F)'),
                ),

                DropdownMenuItem(
                  value: 'M',

                  child: Text('Male (M)'),
                ),
              ],

              onChanged: busy
                  ? null
                  : (value) {
                setState(() {
                  _sex = value;
                });
              },

              validator: (value) {
                if (isCombinedModel && value == null) {
                  return 'Select recorded sex.';
                }

                return null;
              },
            ),
          ] else ...[
            const Text(
              'Image-only model — demographic inputs are not used.',

              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Explainability options

  Widget buildExplanationCard(bool busy) {
    return ResearchCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          sectionTitle('Explainability'),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,

            value: _gradcam,

            title: const Text(
              'Grad-CAM',

              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            subtitle: const Text(
              'Visualise image activation regions',
            ),

            secondary: const Icon(
              Icons.local_fire_department_outlined,

              color: AppColors.teal,
            ),

            onChanged: busy
                ? null
                : (value) {
              setState(() {
                _gradcam = value;
              });
            },
          ),

          if (isCombinedModel) ...[
            const Divider(),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,

              value: _shap,

              title: const Text(
                'Demographic SHAP',

                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),

              subtitle: const Text(
                'Age and recorded sex contributions',
              ),

              secondary: const Icon(
                Icons.bar_chart_rounded,

                color: AppColors.teal,
              ),

              onChanged: busy
                  ? null
                  : (value) {
                setState(() {
                  _shap = value;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  // Main screen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.monitor_heart_outlined,
              color: AppColors.teal,
            ),

            SizedBox(width: 10),

            Text(
              'Opacity Research',

              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),

      body: BlocConsumer<PredictionBloc, PredictionState>(
        listener: (context, state) {
          if (state is PredictionSucceeded) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ResultScreen(
                  result: state.result,
                  request: state.request,
                ),
              ),
            );
          }
        },

        builder: (context, state) {
          final busy = state is PredictionBusy;

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 650,
                ),

                child: Form(
                  key: _formKey,

                  child: ListView(
                    padding: const EdgeInsets.all(20),

                    children: [
                      Text(
                        'Chest X-ray analysis',

                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                          color: AppColors.ink,

                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Research demonstration using the RSNA dataset.',
                      ),

                      const SizedBox(height: 20),

                      // Chest X-ray selection

                      buildImageCard(busy),

                      const SizedBox(height: 14),

                      // Model and demographics

                      buildModelCard(busy),

                      const SizedBox(height: 14),

                      // Grad-CAM and SHAP

                      buildExplanationCard(busy),

                      const SizedBox(height: 18),

                      // Error response

                      if (state is PredictionFailed)
                        Container(
                          margin: const EdgeInsets.only(
                            bottom: 14,
                          ),

                          padding: const EdgeInsets.all(12),

                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .errorContainer,

                            borderRadius:
                            BorderRadius.circular(12),
                          ),

                          child: Text(
                            state.message,

                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                          ),
                        ),

                      // Analyse button

                      FilledButton.icon(
                        onPressed: busy ? null : submit,

                        icon: busy
                            ? const SizedBox(
                          width: 18,
                          height: 18,

                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(
                          Icons.analytics_outlined,
                        ),

                        label: Text(
                          state is PredictionBusy
                              ? 'Analysing...'
                              : 'Analyse chest X-ray',
                        ),
                      ),

                      const SizedBox(height: 14),


                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}