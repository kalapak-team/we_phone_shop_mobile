import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/admin_service.dart';

// =============================================================================
//  Page
// =============================================================================

class AdminCouponsPage extends StatefulWidget {
  const AdminCouponsPage({super.key});

  @override
  State<AdminCouponsPage> createState() => _AdminCouponsPageState();
}

class _AdminCouponsPageState extends State<AdminCouponsPage> {
  final _service = sl<AdminService>();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List _coupons = [];
  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 150 &&
        !_loadingMore &&
        _page < _lastPage) {
      _loadMore();
    }
  }

  Future<void> _load({bool reset = true}) async {
    if (reset) _page = 1;
    setState(() {
      if (reset) _loading = true;
      _error = null;
    });
    try {
      final res = await _service.getCoupons(
        page: _page,
        search: _searchCtrl.text,
      );
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _coupons = reset ? data : [..._coupons, ...data];
        _lastPage = meta['last_page'] as int? ?? 1;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    _page++;
    try {
      final res = await _service.getCoupons(
        page: _page,
        search: _searchCtrl.text,
      );
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _coupons = [..._coupons, ...data];
        _lastPage = meta['last_page'] as int? ?? 1;
        _loadingMore = false;
      });
    } catch (_) {
      setState(() => _loadingMore = false);
    }
  }

  List get _filtered {
    if (_filter == 'all') return _coupons;
    final now = DateTime.now();
    return _coupons.where((c) {
      final isActive = c['is_active'] == true;
      final endsAt = DateTime.tryParse(c['ends_at'] as String? ?? '');
      final expired = endsAt != null && endsAt.isBefore(now);
      if (_filter == 'active') return isActive && !expired;
      if (_filter == 'inactive') return !isActive && !expired;
      if (_filter == 'expired') return expired;
      return true;
    }).toList();
  }

  int _countFilter(String f) {
    if (f == 'all') return _coupons.length;
    final now = DateTime.now();
    return _coupons.where((c) {
      final isActive = c['is_active'] == true;
      final endsAt = DateTime.tryParse(c['ends_at'] as String? ?? '');
      final expired = endsAt != null && endsAt.isBefore(now);
      if (f == 'active') return isActive && !expired;
      if (f == 'inactive') return !isActive && !expired;
      if (f == 'expired') return expired;
      return false;
    }).length;
  }

  Future<void> _delete(String id, String code) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text('Delete Coupon', style: AppTextStyles.h3),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
            children: [
              const TextSpan(text: 'Delete '),
              TextSpan(
                text: code,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const TextSpan(text: '? This action cannot be undone.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _service.deleteCoupon(id);
        _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _showCouponSheet({Map<String, dynamic>? editing}) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          _CouponFormSheet(service: _service, editing: editing, onSaved: _load),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search coupon code...',
                    hintStyle: AppTextStyles.caption,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              _searchCtrl.clear();
                              _load();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _load(),
                ),
              ),
              const SizedBox(width: 10),
              _NewButton(onPressed: () => _showCouponSheet()),
            ],
          ),
        ),
        if (!_loading || _coupons.isNotEmpty)
          _FilterRow(
            selected: _filter,
            counts: {
              'all': _countFilter('all'),
              'active': _countFilter('active'),
              'inactive': _countFilter('inactive'),
              'expired': _countFilter('expired'),
            },
            onSelect: (f) => setState(() => _filter = f),
          ),
        Expanded(
          child: _loading && _coupons.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.textSecondary,
                    strokeWidth: 2,
                  ),
                )
              : _error != null
              ? _ErrorState(message: _error!, onRetry: _load)
              : _filtered.isEmpty
              ? _EmptyState(
                  isFiltered: _searchCtrl.text.isNotEmpty || _filter != 'all',
                  onNew: () => _showCouponSheet(),
                )
              : RefreshIndicator(
                  onRefresh: () => _load(),
                  color: AppColors.textPrimary,
                  backgroundColor: AppColors.surface,
                  child: ListView.separated(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: _filtered.length + (_loadingMore ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      if (i == _filtered.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }
                      final c = _filtered[i] as Map<String, dynamic>;
                      return _CouponCard(
                        coupon: c,
                        onEdit: () => _showCouponSheet(editing: c),
                        onDelete: () => _delete(
                          c['id'] as String,
                          c['code'] as String? ?? '',
                        ),
                        onToggle: () async {
                          await _service.toggleCouponActive(
                            c['id'] as String,
                            c['is_active'] == true,
                          );
                          _load();
                        },
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

// =============================================================================
//  New Button
// =============================================================================

class _NewButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _NewButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded, size: 18),
      label: const Text(
        'New',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.textDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      ),
    );
  }
}

// =============================================================================
//  Filter Row
// =============================================================================

class _FilterRow extends StatelessWidget {
  final String selected;
  final Map<String, int> counts;
  final ValueChanged<String> onSelect;

  const _FilterRow({
    required this.selected,
    required this.counts,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const filters = [
      ('all', 'All'),
      ('active', 'Active'),
      ('inactive', 'Inactive'),
      ('expired', 'Expired'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: filters.map((f) {
          final isSel = selected == f.$1;
          final count = counts[f.$1] ?? 0;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(f.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSel ? AppColors.textPrimary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSel ? AppColors.textPrimary : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      f.$2,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isSel
                            ? AppColors.textDark
                            : AppColors.textSecondary,
                      ),
                    ),
                    if (count > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppColors.textDark.withOpacity(0.12)
                              : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSel
                                ? AppColors.textDark
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// =============================================================================
//  Coupon Card
// =============================================================================

class _CouponCard extends StatelessWidget {
  final Map<String, dynamic> coupon;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _CouponCard({
    required this.coupon,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  bool get _isExpired {
    final e = DateTime.tryParse(coupon['ends_at'] as String? ?? '');
    return e != null && e.isBefore(DateTime.now());
  }

  bool get _isLive => coupon['is_active'] == true && !_isExpired;

  bool get _expiringSoon {
    if (_isExpired) return false;
    final e = DateTime.tryParse(coupon['ends_at'] as String? ?? '');
    if (e == null) return false;
    return e.difference(DateTime.now()).inDays <= 7;
  }

  Color get _accent =>
      coupon['type'] == 'percentage' ? AppColors.gold : const Color(0xFF60A5FA);

  String _fmt(String? iso) {
    if (iso == null || iso.isEmpty) return '--';
    try {
      final d = DateTime.parse(iso);
      const m = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${m[d.month - 1]} ${d.day}, ${d.year}';
    } catch (_) {
      return iso.length >= 10 ? iso.substring(0, 10) : iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = coupon['code'] as String? ?? '--';
    final type = coupon['type'] as String? ?? '';
    final desc = coupon['description'] as String?;
    final minOrderRaw = coupon['min_order'];
    final minOrderNum = minOrderRaw is num
        ? minOrderRaw.toDouble()
        : double.tryParse(minOrderRaw?.toString() ?? '') ?? 0.0;
    final usageLimitRaw = coupon['usage_limit'];
    final usageLimit = usageLimitRaw is num
        ? usageLimitRaw
        : (usageLimitRaw != null
              ? int.tryParse(usageLimitRaw.toString())
              : null);
    final usedCount = coupon['used_count'] as int? ?? 0;
    final isActive = coupon['is_active'] == true;
    final expired = _isExpired;

    double? usageRatio;
    if (usageLimit != null) {
      final lim = (usageLimit as num).toDouble();
      if (lim > 0) usageRatio = (usedCount / lim).clamp(0.0, 1.0);
    }
    final minOrder = minOrderNum;

    final valStr = coupon['value']?.toString() ?? '0';
    final badgeVal = type == 'percentage' ? valStr : '\$$valStr';
    final badgeUnit = type == 'percentage' ? '%' : 'OFF';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: expired
              ? AppColors.error.withOpacity(0.22)
              : isActive
              ? AppColors.border
              : AppColors.border.withOpacity(0.45),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  _DiscountBadge(
                    value: badgeVal,
                    unit: badgeUnit,
                    color: _accent,
                    isLive: _isLive,
                  ),
                  const SizedBox(width: 12),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                code,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _StatusChip(
                              isActive: isActive,
                              isExpired: expired,
                              expiringSoon: _expiringSoon,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          desc != null && desc.isNotEmpty
                              ? desc
                              : type == 'percentage'
                              ? 'Percentage discount'
                              : 'Fixed amount discount',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 11,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_fmt(coupon['starts_at'] as String?)} - ${_fmt(coupon['ends_at'] as String?)}',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        if (minOrder > 0) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                size: 11,
                                color: AppColors.textHint,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Min order \$${minOrder % 1 == 0 ? minOrder.toInt() : minOrder}',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Actions
                  Column(
                    children: [
                      Transform.scale(
                        scale: 0.85,
                        child: Switch(
                          value: isActive,
                          onChanged: expired ? null : (_) => onToggle(),
                          activeColor: AppColors.success,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert_rounded,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                        color: AppColors.surfaceAlt,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.zero,
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Edit',
                                  style: AppTextStyles.body2.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Delete',
                                  style: AppTextStyles.body2.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (v) {
                          if (v == 'edit') onEdit();
                          if (v == 'delete') onDelete();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Usage bar
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 12,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        usageLimit != null
                            ? 'Used $usedCount of $usageLimit times'
                            : 'Used $usedCount times  -  Unlimited',
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                      ),
                      const Spacer(),
                      if (usageRatio != null)
                        Text(
                          '${(usageRatio * 100).toStringAsFixed(0)}%',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: usageRatio > 0.8
                                ? AppColors.warning
                                : AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  if (usageLimit != null) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: usageRatio ?? 0,
                        minHeight: 4,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation(
                          usageRatio != null && usageRatio > 0.8
                              ? AppColors.warning
                              : _accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  Discount Badge
// =============================================================================

class _DiscountBadge extends StatelessWidget {
  final String value;
  final String unit;
  final Color color;
  final bool isLive;

  const _DiscountBadge({
    required this.value,
    required this.unit,
    required this.color,
    required this.isLive,
  });

  @override
  Widget build(BuildContext context) {
    final rawNum = value.replaceAll('%', '').replaceAll('\$', '');
    final fontSize = rawNum.length > 5
        ? 11.0
        : rawNum.length > 3
        ? 13.0
        : 16.0;
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: color.withOpacity(isLive ? 0.12 : 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(isLive ? 0.3 : 0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            rawNum,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: isLive ? color : color.withOpacity(0.35),
              height: 1.1,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            unit,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isLive ? color.withOpacity(0.75) : color.withOpacity(0.3),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
//  Status Chip
// =============================================================================

class _StatusChip extends StatelessWidget {
  final bool isActive;
  final bool isExpired;
  final bool expiringSoon;

  const _StatusChip({
    required this.isActive,
    required this.isExpired,
    required this.expiringSoon,
  });

  @override
  Widget build(BuildContext context) {
    final Color c;
    final String label;
    final IconData icon;
    if (isExpired) {
      c = AppColors.error;
      label = 'Expired';
      icon = Icons.schedule_outlined;
    } else if (!isActive) {
      c = AppColors.textHint;
      label = 'Inactive';
      icon = Icons.pause_circle_outline;
    } else if (expiringSoon) {
      c = AppColors.warning;
      label = 'Expiring';
      icon = Icons.hourglass_bottom_outlined;
    } else {
      c = AppColors.success;
      label = 'Active';
      icon = Icons.check_circle_outline;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: c),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: c,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
//  Empty State
// =============================================================================

class _EmptyState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onNew;

  const _EmptyState({required this.isFiltered, required this.onNew});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.discount_outlined,
                size: 36,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isFiltered ? 'No coupons found' : 'No coupons yet',
              style: AppTextStyles.h3.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? 'Try adjusting your search or filter'
                  : 'Create your first coupon to\noffer discounts to customers',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            if (!isFiltered) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onNew,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Create Coupon',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.textPrimary,
                  foregroundColor: AppColors.textDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  Error State
// =============================================================================

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 52,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text('Something went wrong', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  Coupon Form Sheet
// =============================================================================

class _CouponFormSheet extends StatefulWidget {
  final AdminService service;
  final Map<String, dynamic>? editing;
  final VoidCallback onSaved;

  const _CouponFormSheet({
    required this.service,
    this.editing,
    required this.onSaved,
  });

  @override
  State<_CouponFormSheet> createState() => _CouponFormSheetState();
}

class _CouponFormSheetState extends State<_CouponFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _valueCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _limitCtrl;
  late String _type;
  late DateTime _startsAt;
  late DateTime _endsAt;
  bool _saving = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _codeCtrl = TextEditingController(text: e?['code'] as String? ?? '');
    _descCtrl = TextEditingController(text: e?['description'] as String? ?? '');
    _valueCtrl = TextEditingController(text: e?['value']?.toString() ?? '');
    _minCtrl = TextEditingController(text: e?['min_order']?.toString() ?? '');
    _limitCtrl = TextEditingController(
      text: e?['usage_limit']?.toString() ?? '',
    );
    _type = e?['type'] as String? ?? 'percentage';
    _startsAt =
        DateTime.tryParse(e?['starts_at'] as String? ?? '') ?? DateTime.now();
    _endsAt =
        DateTime.tryParse(e?['ends_at'] as String? ?? '') ??
        DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _descCtrl.dispose();
    _valueCtrl.dispose();
    _minCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }

  Future<void> _pickDate(bool isStart) async {
    final d = await showDatePicker(
      context: context,
      initialDate: isStart ? _startsAt : _endsAt,
      firstDate: isStart
          ? DateTime.now().subtract(const Duration(days: 1))
          : _startsAt,
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.textPrimary,
            onPrimary: AppColors.textDark,
            surface: AppColors.surfaceAlt,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (d != null) {
      setState(() {
        if (isStart) {
          _startsAt = d;
          if (_endsAt.isBefore(d)) {
            _endsAt = d.add(const Duration(days: 1));
          }
        } else {
          _endsAt = d;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final data = <String, dynamic>{
        'code': _codeCtrl.text.trim().toUpperCase(),
        'description': _descCtrl.text.trim(),
        'type': _type,
        'value': double.tryParse(_valueCtrl.text) ?? 0,
        if (_minCtrl.text.isNotEmpty)
          'min_order': double.tryParse(_minCtrl.text),
        if (_limitCtrl.text.isNotEmpty)
          'usage_limit': int.tryParse(_limitCtrl.text),
        'starts_at': _startsAt.toIso8601String(),
        'ends_at': _endsAt.toIso8601String(),
        'is_active': true,
      };
      if (_isEditing) {
        await widget.service.updateCoupon(
          widget.editing!['id'] as String,
          data,
        );
      } else {
        await widget.service.createCoupon(data);
      }
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: math.max(bottom, 20)),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.discount_outlined,
                      color: AppColors.gold,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _isEditing ? 'Edit Coupon' : 'New Coupon',
                    style: AppTextStyles.h3,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _SLabel('Coupon Code'),
              _SField(
                ctrl: _codeCtrl,
                label: 'Code',
                hint: 'e.g. WELCOME20',
                prefix: Icons.tag_rounded,
                formatters: [_UpperCaseFmt()],
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Code is required' : null,
              ),
              _SLabel('Description (optional)'),
              _SField(
                ctrl: _descCtrl,
                label: 'Short description',
                hint: 'e.g. 20% off all phones',
                prefix: Icons.notes_rounded,
              ),
              _SLabel('Discount Type'),
              _TypeSelector(
                value: _type,
                onChanged: (v) => setState(() => _type = v),
              ),
              const SizedBox(height: 14),
              _SLabel('Discount Value'),
              _SField(
                ctrl: _valueCtrl,
                label: 'Value',
                hint: _type == 'percentage' ? 'e.g. 10' : 'e.g. 20.00',
                numeric: true,
                prefix: _type == 'percentage'
                    ? Icons.percent_rounded
                    : Icons.attach_money_rounded,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Value is required';
                  }
                  final n = double.tryParse(v);
                  if (n == null) return 'Enter a valid number';
                  if (_type == 'percentage' && (n <= 0 || n > 100)) {
                    return 'Percentage must be 1-100';
                  }
                  if (n <= 0) return 'Must be greater than 0';
                  return null;
                },
              ),
              _SLabel('Limits (optional)'),
              Row(
                children: [
                  Expanded(
                    child: _SField(
                      ctrl: _minCtrl,
                      label: 'Min Order (\$)',
                      hint: '0',
                      numeric: true,
                      prefix: Icons.shopping_bag_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SField(
                      ctrl: _limitCtrl,
                      label: 'Usage Limit',
                      hint: 'Unlimited',
                      numeric: true,
                      prefix: Icons.group_outlined,
                    ),
                  ),
                ],
              ),
              _SLabel('Validity Period'),
              Row(
                children: [
                  Expanded(
                    child: _DateTile(
                      label: 'Starts',
                      date: _fmtDate(_startsAt),
                      onTap: () => _pickDate(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateTile(
                      label: 'Expires',
                      date: _fmtDate(_endsAt),
                      onTap: () => _pickDate(false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    foregroundColor: AppColors.textDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    disabledBackgroundColor: AppColors.border,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.textSecondary,
                          ),
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Create Coupon',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
//  Type Selector
// =============================================================================

class _TypeSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _TypeSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _TypeOpt(
          label: 'Percentage',
          sub: 'e.g. 10%',
          icon: Icons.percent_rounded,
          selected: value == 'percentage',
          color: AppColors.gold,
          onTap: () => onChanged('percentage'),
        ),
        const SizedBox(width: 10),
        _TypeOpt(
          label: 'Fixed Amount',
          sub: 'e.g. \$20',
          icon: Icons.attach_money_rounded,
          selected: value == 'fixed',
          color: const Color(0xFF60A5FA),
          onTap: () => onChanged('fixed'),
        ),
      ],
    );
  }
}

class _TypeOpt extends StatelessWidget {
  final String label;
  final String sub;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeOpt({
    required this.label,
    required this.sub,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.1) : AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color.withOpacity(0.45) : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? color : AppColors.textHint,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: selected ? color : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      sub,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                Icon(Icons.check_circle_rounded, size: 14, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
//  Date Tile
// =============================================================================

class _DateTile extends StatelessWidget {
  final String label;
  final String date;
  final VoidCallback onTap;
  const _DateTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 15,
              color: AppColors.textHint,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  Section Label
// =============================================================================

class _SLabel extends StatelessWidget {
  final String text;
  const _SLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// =============================================================================
//  Form Text Field
// =============================================================================

class _SField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String? hint;
  final bool numeric;
  final IconData? prefix;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? formatters;

  const _SField({
    required this.ctrl,
    required this.label,
    this.hint,
    this.numeric = false,
    this.prefix,
    this.validator,
    this.formatters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        inputFormatters: formatters,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
          prefixIcon: prefix != null
              ? Icon(prefix, size: 16, color: AppColors.textHint)
              : null,
          filled: true,
          fillColor: AppColors.surfaceAlt,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.textSecondary),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
//  Upper-case Formatter
// =============================================================================

class _UpperCaseFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) => next.copyWith(text: next.text.toUpperCase(), selection: next.selection);
}
