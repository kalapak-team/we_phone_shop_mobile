import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final notifications = state is ProfileLoaded
              ? state.notificationSettings
              : <String, bool>{};

          return ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              // ── Notifications ──
              _buildSectionHeader('NOTIFICATIONS'),
              _buildSwitchTile(
                context: context,
                icon: Icons.notifications_active_outlined,
                iconColor: AppColors.info,
                title: 'Push Notifications',
                subtitle: 'Receive push notifications on your device',
                value: notifications['push'] ?? true,
                onChanged: (v) => context.read<ProfileBloc>().add(
                  ProfileToggleNotification(key: 'push', value: v),
                ),
              ),
              _buildDivider(),
              _buildSwitchTile(
                context: context,
                icon: Icons.email_outlined,
                iconColor: AppColors.warning,
                title: 'Email Notifications',
                subtitle: 'Receive order updates via email',
                value: notifications['email'] ?? true,
                onChanged: (v) => context.read<ProfileBloc>().add(
                  ProfileToggleNotification(key: 'email', value: v),
                ),
              ),
              _buildDivider(),
              _buildSwitchTile(
                context: context,
                icon: Icons.sms_outlined,
                iconColor: AppColors.success,
                title: 'SMS Notifications',
                subtitle: 'Get SMS alerts for delivery updates',
                value: notifications['sms'] ?? false,
                onChanged: (v) => context.read<ProfileBloc>().add(
                  ProfileToggleNotification(key: 'sms', value: v),
                ),
              ),
              _buildDivider(),
              _buildSwitchTile(
                context: context,
                icon: Icons.local_offer_outlined,
                iconColor: AppColors.error,
                title: 'Promotions & Offers',
                subtitle: 'Receive special deals and discounts',
                value: notifications['promotions'] ?? true,
                onChanged: (v) => context.read<ProfileBloc>().add(
                  ProfileToggleNotification(key: 'promotions', value: v),
                ),
              ),
              _buildDivider(),
              _buildSwitchTile(
                context: context,
                icon: Icons.local_shipping_outlined,
                iconColor: Color(0xFF8B5CF6),
                title: 'Order Updates',
                subtitle: 'Track your order status in real-time',
                value: notifications['orderUpdates'] ?? true,
                onChanged: (v) => context.read<ProfileBloc>().add(
                  ProfileToggleNotification(key: 'orderUpdates', value: v),
                ),
              ),

              // ── Privacy ──
              _buildSectionHeader('PRIVACY & SECURITY'),
              _buildActionTile(
                icon: Icons.fingerprint,
                iconColor: AppColors.info,
                title: 'Biometric Login',
                subtitle: 'Use fingerprint or face to log in',
                trailing: _buildChip('Coming Soon'),
              ),
              _buildDivider(),
              _buildActionTile(
                icon: Icons.security_outlined,
                iconColor: AppColors.success,
                title: 'Two-Factor Authentication',
                subtitle: 'Add an extra layer of security',
                trailing: _buildChip('Coming Soon'),
              ),
              _buildDivider(),
              _buildActionTile(
                icon: Icons.visibility_off_outlined,
                iconColor: AppColors.warning,
                title: 'Privacy Mode',
                subtitle: 'Hide personal info from other users',
                trailing: _buildChip('Coming Soon'),
              ),

              // ── Data ──
              _buildSectionHeader('DATA & STORAGE'),
              _buildActionTile(
                icon: Icons.cached_outlined,
                iconColor: AppColors.info,
                title: 'Clear Cache',
                subtitle: 'Free up storage space',
                onTap: () => _showClearCacheDialog(context),
              ),
              _buildDivider(),
              _buildActionTile(
                icon: Icons.download_outlined,
                iconColor: AppColors.success,
                title: 'Download My Data',
                subtitle: 'Request a copy of your personal data',
                trailing: _buildChip('Coming Soon'),
              ),
              _buildDivider(),
              _buildActionTile(
                icon: Icons.delete_outline,
                iconColor: AppColors.error,
                title: 'Delete Account',
                subtitle: 'Permanently remove your account and data',
                onTap: () => _showDeleteAccountDialog(context),
              ),

              const SizedBox(height: 32),
              // ── Version ──
              Center(
                child: Column(
                  children: [
                    Text(
                      'We Phone Shop',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Version 1.0.0 (Build 1)',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        title,
        style: AppTextStyles.caption.copyWith(
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      color: AppColors.surface,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w500),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            subtitle,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.info,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      color: AppColors.surface,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w500),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            subtitle,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        trailing:
            trailing ??
            const Icon(
              Icons.chevron_right,
              color: AppColors.textHint,
              size: 22,
            ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      color: AppColors.surface,
      child: const Divider(
        color: AppColors.divider,
        height: 1,
        indent: 76,
        endIndent: 20,
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AppColors.textHint, fontSize: 11),
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Clear Cache', style: AppTextStyles.h3),
        content: Text(
          'This will clear cached images and temporary data. Your account data will not be affected.',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Cache cleared successfully'),
                    ],
                  ),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            },
            child: const Text('Clear', style: TextStyle(color: AppColors.info)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.error,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text('Delete Account', style: AppTextStyles.h3),
          ],
        ),
        content: Text(
          'This action is permanent and cannot be undone. All your data, orders, and reviews will be permanently deleted.',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion — Coming soon!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
