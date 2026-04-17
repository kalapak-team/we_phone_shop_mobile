import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final isWide = MediaQuery.of(context).size.width > 700;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            _AdminSidebar(location: location),
            const VerticalDivider(width: 1, color: AppColors.divider),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(_titleFor(location), style: AppTextStyles.h3),
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: _AdminSidebar(location: location),
      ),
      body: child,
    );
  }

  String _titleFor(String loc) {
    if (loc.startsWith(RouteNames.adminOrders)) return 'Orders';
    if (loc.startsWith(RouteNames.adminProducts)) return 'Products';
    if (loc.startsWith(RouteNames.adminUsers)) return 'Users';
    if (loc.startsWith(RouteNames.adminCoupons)) return 'Coupons';
    if (loc.startsWith(RouteNames.adminBrands)) return 'Brands';
    if (loc.startsWith(RouteNames.adminCategories)) return 'Categories';
    return 'Dashboard';
  }
}

class _AdminSidebar extends StatelessWidget {
  final String location;
  const _AdminSidebar({required this.location});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Column(
        children: [
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings,
                  color: AppColors.textPrimary,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Text('Admin', style: AppTextStyles.h3),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'We Phone Shop',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Divider(color: AppColors.divider, height: 24),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _NavItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  route: RouteNames.adminDashboard,
                  active: location == RouteNames.adminDashboard,
                ),
                _NavItem(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Orders',
                  route: RouteNames.adminOrders,
                  active: location.startsWith(RouteNames.adminOrders),
                ),
                _NavItem(
                  icon: Icons.phone_android_outlined,
                  label: 'Products',
                  route: RouteNames.adminProducts,
                  active: location.startsWith(RouteNames.adminProducts),
                ),
                _NavItem(
                  icon: Icons.people_outline,
                  label: 'Users',
                  route: RouteNames.adminUsers,
                  active: location.startsWith(RouteNames.adminUsers),
                ),
                _NavItem(
                  icon: Icons.discount_outlined,
                  label: 'Coupons',
                  route: RouteNames.adminCoupons,
                  active: location.startsWith(RouteNames.adminCoupons),
                ),
                _NavItem(
                  icon: Icons.branding_watermark_outlined,
                  label: 'Brands',
                  route: RouteNames.adminBrands,
                  active: location.startsWith(RouteNames.adminBrands),
                ),
                _NavItem(
                  icon: Icons.category_outlined,
                  label: 'Categories',
                  route: RouteNames.adminCategories,
                  active: location.startsWith(RouteNames.adminCategories),
                ),
                const Divider(color: AppColors.divider, height: 24),
                _NavItem(
                  icon: Icons.storefront_outlined,
                  label: 'Back to Shop',
                  route: RouteNames.home,
                  active: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool active;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: active ? AppColors.textPrimary : AppColors.textSecondary,
        size: 20,
      ),
      title: Text(
        label,
        style: AppTextStyles.body2.copyWith(
          color: active ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      tileColor: active ? AppColors.surfaceAlt : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onTap: () {
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        context.go(route);
      },
    );
  }
}
