import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';

class QuickActionBar extends StatelessWidget {
  const QuickActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionData(
        Icons.local_fire_department_rounded,
        'Hot Deals',
        const Color(0xFFEF4444),
        () => context.push('${RouteNames.products}?sort=best_selling'),
      ),
      _ActionData(
        Icons.diamond_rounded,
        'Brands',
        const Color(0xFF8B5CF6),
        () => context.go(RouteNames.categories),
      ),
      _ActionData(
        Icons.fiber_new_rounded,
        'New In',
        const Color(0xFF22C55E),
        () => context.push('${RouteNames.products}?sort=newest'),
      ),
      _ActionData(
        Icons.star_rounded,
        'Top Rated',
        const Color(0xFFF59E0B),
        () => context.push('${RouteNames.products}?sort=top_rated'),
      ),
      _ActionData(
        Icons.build_circle_rounded,
        'Repair',
        const Color(0xFF3B82F6),
        () => context.push(RouteNames.repairRequest),
      ),
      _ActionData(
        Icons.compare_arrows_rounded,
        'Compare',
        const Color(0xFF06B6D4),
        () => context.push(RouteNames.compare),
      ),
      _ActionData(
        Icons.swap_horiz_rounded,
        'Trade-In',
        const Color(0xFFEC4899),
        () {},
      ),
      _ActionData(
        Icons.confirmation_num_rounded,
        'Vouchers',
        const Color(0xFFD4AF37),
        () {},
      ),
    ];

    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, i) {
          final a = actions[i];
          return _QuickAction(
            icon: a.icon,
            label: a.label,
            color: a.color,
            onTap: a.onTap,
          );
        },
      ),
    );
  }
}

class _ActionData {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  _ActionData(this.icon, this.label, this.color, this.onTap);
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.2),
                    color.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: color.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
