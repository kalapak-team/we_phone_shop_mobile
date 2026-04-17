import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class RepairStatusPage extends StatelessWidget {
  final String jobNumber;

  const RepairStatusPage({super.key, required this.jobNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Repair Status'),
        backgroundColor: AppColors.surface,
      ),
      body: Center(
        child: Text(
          'Job #$jobNumber',
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 18),
        ),
      ),
    );
  }
}
