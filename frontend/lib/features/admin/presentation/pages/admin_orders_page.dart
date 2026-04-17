import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/admin_service.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final _service = sl<AdminService>();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  String _statusFilter = '';
  List _orders = [];
  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  static const _statuses = [
    '',
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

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
      final res = await _service.getOrders(
        page: _page,
        status: _statusFilter,
        search: _searchCtrl.text,
      );
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _orders = reset ? data : [..._orders, ...data];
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
      final res = await _service.getOrders(
        page: _page,
        status: _statusFilter,
        search: _searchCtrl.text,
      );
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _orders = [..._orders, ...data];
        _lastPage = meta['last_page'] as int? ?? 1;
        _loadingMore = false;
      });
    } catch (_) {
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _showStatusSheet(Map<String, dynamic> order) async {
    final orderNumber = order['order_number'] as String? ?? '';
    final current = order['status'] as String? ?? '';

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _StatusBottomSheet(
        orderNumber: orderNumber,
        current: current,
        onSelected: (newStatus) async {
          try {
            await _service.updateOrderStatus(orderNumber, newStatus);
            _load();
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(e.toString()),
                  backgroundColor: AppColors.error));
            }
          }
        },
      ),
    );
  }

  Future<void> _showOrderDetail(Map<String, dynamic> order) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _OrderDetailSheet(
        order: order,
        onChangeStatus: () {
          Navigator.pop(context);
          _showStatusSheet(order);
        },
      ),
    );
  }

  int _count(String s) {
    if (s == '') return _orders.length;
    return _orders.where((o) => o['status'] == s).length;
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // ── Search bar ──
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: TextField(
          controller: _searchCtrl,
          style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search order # or customer...',
            hintStyle: AppTextStyles.caption,
            prefixIcon: const Icon(Icons.search_rounded,
                size: 18, color: AppColors.textSecondary),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.textSecondary),
                    onPressed: () {
                      _searchCtrl.clear();
                      _load();
                    })
                : null,
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.textSecondary)),
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _load(),
        ),
      ),
      // ── Status filter chips ──
      if (!_loading || _orders.isNotEmpty)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: _statuses.map((s) {
              final isSel = _statusFilter == s;
              final label = s.isEmpty ? 'All' : _cap(s);
              final color = _statusColor(s.isEmpty ? '' : s);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    setState(() => _statusFilter = s);
                    _load();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSel
                          ? (s.isEmpty
                              ? AppColors.textPrimary
                              : color.withOpacity(0.15))
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isSel
                              ? (s.isEmpty ? AppColors.textPrimary : color)
                              : AppColors.border),
                    ),
                    child: Text(label,
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isSel
                                ? (s.isEmpty ? AppColors.textDark : color)
                                : AppColors.textSecondary)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      // ── List ──
      Expanded(
        child: _loading && _orders.isEmpty
            ? const Center(
                child: CircularProgressIndicator(
                    color: AppColors.textSecondary, strokeWidth: 2))
            : _error != null
                ? _ErrorState(message: _error!, onRetry: _load)
                : _orders.isEmpty
                    ? _EmptyState(hasFilter: _searchCtrl.text.isNotEmpty ||
                        _statusFilter.isNotEmpty)
                    : RefreshIndicator(
                        onRefresh: () => _load(),
                        color: AppColors.textPrimary,
                        backgroundColor: AppColors.surface,
                        child: ListView.separated(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: _orders.length + (_loadingMore ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            if (i == _orders.length) {
                              return const Center(
                                  child: Padding(
                                padding: EdgeInsets.all(16),
                                child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.textSecondary)),
                              ));
                            }
                            final o = _orders[i] as Map<String, dynamic>;
                            return _OrderCard(
                              order: o,
                              onTap: () => _showOrderDetail(o),
                              onChangeStatus: () => _showStatusSheet(o),
                            );
                          },
                        ),
                      ),
      ),
    ]);
  }
}

// =============================================================================
//  ORDER CARD
// =============================================================================

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onTap;
  final VoidCallback onChangeStatus;
  const _OrderCard(
      {required this.order,
      required this.onTap,
      required this.onChangeStatus});

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? '';
    final statusColor = _statusColor(status);
    final orderNum = order['order_number'] as String? ?? '—';
    final customer = order['customer_name'] as String? ??
        (order['user'] as Map?)?['full_name'] as String? ??
        '—';
    final total = order['total']?.toString() ?? '0';
    final date = _fmtDate(order['created_at']?.toString());
    final itemCount = order['items_count'] as int? ??
        (order['items'] as List?)?.length;

    final initials = customer.trim().isNotEmpty
        ? customer
            .trim()
            .split(' ')
            .take(2)
            .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
            .join()
        : '?';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Avatar
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(initials,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: statusColor)),
              ),
            ),
            const SizedBox(width: 12),
            // Main info
            Expanded(
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Text('#$orderNum',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary)),
                  const SizedBox(width: 8),
                  _StatusPill(status: status, color: statusColor),
                ]),
                const SizedBox(height: 4),
                Text(customer,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 11, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Text(date,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textHint)),
                  if (itemCount != null) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.shopping_bag_outlined,
                        size: 11, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text('$itemCount item${itemCount == 1 ? '' : 's'}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textHint)),
                  ],
                ]),
              ]),
            ),
            // Right side
            Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('\$$total',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.success)),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: onChangeStatus,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.swap_horiz_rounded,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        const Text('Status',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary)),
                      ]),
                    ),
                  ),
                ]),
          ]),
        ),
      ),
    );
  }
}

// =============================================================================
//  ORDER DETAIL BOTTOM SHEET
// =============================================================================

class _OrderDetailSheet extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onChangeStatus;
  const _OrderDetailSheet(
      {required this.order, required this.onChangeStatus});

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? '';
    final statusColor = _statusColor(status);
    final orderNum = order['order_number'] as String? ?? '—';
    final customer = order['customer_name'] as String? ??
        (order['user'] as Map?)?['full_name'] as String? ??
        '—';
    final email = (order['user'] as Map?)?['email'] as String?;
    final total = order['total']?.toString() ?? '0';
    final date = _fmtDate(order['created_at']?.toString());
    final address = order['shipping_address'] as String? ??
        order['address'] as String?;
    final items = order['items'] as List? ?? [];
    final notes = order['notes'] as String?;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          // Handle
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Order #$orderNum',
                      style: AppTextStyles.h3
                          .copyWith(fontSize: 17)),
                  const SizedBox(height: 4),
                  _StatusPill(status: status, color: statusColor),
                ]),
              ),
              FilledButton.icon(
                onPressed: onChangeStatus,
                icon: const Icon(Icons.swap_horiz_rounded, size: 15),
                label: const Text('Update',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                style: FilledButton.styleFrom(
                  backgroundColor: statusColor.withOpacity(0.15),
                  foregroundColor: statusColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  elevation: 0,
                ),
              ),
            ]),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                // Customer
                _DetailSection(title: 'Customer', children: [
                  _DetailRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Name',
                      value: customer),
                  if (email != null)
                    _DetailRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: email),
                ]),
                const SizedBox(height: 16),
                // Order info
                _DetailSection(title: 'Order Info', children: [
                  _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Date',
                      value: date),
                  _DetailRow(
                      icon: Icons.attach_money_rounded,
                      label: 'Total',
                      value: '\$$total',
                      valueColor: AppColors.success),
                  if (address != null && address.isNotEmpty)
                    _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Address',
                        value: address),
                  if (notes != null && notes.isNotEmpty)
                    _DetailRow(
                        icon: Icons.notes_rounded,
                        label: 'Notes',
                        value: notes),
                ]),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _DetailSection(
                    title: 'Items (${items.length})',
                    children: items.map((item) {
                      final it = item as Map<String, dynamic>;
                      final name = it['product_name'] as String? ??
                          (it['product'] as Map?)?['name'] as String? ??
                          '—';
                      final qty = it['quantity']?.toString() ?? '1';
                      final price = it['price']?.toString() ?? '0';
                      return _OrderItemRow(
                          name: name, qty: qty, price: price);
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _DetailSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.4)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  const Divider(height: 1, color: AppColors.border,
                      indent: 16, endIndent: 16),
              ],
            ]),
          ),
        ],
      );
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const _DetailRow(
      {required this.icon,
      required this.label,
      required this.value,
      this.valueColor});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Icon(icon, size: 15, color: AppColors.textHint),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.textSecondary)),
          const Spacer(),
          Flexible(
            child: Text(value,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppColors.textPrimary),
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      );
}

class _OrderItemRow extends StatelessWidget {
  final String name;
  final String qty;
  final String price;
  const _OrderItemRow(
      {required this.name, required this.qty, required this.price});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.phone_android_outlined,
                size: 14, color: AppColors.textHint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Text('×$qty',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Text('\$$price',
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success)),
        ]),
      );
}

// =============================================================================
//  STATUS BOTTOM SHEET
// =============================================================================

class _StatusBottomSheet extends StatefulWidget {
  final String orderNumber;
  final String current;
  final ValueChanged<String> onSelected;
  const _StatusBottomSheet(
      {required this.orderNumber,
      required this.current,
      required this.onSelected});

  @override
  State<_StatusBottomSheet> createState() => _StatusBottomSheetState();
}

class _StatusBottomSheetState extends State<_StatusBottomSheet> {
  late String _selected;
  bool _saving = false;

  static const _statuses = [
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.current;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2))),
          ),
        ),
        Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.swap_horiz_rounded,
                color: AppColors.info, size: 18),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Update Status', style: AppTextStyles.h3),
            Text('Order #${widget.orderNumber}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ]),
        ]),
        const SizedBox(height: 20),
        ..._statuses.map((s) {
          final color = _statusColor(s);
          final isSel = _selected == s;
          return GestureDetector(
            onTap: () => setState(() => _selected = s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSel ? color.withOpacity(0.1) : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: isSel ? color : AppColors.border, width: isSel ? 1.5 : 1),
              ),
              child: Row(children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                      color: isSel ? color : AppColors.textHint,
                      shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Text(_cap(s),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                        color: isSel ? color : AppColors.textSecondary)),
                const Spacer(),
                if (isSel)
                  Icon(Icons.check_circle_rounded, size: 18, color: color),
              ]),
            ),
          );
        }),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: (_saving || _selected == widget.current)
                ? null
                : () async {
                    setState(() => _saving = true);
                    Navigator.pop(context);
                    widget.onSelected(_selected);
                  },
            style: FilledButton.styleFrom(
              backgroundColor: _statusColor(_selected),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              disabledBackgroundColor: AppColors.border,
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : Text(
                    _selected == widget.current
                        ? 'No Changes'
                        : 'Set to ${_cap(_selected)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
      ]),
    );
  }
}

// =============================================================================
//  SHARED HELPERS / WIDGETS
// =============================================================================

class _StatusPill extends StatelessWidget {
  final String status;
  final Color color;
  const _StatusPill({required this.status, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(_cap(status.isEmpty ? 'all' : status),
              style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: color)),
        ]),
      );
}

class _EmptyState extends StatelessWidget {
  final bool hasFilter;
  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.receipt_long_outlined,
                  size: 36, color: AppColors.textHint),
            ),
            const SizedBox(height: 20),
            Text(hasFilter ? 'No orders found' : 'No orders yet',
                style: AppTextStyles.h3.copyWith(fontSize: 17)),
            const SizedBox(height: 8),
            Text(
              hasFilter
                  ? 'Try adjusting your search or filter'
                  : 'Orders will appear here once customers start purchasing',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
          ]),
        ),
      );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded,
                size: 52, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text('Something went wrong', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text(message,
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ]),
        ),
      );
}

Color _statusColor(String s) {
  switch (s) {
    case 'delivered': return AppColors.success;
    case 'cancelled': return AppColors.error;
    case 'pending': return AppColors.warning;
    case 'processing': return AppColors.info;
    case 'shipped': return const Color(0xFF8B5CF6);
    default: return AppColors.textSecondary;
  }
}

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _fmtDate(String? raw) {
  if (raw == null || raw.isEmpty) return '—';
  try {
    final dt = DateTime.parse(raw);
    final months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  } catch (_) {
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }
}