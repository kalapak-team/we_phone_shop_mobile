import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('About'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          // ── Hero ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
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
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.info.withValues(alpha: 0.2),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.phone_iphone,
                    size: 44,
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(height: 20),
                Text('We Phone Shop', style: AppTextStyles.h1),
                const SizedBox(height: 6),
                Text(
                  'Version 1.0.0',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Latest Version',
                    style: TextStyle(color: AppColors.success, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          // ── Description ──
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'About Us',
                        style: AppTextStyles.h3.copyWith(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We Phone Shop is Cambodia\'s premier destination for smartphones and accessories. '
                    'We bring you the latest devices from top global brands at competitive prices, '
                    'with trusted warranty and exceptional customer service.',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Stats ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildStatCard(
                  '10K+',
                  'Happy\nCustomers',
                  Icons.people_outline,
                  AppColors.info,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  '500+',
                  'Products\nAvailable',
                  Icons.inventory_2_outlined,
                  AppColors.success,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  '50+',
                  'Brand\nPartners',
                  Icons.handshake_outlined,
                  AppColors.warning,
                ),
              ],
            ),
          ),

          // ── Team ──
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionLabel('OUR TEAM'),
                const SizedBox(height: 12),
                _buildTeamMember(
                  name: 'Sok Dara',
                  role: 'Founder & CEO',
                  icon: Icons.person,
                  color: AppColors.info,
                ),
                const SizedBox(height: 8),
                _buildTeamMember(
                  name: 'Chan Sophea',
                  role: 'Head of Operations',
                  icon: Icons.person,
                  color: AppColors.success,
                ),
                const SizedBox(height: 8),
                _buildTeamMember(
                  name: 'Vann Piseth',
                  role: 'Lead Developer',
                  icon: Icons.person,
                  color: AppColors.warning,
                ),
              ],
            ),
          ),

          // ── Contact ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel('CONTACT US'),
                  const SizedBox(height: 16),
                  _buildContactRow(
                    Icons.location_on_outlined,
                    'Phnom Penh, Cambodia',
                  ),
                  const SizedBox(height: 12),
                  _buildContactRow(
                    Icons.email_outlined,
                    'support@wephoneshop.com',
                  ),
                  const SizedBox(height: 12),
                  _buildContactRow(Icons.phone_outlined, '+855 12 000 001'),
                  const SizedBox(height: 12),
                  _buildContactRow(
                    Icons.language_outlined,
                    'www.wephoneshop.com',
                  ),
                ],
              ),
            ),
          ),

          // ── Social ──
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildSectionLabel('FOLLOW US'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialButton(
                      Icons.facebook,
                      'Facebook',
                      const Color(0xFF1877F2),
                    ),
                    const SizedBox(width: 16),
                    _buildSocialButton(
                      Icons.camera_alt_outlined,
                      'Instagram',
                      const Color(0xFFE4405F),
                    ),
                    const SizedBox(width: 16),
                    _buildSocialButton(
                      Icons.play_circle_outline,
                      'YouTube',
                      const Color(0xFFFF0000),
                    ),
                    const SizedBox(width: 16),
                    _buildSocialButton(
                      Icons.telegram,
                      'Telegram',
                      const Color(0xFF0088CC),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Legal ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildLegalRow('Terms of Service'),
                  const Divider(color: AppColors.divider, height: 1),
                  _buildLegalRow('Privacy Policy'),
                  const Divider(color: AppColors.divider, height: 1),
                  _buildLegalRow('Open Source Licenses'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
          Center(
            child: Column(
              children: [
                Text(
                  'Made with \u2764 in Cambodia',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\u00A9 2024 We Phone Shop. All rights reserved.',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textHint,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value, style: AppTextStyles.h3.copyWith(color: color)),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: AppTextStyles.caption.copyWith(
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildTeamMember({
    required String name,
    required String role,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                role,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textHint),
        const SizedBox(width: 12),
        Text(
          text,
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSocialButton(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildLegalRow(String title) {
    return ListTile(
      dense: true,
      title: Text(
        title,
        style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.textHint,
        size: 20,
      ),
      onTap: () {},
    );
  }
}
