import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/admin_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _service = sl<AdminService>();
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _service.getDashboard();
      if (mounted) setState(() { _data = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
            color: AppColors.textSecondary, strokeWidth: 2));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded,
                size: 52, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text('Something went wrong',
                style: AppTextStyles.h3, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(_error!,
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.textPrimary,
                foregroundColor: AppColors.textDark,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ]),
        ),
      );
    }

    final d = _data!;
    final recentOrders = (d['recent_orders'] as List?) ?? [];
    final topProducts = (d['top_products'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.textPrimary,
      backgroundColor: AppColors.surface,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _WelcomeCard(data: d),
          const SizedBox(height: 20),
          _SectionTitle('Overview'),
          const SizedBox(height: 12),
          _StatsGrid(data: d),
          const SizedBox(height: 24),
          _SectionTitle('Quick Actions'),
          const SizedBox(height: 12),
          _QuickActionsGrid(context: context),
          const SizedBox(height: 24),
          _SectionTitle(
            'Recent Orders',
            action: TextButton(
              onPressed: () => context.go(RouteNames.adminOrders),
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('View All',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 13),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          if (recentOrders.isEmpty)
            _EmptySection(
                icon: Icons.receipt_long_outlined, label: 'No orders yet')
          else
            ...recentOrders.map((o) => _OrderCard(order: o as Map<String, dynamic>)),
          const SizedBox(height: 24),
          _SectionTitle(
            'Top Products',
            action: TextButton(
              onPressed: () => context.go(RouteNames.adminProducts),
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('View All',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 13),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          if (topProducts.isEmpty)
            _EmptySection(
                icon: Icons.inventory_2_outlined, label: 'No products yet')
          else
            _TopProductsList(products: topProducts.take(5).toList()),
        ],
      ),
    );
  }
}

// =============================================================================
//  WELCOME HERO CARD
// =============================================================================

class _WelcomeCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _WelcomeCard({required this.data});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final revenue = _fmtRevenue(data['total_revenue']);
    final orders = data['total_orders']?.toString() ?? '0';
    final pending = data['pending_orders']?.toString() ?? '0';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A2A4A)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.admin_panel_settings_outlined,
                color: AppColors.info, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_greeting, style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
              const Text('Admin Panel',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 6, height: 6,
                  decoration: const BoxDecoration(
                      color: AppColors.success, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              const Text('Live',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success)),
            ]),
          ),
        ]),
        const SizedBox(height: 20),
        const Divider(color: Color(0xFF2A2A4A), thickness: 1),
        const SizedBox(height: 14),
        Row(children: [
          _HeroStat(label: 'Total Revenue', value: '\$$revenue',
              color: AppColors.success, icon: Icons.trending_up_rounded),
          _HeroStatDivider(),
          _HeroStat(label: 'Total Orders', value: orders,
              color: AppColors.info, icon: Icons.shopping_bag_outlined),
          _HeroStatDivider(),
          _HeroStat(label: 'Pending', value: pending,
              color: AppColors.warning, icon: Icons.schedule_rounded),
        ]),
      ]),
    );
  }

  String _fmtRevenue(dynamic val) {
    if (val == null) return '0';
    final n = double.tryParse(val.toString()) ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _HeroStat(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(height: 5),
          Text(value,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textHint,
                  fontWeight: FontWeight.w500),
              textAlign: TextAlign.center),
        ]),
      );
}

class _HeroStatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 44,
        color: const Color(0xFF2A2A4A),
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );
}

// =============================================================================
//  STATS GRID
// =============================================================================

class _StatsGrid extends StatelessWidget {
  final Map<String, dynamic> data;
  const _StatsGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _SI('\$${_fmt(data['total_revenue'])}', 'Revenue',
          Icons.attach_money_rounded, AppColors.success),
      _SI('${data['total_orders']}', 'Orders',
          Icons.shopping_bag_outlined, AppColors.info),
      _SI('${data['total_users']}', 'Users',
          Icons.people_outline, AppColors.warning),
      _SI('${data['total_products']}', 'Products',
          Icons.phone_android_outlined, AppColors.textPrimary),
      _SI('${data['pending_orders']}', 'Pending',
          Icons.pending_actions_outlined, AppColors.warning),
      _SI('${data['low_stock_products']}', 'Low Stock',
          Icons.inventory_2_outlined, AppColors.error),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemCount: stats.length,
      itemBuilder: (_, i) => _StatCard(stat: stats[i]),
    );
  }

  String _fmt(dynamic val) {
    if (val == null) return '0';
    final n = double.tryParse(val.toString()) ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }
}

class _SI {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _SI(this.value, this.label, this.icon, this.color);
}

class _StatCard extends StatelessWidget {
  final _SI stat;
  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: stat.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(stat.icon, color: stat.color, size: 16),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              stat.value,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(stat.label,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textHint),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ]),
        ],
      ),
    );
  }
}

// =============================================================================
//  QUICK ACTIONS GRID
// =============================================================================

class _QuickActionsGrid extends StatelessWidget {
  final BuildContext context;
  const _QuickActionsGrid({required this.context});

  @override
  Widget build(BuildContext _) {
    final actions = [
      _QA('Orders', Icons.receipt_long_outlined, AppColors.info,
          () => context.go(RouteNames.adminOrders)),
      _QA('Products', Icons.phone_android_outlined, AppColors.success,
          () => context.go(RouteNames.adminProducts)),
      _QA('Users', Icons.people_outline, AppColors.warning,
          () => context.go(RouteNames.adminUsers)),
      _QA('Coupons', Icons.discount_outlined, AppColors.sale,
          () => context.go(RouteNames.adminCoupons)),
      _QA('Brands', Icons.storefront_outlined, AppColors.info,
          () => context.go(RouteNames.adminBrands)),
      _QA('Categories', Icons.category_outlined, AppColors.success,
          () => context.go(RouteNames.adminCategories)),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
      ),
      itemCount: actions.length,
      itemBuilder: (_, i) => _QuickActionCard(action: actions[i]),
    );
  }
}

class _QA {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QA(this.label, this.icon, this.color, this.onTap);
}

class _QuickActionCard extends StatelessWidget {
  final _QA action;
  const _QuickActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: action.color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: action.color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: action.color.withOpacity(0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(action.icon,
                  color: action.color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(action.label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: action.color)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  RECENT ORDERS
// =============================================================================

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? '';
    final statusColor = _statusColor(status);
    final customer = order['customer'] as String? ?? '—';
    final initials = customer.trim().isNotEmpty
        ? customer.trim().split(' ').take(2)
            .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
            .join()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(initials,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: statusColor)),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(
                  '#${order['order_number'] ?? '—'}',
                  style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(width: 8),
                _StatusPill(status: status, color: statusColor),
              ]),
              const SizedBox(height: 3),
              Text(customer,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ]),
          ),
          // Amount
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              '\$${order['total'] ?? '0'}',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.success),
            ),
            const SizedBox(height: 3),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 11, color: AppColors.textHint),
          ]),
        ]),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'delivered': return AppColors.success;
      case 'cancelled': return AppColors.error;
      case 'pending': return AppColors.warning;
      case 'processing':
      case 'shipped': return AppColors.info;
      default: return AppColors.textSecondary;
    }
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  final Color color;
  const _StatusPill({required this.status, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Text(
          status.isEmpty ? '—' : _capitalize(status),
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color),
        ),
      );

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// =============================================================================
//  TOP PRODUCTS LIST
// =============================================================================

class _TopProductsList extends StatelessWidget {
  final List products;
  const _TopProductsList({required this.products});

  @override
  Widget build(BuildContext context) {
    final maxSold = products
        .map((p) => (p['sold_count'] as int?) ?? 0)
        .fold(0, (a, b) => a > b ? a : b);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(products.length, (i) {
          final p = products[i] as Map<String, dynamic>;
          final sold = (p['sold_count'] as int?) ?? 0;
          final stock = (p['stock_quantity'] as int?) ?? 0;
          final ratio = maxSold > 0 ? sold / maxSold : 0.0;
          final isLast = i == products.length - 1;

          final rankColor = i == 0
              ? AppColors.gold
              : i == 1
                  ? AppColors.textSecondary
                  : i == 2
                      ? const Color(0xFFCD7F32)
                      : AppColors.textHint;

          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Row(children: [
                // Rank
                SizedBox(
                  width: 26,
                  child: Text(
                    '#${i + 1}',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: rankColor),
                  ),
                ),
                const SizedBox(width: 10),
                // Name + bar
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p['name'] ?? '—',
                            style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio.toDouble(),
                            minHeight: 4,
                            backgroundColor: AppColors.surfaceAlt,
                            color: AppColors.success,
                          ),
                        ),
                      ]),
                ),
                const SizedBox(width: 12),
                // Stats
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Row(children: [
                    const Icon(Icons.trending_up_rounded,
                        size: 12, color: AppColors.success),
                    const SizedBox(width: 3),
                    Text('$sold sold',
                        style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success)),
                  ]),
                  const SizedBox(height: 3),
                  Text('Stock: $stock',
                      style: TextStyle(
                          fontSize: 11,
                          color: stock <= 10
                              ? AppColors.error
                              : stock <= 30
                                  ? AppColors.warning
                                  : AppColors.textSecondary)),
                ]),
              ]),
            ),
            if (!isLast)
              const Divider(height: 1, thickness: 1, color: AppColors.border),
          ]);
        }),
      ),
    );
  }
}

// =============================================================================
//  SHARED HELPERS
// =============================================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? action;
  const _SectionTitle(this.title, {this.action});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2)),
          if (action != null) action!,
        ],
      );
}

class _EmptySection extends StatelessWidget {
  final IconData icon;
  final String label;
  const _EmptySection({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 32, color: AppColors.textHint),
          const SizedBox(height: 10),
          Text(label,
              style: const TextStyle(
                  fontSize: 13.5, color: AppColors.textHint)),
        ]),
      );
}