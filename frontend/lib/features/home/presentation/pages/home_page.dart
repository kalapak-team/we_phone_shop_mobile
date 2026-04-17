import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../shared/widgets/states/error_widget.dart' as app;
import '../../../../shared/widgets/images/network_image_widget.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/banner_slider.dart';
import '../widgets/category_grid.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import '../widgets/flash_deal_timer.dart';
import '../widgets/quick_action_bar.dart';
import '../widgets/home_search_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const _HomeShimmer();
          }
          if (state is HomeError) {
            return app.AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<HomeBloc>().add(HomeLoadRequested()),
            );
          }
          if (state is HomeLoaded) {
            return RefreshIndicator(
              color: AppColors.gold,
              backgroundColor: AppColors.surface,
              onRefresh: () async {
                context.read<HomeBloc>().add(HomeRefreshRequested());
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // -- Premium App Bar --
                  SliverAppBar(
                    floating: true,
                    snap: true,
                    backgroundColor: AppColors.background,
                    surfaceTintColor: Colors.transparent,
                    automaticallyImplyLeading: false,
                    toolbarHeight: 72,
                    title: BlocBuilder<AuthBloc, AuthState>(
                      builder: (ctx, authState) {
                        final user = authState is AuthAuthenticated
                            ? authState.user
                            : null;
                        final first = user?.fullName.isNotEmpty == true
                            ? user!.fullName.split(' ').first
                            : 'Guest';
                        final h = DateTime.now().hour;
                        final greeting = h < 12
                            ? 'Good morning'
                            : h < 17
                            ? 'Good afternoon'
                            : 'Good evening';
                        return Row(
                          children: [
                            // Avatar with gold gradient ring
                            GestureDetector(
                              onTap: () => context.push(RouteNames.profile),
                              child: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFD4AF37),
                                      Color(0xFFF5E6A3),
                                      Color(0xFFD4AF37),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.gold.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: ClipOval(
                                    child: user?.avatar != null
                                        ? NetworkImageWidget(
                                            imageUrl: user!.avatar!,
                                            width: 42,
                                            height: 42,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            color: AppColors.surfaceAlt,
                                            child: Center(
                                              child: Text(
                                                first.isNotEmpty
                                                    ? first[0].toUpperCase()
                                                    : 'G',
                                                style: const TextStyle(
                                                  color: AppColors.gold,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Greeting text
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    greeting,
                                    style: const TextStyle(
                                      color: AppColors.textHint,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          first,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 19,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.3,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Text(
                                        '👋',
                                        style: TextStyle(fontSize: 17),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    actions: [
                      // Cart with badge count
                      BlocBuilder<CartBloc, CartState>(
                        builder: (ctx, cartState) {
                          final count = cartState is CartLoaded
                              ? cartState.itemCount
                              : 0;
                          return _AppBarAction(
                            icon: Icons.shopping_bag_outlined,
                            onTap: () => context.push(RouteNames.cart),
                            badgeCount: count,
                          );
                        },
                      ),
                      _AppBarAction(
                        icon: Icons.notifications_outlined,
                        onTap: () => context.push(RouteNames.notifications),
                        showDot: true,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),

                  // -- Content --
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search bar
                        const HomeSearchBar(),
                        const SizedBox(height: 20),

                        // Banner
                        if (state.banners.isNotEmpty)
                          BannerSlider(banners: state.banners),
                        const SizedBox(height: 20),

                        // Quick Actions
                        const QuickActionBar(),
                        const SizedBox(height: 24),

                        // Categories
                        if (state.categories.isNotEmpty) ...[
                          SectionHeader(
                            title: 'Shop by Category',
                            onViewAll: () => context.go(RouteNames.categories),
                          ),
                          const SizedBox(height: 4),
                          CategoryGrid(categories: state.categories),
                          const SizedBox(height: 28),
                        ],

                        // Flash Deals
                        if (state.featuredProducts.isNotEmpty) ...[
                          const FlashDealTimer(),
                          const SizedBox(height: 14),
                          _ProductHorizontalList(
                            products: state.featuredProducts,
                          ),
                          const SizedBox(height: 28),
                        ],

                        // New Arrivals
                        if (state.newArrivals.isNotEmpty) ...[
                          SectionHeader(
                            title: 'New Arrivals',
                            subtitle: 'Just landed',
                            icon: Icons.fiber_new_rounded,
                            iconColor: AppColors.success,
                            onViewAll: () => context.push(
                              '${RouteNames.products}?sort=newest',
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ProductHorizontalList(products: state.newArrivals),
                          const SizedBox(height: 28),
                        ],

                        // Best Sellers
                        if (state.bestSellers.isNotEmpty) ...[
                          SectionHeader(
                            title: 'Best Sellers',
                            subtitle: 'Most popular',
                            icon: Icons.local_fire_department_rounded,
                            iconColor: const Color(0xFFFF6B35),
                            onViewAll: () => context.push(
                              '${RouteNames.products}?sort=best_selling',
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ProductHorizontalList(products: state.bestSellers),
                        ],

                        const SizedBox(height: 32),
                        _buildFooter(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.surfaceAlt],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          const Text(
            'Why choose We Phone Shop?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _footerItem(
                Icons.verified_rounded,
                'Genuine',
                const Color(0xFF22C55E),
              ),
              _footerItem(
                Icons.rocket_launch_rounded,
                'Fast\nDelivery',
                const Color(0xFF3B82F6),
              ),
              _footerItem(
                Icons.autorenew_rounded,
                'Easy\nReturns',
                const Color(0xFFF59E0B),
              ),
              _footerItem(
                Icons.support_agent_rounded,
                '24/7\nSupport',
                const Color(0xFF8B5CF6),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footerItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ProductHorizontalList extends StatelessWidget {
  final List products;

  const _ProductHorizontalList({required this.products});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMD,
        ),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => ProductCard(product: products[i]),
      ),
    );
  }
}

class _AppBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  final bool showDot;

  const _AppBarAction({
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: AppColors.textPrimary, size: 22),
            // Numeric badge
            if (badgeCount > 0)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.background, width: 1.5),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            // Dot indicator
            if (showDot && badgeCount == 0)
              Positioned(
                top: 7,
                right: 7,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeShimmer extends StatelessWidget {
  const _HomeShimmer();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          // App bar shimmer
          Row(
            children: [
              _shimmerBox(46, 46, radius: 23),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBox(80, 12, radius: 4),
                  const SizedBox(height: 6),
                  _shimmerBox(120, 18, radius: 4),
                ],
              ),
              const Spacer(),
              _shimmerBox(42, 42, radius: 13),
              const SizedBox(width: 8),
              _shimmerBox(42, 42, radius: 13),
            ],
          ),
          const SizedBox(height: 20),
          // Search bar shimmer
          _shimmerBox(double.infinity, 52, radius: 14),
          const SizedBox(height: 20),
          // Banner shimmer
          _shimmerBox(double.infinity, 200, radius: 20),
          const SizedBox(height: 20),
          // Quick actions shimmer
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 6,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, __) => Column(
                children: [
                  _shimmerBox(54, 54, radius: 16),
                  const SizedBox(height: 8),
                  _shimmerBox(48, 10, radius: 4),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Section shimmer
          _shimmerBox(140, 22, radius: 4),
          const SizedBox(height: 16),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 6,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, __) => Column(
                children: [
                  _shimmerBox(64, 64, radius: 32),
                  const SizedBox(height: 8),
                  _shimmerBox(52, 10, radius: 4),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          // Flash deals shimmer
          _shimmerBox(double.infinity, 64, radius: 16),
          const SizedBox(height: 14),
          SizedBox(
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => _shimmerBox(170, 280, radius: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerBox(double width, double height, {double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
