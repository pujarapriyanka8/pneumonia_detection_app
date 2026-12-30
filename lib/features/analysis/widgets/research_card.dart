import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ResearchCard extends StatelessWidget {
  const ResearchCard({super.key, required this.child, this.padding = 16});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(color: Colors.white,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(20)),
    child: child,
  );
}
