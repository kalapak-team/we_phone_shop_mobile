import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../app/theme/app_colors.dart';
import '../../../features/cart/presentation/bloc/cart_bloc.dart';
import '../../../features/wishlist/presentation/bloc/wishlist_bloc.dart';

class MainBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final cartCount = cartState is CartLoaded ? cartState.itemCount : 0;
        return BlocBuilder<WishlistBloc, WishlistState>(
          buildWhen: (prev, curr) =>
              curr is WishlistLoaded || curr is WishlistInitial,
          builder: (context, wishState) {
            final wishCount =
                wishState is WishlistLoaded ? wishState.itemCount : 0;
            return _FloatingNav(
              currentIndex: currentIndex,
              onTap: onTap,
              cartCount: cartCount,
              wishCount: wishCount,
            );
          },
        );
      },
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(
      {required this.icon, required this.activeIcon, required this.label});
}

class _FloatingNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartCount;
  final int wishCount;

  const _FloatingNav({
    required this.currentIndex,
    required this.onTap,
    required this.cartCount,
    required this.wishCount,
  });

  @override
  State<_FloatingNav> createState() => _FloatingNavState();
}

class _FloatingNavState extends State<_FloatingNav>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  late int _prevIndex;

  static const double _hMargin = 12.0;
  static const double _barH = 56.0;
  static const double _bubbleD = 46.0;
  static const double _bubbleR = _bubbleD / 2.0;
  static const double _notchR = _bubbleR + 6.0;
  static const double _cornerR = _barH / 2.0;
  static const double _lift = _bubbleR;
  static const double _totalH = _barH + _lift + 6;
  static const double _bottomPad = 6.0;

  static const _items = [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Explore'),
    _NavItem(icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag_rounded, label: 'Cart'),
    _NavItem(icon: Icons.favorite_outline_rounded, activeIcon: Icons.favorite_rounded, label: 'Wishlist'),
    _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _prevIndex = widget.currentIndex;
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _FloatingNav old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _prevIndex = old.currentIndex;
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int _badge(int i) {
    if (i == 2) return widget.cartCount;
    if (i == 3) return widget.wishCount;
    return 0;
  }

  double _clampedCx(double rawCx, double barW) {
    final minCx = _cornerR + _notchR * 0.15;
    final maxCx = barW - _cornerR - _notchR * 0.15;
    return rawCx.clamp(minCx, maxCx);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: _totalH + _bottomPad,
        color: AppColors.background,
        padding: const EdgeInsets.only(bottom: _bottomPad),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _hMargin),
          child: LayoutBuilder(builder: (ctx, box) {
            final barW = box.maxWidth;
            final itemW = barW / _items.length;

            return AnimatedBuilder(
              animation: _anim,
              builder: (ctx, _) {
                final fromRaw = _prevIndex * itemW + itemW / 2;
                final toRaw = widget.currentIndex * itemW + itemW / 2;
                final rawCx = fromRaw + (toRaw - fromRaw) * _anim.value;
                final cx = _clampedCx(rawCx, barW);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: CustomPaint(
                        size: Size(barW, _barH),
                        painter: _NotchPainter(
                          cx: cx,
                          notchR: _notchR,
                          cornerR: _cornerR,
                        ),
                      ),
                    ),
                    Positioned(
                      left: cx - _bubbleR,
                      bottom: _barH - _bubbleR + 2,
                      child: _BubbleIcon(
                        size: _bubbleD,
                        icon: _items[widget.currentIndex].activeIcon,
                        badge: _badge(widget.currentIndex),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: _barH,
                      child: Row(
                        children: List.generate(_items.length, (i) {
                          final isActive = i == widget.currentIndex;
                          final item = _items[i];
                          final badge = _badge(i);

                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => widget.onTap(i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isActive) ...[
                                    const SizedBox(height: 14),
                                    Text(
                                      item.label,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ] else ...[
                                    Stack(
                                      alignment: Alignment.center,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Icon(item.icon,
                                            size: 22,
                                            color: AppColors.textHint),
                                        if (badge > 0)
                                          Positioned(
                                            top: -4,
                                            right: -8,
                                            child: _BadgeDot(count: badge),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.label,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textHint,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            );
          }),
        ),
      ),
    );
  }
}

class _BubbleIcon extends StatelessWidget {
  final double size;
  final IconData icon;
  final int badge;

  const _BubbleIcon(
      {required this.size, required this.icon, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF1A1A1A),
            border: Border.all(color: const Color(0xFF333333), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: 22, color: Colors.white),
        ),
        if (badge > 0)
          Positioned(top: -2, right: -2, child: _BadgeDot(count: badge)),
      ],
    );
  }
}

class _BadgeDot extends StatelessWidget {
  final int count;
  const _BadgeDot({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF111111), width: 1.5),
      ),
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _NotchPainter extends CustomPainter {
  final double cx;
  final double notchR;
  final double cornerR;

  const _NotchPainter({
    required this.cx,
    required this.notchR,
    required this.cornerR,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cR = cornerR;
    final r = notchR;
    final x = cx;
    final h = size.height;
    final w = size.width;
    final notchDepth = r * 0.82;

    final path = Path();

    path.moveTo(0, h);
    path.lineTo(0, cR);
    path.arcToPoint(
      Offset(cR, 0),
      radius: Radius.circular(cR),
      clockwise: true,
    );

    final nLeft = x - r;
    final nRight = x + r;

    path.lineTo(nLeft, 0);

    path.cubicTo(
      nLeft + r * 0.5, 0,
      x - r * 0.32, notchDepth,
      x, notchDepth,
    );
    path.cubicTo(
      x + r * 0.32, notchDepth,
      nRight - r * 0.5, 0,
      nRight, 0,
    );

    path.lineTo(w - cR, 0);
    path.arcToPoint(
      Offset(w, cR),
      radius: Radius.circular(cR),
      clockwise: true,
    );
    path.lineTo(w, h);
    path.close();

    canvas.drawShadow(path, Colors.black, 8, false);
    canvas.drawPath(path, Paint()..color = const Color(0xFF141414));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF252525)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
  }

  @override
  bool shouldRepaint(_NotchPainter old) => old.cx != cx;
}
