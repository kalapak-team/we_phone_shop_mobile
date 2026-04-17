import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/dialogs/confirm_dialog.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../wishlist/presentation/bloc/wishlist_bloc.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    UserModel? loggedInUser;
    if (authState is AuthAuthenticated) {
      final u = authState.user;
      loggedInUser = UserModel(
        id: u.id,
        fullName: u.fullName,
        email: u.email,
        phone: u.phone,
        avatar: u.avatar,
        role: u.role,
        isVerified: u.isVerified,
        isActive: u.isActive,
        address: u.address,
        city: u.city,
        province: u.province,
        createdAt: u.createdAt,
      );
    }
    context.read<ProfileBloc>().add(ProfileLoadRequested(user: loggedInUser));
  }

  @override
  Widget build(BuildContext context) {
    // Logout navigation is handled by GoRouter's redirect via AuthRouterNotifier.
    // A BlocListener here would cause double-navigation (pushState null errors).
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {},
        buildWhen: (prev, curr) =>
            curr is ProfileLoaded || curr is ProfileInitial,
        builder: (context, state) {
          if (state is ProfileLoaded) {
            return _buildProfileContent(context, state);
          }
          return const Center(
            child: CircularProgressIndicator(color: AppColors.textPrimary),
          );
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, ProfileLoaded state) {
    final user = state.user;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Profile Header ──
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A1A2E), AppColors.background],
              ),
            ),
            child: Column(
              children: [
                // Avatar + Edit
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.info, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.info.withValues(alpha: 0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: user.avatar != null && user.avatar!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: user.avatar!,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Container(
                                  color: AppColors.surfaceAlt,
                                  child: const Icon(
                                    Icons.person,
                                    size: 50,
                                    color: AppColors.textHint,
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Container(
                                  color: AppColors.surfaceAlt,
                                  child: const Icon(
                                    Icons.person,
                                    size: 50,
                                    color: AppColors.textHint,
                                  ),
                                ),
                              )
                            : Container(
                                color: AppColors.surfaceAlt,
                                child: const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: AppColors.textHint,
                                ),
                              ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(RouteNames.editProfile),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.info,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Name + Verified Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        user.fullName,
                        style: AppTextStyles.h2,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.isVerified) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: AppColors.info,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                _RoleBadge(role: user.role),
                const SizedBox(height: 4),
                Text(user.email, style: AppTextStyles.body2),
                if (user.phone != null) ...[
                  const SizedBox(height: 2),
                  Text(user.phone!, style: AppTextStyles.caption),
                ],
                if (user.createdAt != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Member since ${DateFormatter.formatDate(user.createdAt!)}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // ── Stats Row ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildStatCard(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Orders',
                  value: '${state.orderCount}',
                  color: AppColors.info,
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  icon: Icons.favorite_outline,
                  label: 'Wishlist',
                  value: _getWishlistCount(context),
                  color: AppColors.error,
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  icon: Icons.star_outline,
                  label: 'Reviews',
                  value: '${state.reviewCount}',
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  icon: Icons.diamond_outlined,
                  label: 'Points',
                  value: '${state.loyaltyPoints.toInt()}',
                  color: AppColors.gold,
                ),
              ],
            ),
          ),
        ),

        // ── Account Section ──
        SliverToBoxAdapter(
          child: _buildSection(
            title: 'Account',
            items: [
              _MenuItem(
                icon: Icons.person_outline,
                title: 'Edit Profile',
                subtitle: 'Update your personal information',
                onTap: () => context.push(RouteNames.editProfile),
              ),
              _MenuItem(
                icon: Icons.location_on_outlined,
                title: 'My Addresses',
                subtitle: 'Manage delivery addresses',
                onTap: () {
                  HapticFeedback.lightImpact();
                  context.push(RouteNames.myAddresses);
                },
              ),
              _MenuItem(
                icon: Icons.lock_outline,
                title: 'Change Password',
                subtitle: 'Update your password',
                onTap: () => context.push(RouteNames.changePassword),
              ),
            ],
          ),
        ),

        // ── Shopping Section ──
        SliverToBoxAdapter(
          child: _buildSection(
            title: 'Shopping',
            items: [
              _MenuItem(
                icon: Icons.shopping_bag_outlined,
                title: 'My Orders',
                subtitle: 'Track and manage your orders',
                badge: '${state.orderCount}',
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showComingSoon(context, 'My Orders');
                },
              ),
              _MenuItem(
                icon: Icons.favorite_outline,
                title: 'My Wishlist',
                subtitle: 'Products you love',
                onTap: () => context.go(RouteNames.wishlist),
              ),
              _MenuItem(
                icon: Icons.shopping_cart_outlined,
                title: 'My Cart',
                subtitle: 'Items ready to checkout',
                badge: _getCartCount(context),
                onTap: () => context.go(RouteNames.cart),
              ),
              _MenuItem(
                icon: Icons.rate_review_outlined,
                title: 'My Reviews',
                subtitle: 'Reviews you\'ve written',
                badge: '${state.reviewCount}',
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showComingSoon(context, 'My Reviews');
                },
              ),
              _MenuItem(
                icon: Icons.local_offer_outlined,
                title: 'Coupons & Offers',
                subtitle: 'Available discounts for you',
                badgeColor: AppColors.success,
                badge: '3',
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showComingSoon(context, 'Coupons & Offers');
                },
              ),
            ],
          ),
        ),

        // ── Settings Section ──
        SliverToBoxAdapter(
          child: _buildSection(
            title: 'Preferences',
            items: [
              _MenuItem(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Manage notification preferences',
                onTap: () => context.push(RouteNames.settings),
              ),
              _MenuItem(
                icon: Icons.language_outlined,
                title: 'Language',
                subtitle: 'English',
                trailing: const Text(
                  'EN',
                  style: TextStyle(
                    color: AppColors.info,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showLanguageSheet(context);
                },
              ),
              _MenuItem(
                icon: Icons.dark_mode_outlined,
                title: 'Appearance',
                subtitle: 'Dark mode',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Dark',
                    style: TextStyle(
                      color: AppColors.info,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                onTap: () {},
              ),
              _MenuItem(
                icon: Icons.shield_outlined,
                title: 'Privacy & Security',
                subtitle: 'Manage your data and privacy',
                onTap: () => context.push(RouteNames.settings),
              ),
            ],
          ),
        ),

        // ── Support Section ──
        SliverToBoxAdapter(
          child: _buildSection(
            title: 'Support',
            items: [
              _MenuItem(
                icon: Icons.headset_mic_outlined,
                title: 'Help Center',
                subtitle: 'Get help with your issues',
                onTap: () => context.push(RouteNames.faq),
              ),
              _MenuItem(
                icon: Icons.quiz_outlined,
                title: 'FAQ',
                subtitle: 'Frequently asked questions',
                onTap: () => context.push(RouteNames.faq),
              ),
              _MenuItem(
                icon: Icons.info_outline,
                title: 'About We Phone Shop',
                subtitle: 'App info and version',
                onTap: () => context.push(RouteNames.aboutUs),
              ),
              _MenuItem(
                icon: Icons.star_rate_outlined,
                title: 'Rate Us',
                subtitle: 'Love the app? Rate us 5 stars!',
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showRateDialog(context);
                },
              ),
              _MenuItem(
                icon: Icons.share_outlined,
                title: 'Share App',
                subtitle: 'Share with friends and family',
                onTap: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Share link copied!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // ── Admin Section ──
        if (user.role == 'admin' ||
            user.role == 'super_admin' ||
            user.role == 'manager')
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Material(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.go(RouteNames.adminDashboard),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings,
                            color: AppColors.warning,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Admin Dashboard',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: AppColors.warning,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        // ── Logout Button ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Material(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _handleLogout(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout,
                        color: AppColors.error.withValues(alpha: 0.8),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Sign Out',
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // ── App Version ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              children: [
                Text(
                  'We Phone Shop v1.0.0',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Made with ❤ in Cambodia',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textHint,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Stat Card ──
  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value, style: AppTextStyles.h3.copyWith(fontSize: 16)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.caption.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // ── Section Builder ──
  Widget _buildSection({
    required String title,
    required List<_MenuItem> items,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: items.asMap().entries.map((entry) {
                final isLast = entry.key == items.length - 1;
                final item = entry.value;
                return Column(
                  children: [
                    _buildMenuItem(item),
                    if (!isLast)
                      Divider(
                        height: 1,
                        color: AppColors.border.withValues(alpha: 0.5),
                        indent: 56,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(_MenuItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.lightImpact();
          item.onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTextStyles.body1.copyWith(fontSize: 15),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle!,
                        style: AppTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.badge != null && item.badge != '0') ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: (item.badgeColor ?? AppColors.info).withValues(
                      alpha: 0.15,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.badge!,
                    style: TextStyle(
                      color: item.badgeColor ?? AppColors.info,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              if (item.trailing != null) ...[
                item.trailing!,
                const SizedBox(width: 4),
              ],
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──
  String _getWishlistCount(BuildContext context) {
    final wState = context.watch<WishlistBloc>().state;
    if (wState is WishlistLoaded) {
      return '${wState.itemCount}';
    }
    return '0';
  }

  String _getCartCount(BuildContext context) {
    final cState = context.watch<CartBloc>().state;
    if (cState is CartLoaded) {
      return '${cState.itemCount}';
    }
    return '0';
  }

  void _handleLogout(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Sign Out',
      message:
          'Are you sure you want to sign out? You\'ll need to sign in again to access your account.',
      confirmText: 'Sign Out',
      cancelText: 'Cancel',
    );
    if (confirmed == true && mounted) {
      // Revoke the token on the server AND clear it from local storage.
      context.read<AuthBloc>().add(AuthLogoutRequested());
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — Coming soon!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textHint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text('Select Language', style: AppTextStyles.h3),
              const SizedBox(height: 16),
              _buildLanguageOption(context, '🇺🇸', 'English', true),
              _buildLanguageOption(context, '🇰🇭', 'ខ្មែរ (Khmer)', false),
              _buildLanguageOption(context, '🇨🇳', '中文 (Chinese)', false),
              _buildLanguageOption(context, '🇰🇷', '한국어 (Korean)', false),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    String flag,
    String name,
    bool selected,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.pop(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 16),
              Expanded(child: Text(name, style: AppTextStyles.body1)),
              if (selected)
                const Icon(Icons.check_circle, color: AppColors.info, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  void _showRateDialog(BuildContext context) {
    int selectedRating = 5;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Rate We Phone Shop',
                style: TextStyle(color: AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'How would you rate your experience?',
                    style: TextStyle(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () =>
                            setDialogState(() => selectedRating = index + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            index < selectedRating
                                ? Icons.star
                                : Icons.star_border,
                            color: AppColors.warning,
                            size: 36,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selectedRating == 5
                        ? 'Excellent!'
                        : selectedRating == 4
                        ? 'Great!'
                        : selectedRating == 3
                        ? 'Good'
                        : selectedRating == 2
                        ? 'Fair'
                        : 'Poor',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Later',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Thank you for your rating! ⭐'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Submit',
                    style: TextStyle(color: AppColors.info),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badge;
  final Color? badgeColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.badge,
    this.badgeColor,
    this.trailing,
    required this.onTap,
  });
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  static const _labels = {
    'super_admin': ('Super Admin', AppColors.warning),
    'admin': ('Admin', AppColors.warning),
    'manager': ('Manager', AppColors.info),
    'customer': ('Customer', AppColors.info),
  };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _labels[role] ?? (role, AppColors.textSecondary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_outlined, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
