import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class OrderTrackingPage extends StatelessWidget {
  final String orderNumber;

  const OrderTrackingPage({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Order Tracking'),
        backgroundColor: AppColors.surface,
      ),
      body: Center(
        child: Text(
          'Tracking Order #$orderNumber',
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 18),
        ),
      ),
    );
  }
}
