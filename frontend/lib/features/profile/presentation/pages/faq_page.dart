import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  static const _faqData = [
    _FaqCategory(
      title: 'Orders & Shipping',
      icon: Icons.local_shipping_outlined,
      color: AppColors.info,
      items: [
        _FaqItem(
          question: 'How do I track my order?',
          answer:
              'Once your order is shipped, you will receive a tracking number via email and SMS. You can also track your order from the "My Orders" section in your profile.',
        ),
        _FaqItem(
          question: 'How long does delivery take?',
          answer:
              'Standard delivery within Phnom Penh takes 1-2 business days. For provinces, delivery typically takes 3-5 business days. Express delivery is available for select areas.',
        ),
        _FaqItem(
          question: 'Do you offer free shipping?',
          answer:
              'Yes! We offer free shipping on orders over \$50. For orders under \$50, a flat shipping fee of \$2.50 applies within Phnom Penh and \$5.00 for provinces.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Returns & Refunds',
      icon: Icons.assignment_return_outlined,
      color: AppColors.warning,
      items: [
        _FaqItem(
          question: 'What is your return policy?',
          answer:
              'We offer a 7-day return policy for all products in their original condition and packaging. Defective items can be returned within 30 days.',
        ),
        _FaqItem(
          question: 'How do I request a refund?',
          answer:
              'To request a refund, go to "My Orders", select the order, and tap "Request Return". Our team will review your request within 24 hours. Refunds are processed within 5-7 business days.',
        ),
        _FaqItem(
          question: 'Can I exchange a product?',
          answer:
              'Yes, exchanges are available within 7 days of delivery. The product must be in its original condition. Visit our store or contact support to arrange an exchange.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Payment',
      icon: Icons.payment_outlined,
      color: AppColors.success,
      items: [
        _FaqItem(
          question: 'What payment methods do you accept?',
          answer:
              'We accept Visa, Mastercard, ABA Pay, Wing, Pi Pay, True Money, and Cash on Delivery (COD). All online payments are secured with SSL encryption.',
        ),
        _FaqItem(
          question: 'Is it safe to pay online?',
          answer:
              'Absolutely! We use industry-standard SSL encryption and never store your credit card details. All transactions are processed through secure payment gateways.',
        ),
        _FaqItem(
          question: 'Do you offer installment plans?',
          answer:
              'Yes, we offer 0% installment plans for 3, 6, and 12 months on select products when you pay with participating bank credit cards.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Warranty & Support',
      icon: Icons.verified_user_outlined,
      color: Color(0xFF8B5CF6),
      items: [
        _FaqItem(
          question: 'What warranty do your products come with?',
          answer:
              'All smartphones come with a 1-year official manufacturer warranty. Accessories have a 6-month warranty. We also offer extended warranty plans for purchase.',
        ),
        _FaqItem(
          question: 'How do I claim warranty?',
          answer:
              'Bring your product to any of our stores along with the original receipt. You can also initiate a warranty claim through the app by going to "My Orders" and selecting "Warranty Claim".',
        ),
        _FaqItem(
          question: 'How can I contact customer support?',
          answer:
              'You can reach us through:\n\u2022 In-app chat (24/7)\n\u2022 Phone: +855 12 000 001 (8AM-8PM)\n\u2022 Email: support@wephoneshop.com\n\u2022 Visit any of our stores',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Account',
      icon: Icons.person_outline,
      color: AppColors.error,
      items: [
        _FaqItem(
          question: 'How do I create an account?',
          answer:
              'Tap "Sign Up" on the login screen and fill in your details. You can also sign up using your Google or Facebook account for a quicker registration.',
        ),
        _FaqItem(
          question: 'I forgot my password. What should I do?',
          answer:
              'On the login screen, tap "Forgot Password" and enter your registered email. We will send you a password reset link. The link expires in 30 minutes.',
        ),
        _FaqItem(
          question: 'How do I delete my account?',
          answer:
              'Go to Settings > Data & Storage > Delete Account. Please note this action is permanent and all your data will be deleted. We recommend downloading your data first.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('FAQ'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          // ── Header ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A1A2E), AppColors.background],
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border, width: 2),
                  ),
                  child: const Icon(
                    Icons.help_outline,
                    size: 30,
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(height: 16),
                Text('How can we help?', style: AppTextStyles.h2),
                const SizedBox(height: 8),
                Text(
                  'Find answers to frequently asked questions below',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // ── FAQ Categories ──
          ..._faqData.map((category) => _buildCategory(category)),

          // ── Still need help? ──
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.info.withValues(alpha: 0.15),
                    AppColors.info.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.headset_mic_outlined,
                    size: 36,
                    color: AppColors.info,
                  ),
                  const SizedBox(height: 12),
                  Text('Still need help?', style: AppTextStyles.h3),
                  const SizedBox(height: 6),
                  Text(
                    'Our support team is available 24/7',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Live chat — Coming soon!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_outlined, size: 18),
                      label: const Text('Start Live Chat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.info,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCategory(_FaqCategory category) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Theme(
          data: ThemeData(
            dividerColor: Colors.transparent,
            splashColor: Colors.transparent,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: category.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        category.icon,
                        color: category.color,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      category.title,
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              ...category.items.map(
                (item) => ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  title: Text(
                    item.question,
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  iconColor: AppColors.textHint,
                  collapsedIconColor: AppColors.textHint,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item.answer,
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<_FaqItem> items;

  const _FaqCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}
