import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/admin_service.dart';

// =============================================================================
//  BRANDS PAGE
// =============================================================================

class AdminBrandsPage extends StatefulWidget {
  const AdminBrandsPage({super.key});

  @override
  State<AdminBrandsPage> createState() => _AdminBrandsPageState();
}

class _AdminBrandsPageState extends State<AdminBrandsPage> {
  final _service = sl<AdminService>();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List _brands = [];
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
      final res = await _service.getBrands(page: _page, search: _searchCtrl.text);
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _brands = reset ? data : [..._brands, ...data];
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
      final res = await _service.getBrands(page: _page, search: _searchCtrl.text);
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _brands = [..._brands, ...data];
        _lastPage = meta['last_page'] as int? ?? 1;
        _loadingMore = false;
      });
    } catch (_) {
      setState(() => _loadingMore = false);
    }
  }

  List get _filtered {
    if (_filter == 'all') return _brands;
    return _brands.where((b) {
      final active = b['is_active'] == true;
      return _filter == 'active' ? active : !active;
    }).toList();
  }

  int _count(String f) {
    if (f == 'all') return _brands.length;
    return _brands.where((b) {
      final active = b['is_active'] == true;
      return f == 'active' ? active : !active;
    }).length;
  }

  Future<void> _delete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: AppColors.error, size: 20),
          ),
          const SizedBox(width: 12),
          Text('Delete Brand', style: AppTextStyles.h3),
        ]),
        content: RichText(
          text: TextSpan(
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
            children: [
              const TextSpan(text: 'Delete '),
              TextSpan(
                  text: name,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700)),
              const TextSpan(text: '? This cannot be undone.'),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child:
                  Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _service.deleteBrand(id);
        _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppColors.error));
        }
      }
    }
  }

  Future<void> _toggleActive(Map<String, dynamic> brand) async {
    try {
      await _service.updateBrand(
        brand['id'] as String,
        {'is_active': !(brand['is_active'] == true)},
      );
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
      }
    }
  }

  Future<void> _showForm({Map<String, dynamic>? editing}) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _BrandFormSheet(
        service: _service,
        editing: editing,
        onSaved: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search brands...',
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
                      borderSide:
                          const BorderSide(color: AppColors.textSecondary)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _load(),
              ),
            ),
            const SizedBox(width: 10),
            _NewBtn(onPressed: () => _showForm()),
          ]),
        ),
        if (!_loading || _brands.isNotEmpty)
          _FilterBar(
            selected: _filter,
            counts: {'all': _count('all'), 'active': _count('active'), 'inactive': _count('inactive')},
            onSelect: (f) => setState(() => _filter = f),
          ),
        Expanded(
          child: _loading && _brands.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.textSecondary, strokeWidth: 2))
              : _error != null
                  ? _ErrorState(message: _error!, onRetry: _load)
                  : _filtered.isEmpty
                      ? _EmptyState(
                          label: 'brands',
                          isFiltered: _searchCtrl.text.isNotEmpty || _filter != 'all',
                          onNew: () => _showForm())
                      : RefreshIndicator(
                          onRefresh: () => _load(),
                          color: AppColors.textPrimary,
                          backgroundColor: AppColors.surface,
                          child: ListView.separated(
                            controller: _scrollCtrl,
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            itemCount: _filtered.length + (_loadingMore ? 1 : 0),
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              if (i == _filtered.length) {
                                return const Center(
                                    child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.textSecondary),
                                  ),
                                ));
                              }
                              final b = _filtered[i] as Map<String, dynamic>;
                              return _BrandCard(
                                brand: b,
                                onEdit: () => _showForm(editing: b),
                                onDelete: () =>
                                    _delete(b['id'] as String, b['name'] as String? ?? ''),
                                onToggle: () => _toggleActive(b),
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
//  BRAND CARD
// =============================================================================

class _BrandCard extends StatelessWidget {
  final Map<String, dynamic> brand;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;
  const _BrandCard(
      {required this.brand,
      required this.onEdit,
      required this.onDelete,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final name = brand['name'] as String? ?? '--';
    final logo = brand['logo'] as String?;
    final desc = brand['description'] as String?;
    final isActive = brand['is_active'] == true;
    final count = brand['products_count'] as int? ?? 0;
    final sortOrder = brand['sort_order'] as int? ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isActive ? AppColors.border : AppColors.border.withOpacity(0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          // Logo
          _BrandLogo(name: name, logoUrl: logo, isActive: isActive, size: 56),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary))),
                const SizedBox(width: 6),
                _StatusPill(isActive: isActive),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 11, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text('$count products',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary)),
                  ]),
                ),
                if (sortOrder > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.sort_rounded,
                          size: 11, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text('#$sortOrder',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary)),
                    ]),
                  ),
                ],
              ]),
              if (desc != null && desc.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(desc,
                    style: AppTextStyles.caption
                        .copyWith(fontSize: 11.5, color: AppColors.textHint),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ]),
          ),
          // Actions
          Column(mainAxisSize: MainAxisSize.min, children: [
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: isActive,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.success,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded,
                  color: AppColors.textSecondary, size: 18),
              color: AppColors.surfaceAlt,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.zero,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    const Icon(Icons.edit_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Text('Edit',
                        style: AppTextStyles.body2
                            .copyWith(color: AppColors.textPrimary)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    const Icon(Icons.delete_outline_rounded,
                        size: 16, color: AppColors.error),
                    const SizedBox(width: 10),
                    Text('Delete',
                        style: AppTextStyles.body2.copyWith(color: AppColors.error)),
                  ]),
                ),
              ],
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

// =============================================================================
//  BRAND LOGO WIDGET
// =============================================================================

class _BrandLogo extends StatelessWidget {
  final String name;
  final String? logoUrl;
  final bool isActive;
  final double size;
  const _BrandLogo(
      {required this.name,
      required this.logoUrl,
      required this.isActive,
      this.size = 48});

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isActive ? AppColors.border : AppColors.border.withOpacity(0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl != null && logoUrl!.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: logoUrl!,
              fit: BoxFit.contain,
              placeholder: (_, __) => Center(
                  child: Text(initial,
                      style: TextStyle(
                          fontSize: size * 0.35,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary))),
              errorWidget: (_, __, ___) => Center(
                  child: Text(initial,
                      style: TextStyle(
                          fontSize: size * 0.35,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary))),
            )
          : Center(
              child: Text(initial,
                  style: TextStyle(
                      fontSize: size * 0.35,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary))),
    );
  }
}

// =============================================================================
//  BRAND FORM SHEET
// =============================================================================

class _BrandFormSheet extends StatefulWidget {
  final AdminService service;
  final Map<String, dynamic>? editing;
  final VoidCallback onSaved;
  const _BrandFormSheet(
      {required this.service, this.editing, required this.onSaved});

  @override
  State<_BrandFormSheet> createState() => _BrandFormSheetState();
}

class _BrandFormSheetState extends State<_BrandFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _logoCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _sortCtrl;
  late bool _isActive;
  bool _saving = false;
  bool _previewError = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _nameCtrl = TextEditingController(text: e?['name'] as String? ?? '');
    _logoCtrl = TextEditingController(text: e?['logo'] as String? ?? '');
    _descCtrl =
        TextEditingController(text: e?['description'] as String? ?? '');
    _sortCtrl =
        TextEditingController(text: e?['sort_order']?.toString() ?? '');
    _isActive = e?['is_active'] == true || e == null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _logoCtrl.dispose();
    _descCtrl.dispose();
    _sortCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final data = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        if (_logoCtrl.text.trim().isNotEmpty) 'logo': _logoCtrl.text.trim(),
        if (_descCtrl.text.trim().isNotEmpty)
          'description': _descCtrl.text.trim(),
        if (_sortCtrl.text.trim().isNotEmpty)
          'sort_order': int.tryParse(_sortCtrl.text.trim()) ?? 0,
        'is_active': _isActive,
      };
      if (_isEditing) {
        await widget.service.updateBrand(widget.editing!['id'] as String, data);
      } else {
        await widget.service.createBrand(data);
      }
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString()), backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final logoUrl = _logoCtrl.text.trim();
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
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.storefront_outlined,
                      color: AppColors.info, size: 18),
                ),
                const SizedBox(width: 10),
                Text(_isEditing ? 'Edit Brand' : 'New Brand',
                    style: AppTextStyles.h3),
              ]),
              const SizedBox(height: 22),
              // Logo preview
              if (logoUrl.isNotEmpty) ...[
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _previewError
                        ? const Icon(Icons.broken_image_outlined,
                            color: AppColors.textHint)
                        : CachedNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.contain,
                            errorWidget: (_, __, ___) {
                              WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => setState(() => _previewError = true));
                              return const Icon(Icons.broken_image_outlined,
                                  color: AppColors.textHint);
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _SLabel('Brand Name'),
              _SField(
                ctrl: _nameCtrl,
                label: 'Name',
                hint: 'e.g. Apple',
                prefix: Icons.storefront_outlined,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              _SLabel('Logo URL (optional)'),
              _SField(
                ctrl: _logoCtrl,
                label: 'Logo URL',
                hint: 'https://example.com/logo.png',
                prefix: Icons.image_outlined,
                onChanged: (_) => setState(() => _previewError = false),
              ),
              _SLabel('Description (optional)'),
              _SField(
                ctrl: _descCtrl,
                label: 'Description',
                hint: 'Short brand description',
                prefix: Icons.notes_rounded,
                maxLines: 2,
              ),
              _SLabel('Sort Order (optional)'),
              _SField(
                ctrl: _sortCtrl,
                label: 'Sort Order',
                hint: '0',
                numeric: true,
                prefix: Icons.sort_rounded,
              ),
              const SizedBox(height: 4),
              Row(children: [
                Expanded(
                    child: Text('Active',
                        style: AppTextStyles.body2
                            .copyWith(color: AppColors.textPrimary))),
                Switch(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                  activeColor: AppColors.success,
                ),
              ]),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    foregroundColor: AppColors.textDark,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    disabledBackgroundColor: AppColors.border,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.textSecondary))
                      : Text(
                          _isEditing ? 'Save Changes' : 'Create Brand',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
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
//  CATEGORIES PAGE
// =============================================================================

class AdminCategoriesPage extends StatefulWidget {
  const AdminCategoriesPage({super.key});

  @override
  State<AdminCategoriesPage> createState() => _AdminCategoriesPageState();
}

class _AdminCategoriesPageState extends State<AdminCategoriesPage> {
  final _service = sl<AdminService>();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List _cats = [];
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
      final res =
          await _service.getCategories(page: _page, search: _searchCtrl.text);
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _cats = reset ? data : [..._cats, ...data];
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
      final res =
          await _service.getCategories(page: _page, search: _searchCtrl.text);
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _cats = [..._cats, ...data];
        _lastPage = meta['last_page'] as int? ?? 1;
        _loadingMore = false;
      });
    } catch (_) {
      setState(() => _loadingMore = false);
    }
  }

  List get _filtered {
    if (_filter == 'all') return _cats;
    return _cats.where((c) {
      final active = c['is_active'] == true;
      return _filter == 'active' ? active : !active;
    }).toList();
  }

  int _count(String f) {
    if (f == 'all') return _cats.length;
    return _cats.where((c) {
      final active = c['is_active'] == true;
      return f == 'active' ? active : !active;
    }).length;
  }

  Future<void> _delete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.12), shape: BoxShape.circle),
            child: const Icon(Icons.delete_outline_rounded,
                color: AppColors.error, size: 20),
          ),
          const SizedBox(width: 12),
          Text('Delete Category', style: AppTextStyles.h3),
        ]),
        content: RichText(
          text: TextSpan(
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
            children: [
              const TextSpan(text: 'Delete '),
              TextSpan(
                  text: name,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700)),
              const TextSpan(text: '? This cannot be undone.'),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary))),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _service.deleteCategory(id);
        _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(e.toString()), backgroundColor: AppColors.error));
        }
      }
    }
  }

  Future<void> _toggleActive(Map<String, dynamic> cat) async {
    try {
      await _service.updateCategory(
          cat['id'] as String, {'is_active': !(cat['is_active'] == true)});
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
      }
    }
  }

  Future<void> _showForm({Map<String, dynamic>? editing}) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CategoryFormSheet(
        service: _service,
        editing: editing,
        onSaved: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search categories...',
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
                      borderSide:
                          const BorderSide(color: AppColors.textSecondary)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _load(),
              ),
            ),
            const SizedBox(width: 10),
            _NewBtn(onPressed: () => _showForm()),
          ]),
        ),
        if (!_loading || _cats.isNotEmpty)
          _FilterBar(
            selected: _filter,
            counts: {
              'all': _count('all'),
              'active': _count('active'),
              'inactive': _count('inactive')
            },
            onSelect: (f) => setState(() => _filter = f),
          ),
        Expanded(
          child: _loading && _cats.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.textSecondary, strokeWidth: 2))
              : _error != null
                  ? _ErrorState(message: _error!, onRetry: _load)
                  : _filtered.isEmpty
                      ? _EmptyState(
                          label: 'categories',
                          isFiltered:
                              _searchCtrl.text.isNotEmpty || _filter != 'all',
                          onNew: () => _showForm())
                      : RefreshIndicator(
                          onRefresh: () => _load(),
                          color: AppColors.textPrimary,
                          backgroundColor: AppColors.surface,
                          child: ListView.separated(
                            controller: _scrollCtrl,
                            padding:
                                const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            itemCount:
                                _filtered.length + (_loadingMore ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              if (i == _filtered.length) {
                                return const Center(
                                    child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.textSecondary),
                                  ),
                                ));
                              }
                              final c = _filtered[i] as Map<String, dynamic>;
                              return _CategoryCard(
                                category: c,
                                onEdit: () => _showForm(editing: c),
                                onDelete: () => _delete(c['id'] as String,
                                    c['name'] as String? ?? ''),
                                onToggle: () => _toggleActive(c),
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
//  CATEGORY CARD
// =============================================================================

class _CategoryCard extends StatelessWidget {
  final Map<String, dynamic> category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;
  const _CategoryCard(
      {required this.category,
      required this.onEdit,
      required this.onDelete,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final name = category['name'] as String? ?? '--';
    final icon = category['icon'] as String?;
    final image = category['image'] as String?;
    final desc = category['description'] as String?;
    final isActive = category['is_active'] == true;
    final count = category['products_count'] as int? ?? 0;
    final sortOrder = category['sort_order'] as int? ?? 0;
    final parentId = category['parent_id'];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isActive ? AppColors.border : AppColors.border.withOpacity(0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          // Icon/Image
          _CategoryIcon(
              name: name, iconName: icon, imageUrl: image, isActive: isActive),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary))),
                const SizedBox(width: 6),
                _StatusPill(isActive: isActive),
              ]),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 4, children: [
                _InfoChip(
                    icon: Icons.inventory_2_outlined,
                    label: '$count products'),
                if (sortOrder > 0)
                  _InfoChip(icon: Icons.sort_rounded, label: '#$sortOrder'),
                if (parentId != null)
                  _InfoChip(
                      icon: Icons.account_tree_outlined, label: 'Sub-category'),
              ]),
              if (desc != null && desc.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(desc,
                    style: AppTextStyles.caption
                        .copyWith(fontSize: 11.5, color: AppColors.textHint),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ]),
          ),
          // Actions
          Column(mainAxisSize: MainAxisSize.min, children: [
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: isActive,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.success,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded,
                  color: AppColors.textSecondary, size: 18),
              color: AppColors.surfaceAlt,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.zero,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    const Icon(Icons.edit_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Text('Edit',
                        style: AppTextStyles.body2
                            .copyWith(color: AppColors.textPrimary)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    const Icon(Icons.delete_outline_rounded,
                        size: 16, color: AppColors.error),
                    const SizedBox(width: 10),
                    Text('Delete',
                        style:
                            AppTextStyles.body2.copyWith(color: AppColors.error)),
                  ]),
                ),
              ],
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

// =============================================================================
//  CATEGORY ICON WIDGET
// =============================================================================

class _CategoryIcon extends StatelessWidget {
  final String name;
  final String? iconName;
  final String? imageUrl;
  final bool isActive;
  const _CategoryIcon(
      {required this.name,
      required this.iconName,
      required this.imageUrl,
      required this.isActive});

  // Map common icon names to Material icons
  IconData _resolveIcon(String? n) {
    switch (n) {
      case 'phone_android':
        return Icons.phone_android;
      case 'headphones':
        return Icons.headphones;
      case 'watch':
        return Icons.watch;
      case 'cable':
        return Icons.cable;
      case 'tablet':
        return Icons.tablet;
      case 'laptop':
        return Icons.laptop;
      case 'camera':
        return Icons.camera_alt_outlined;
      case 'speaker':
        return Icons.speaker;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isActive ? AppColors.border : AppColors.border.withOpacity(0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Icon(
                  _resolveIcon(iconName),
                  size: 24,
                  color: isActive
                      ? AppColors.info
                      : AppColors.textHint),
            )
          : Icon(
              _resolveIcon(iconName),
              size: 24,
              color: isActive ? AppColors.info : AppColors.textHint),
    );
  }
}

// =============================================================================
//  CATEGORY FORM SHEET
// =============================================================================

class _CategoryFormSheet extends StatefulWidget {
  final AdminService service;
  final Map<String, dynamic>? editing;
  final VoidCallback onSaved;
  const _CategoryFormSheet(
      {required this.service, this.editing, required this.onSaved});

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _iconCtrl;
  late final TextEditingController _imageCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _sortCtrl;
  late bool _isActive;
  bool _saving = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _nameCtrl = TextEditingController(text: e?['name'] as String? ?? '');
    _iconCtrl = TextEditingController(text: e?['icon'] as String? ?? '');
    _imageCtrl = TextEditingController(text: e?['image'] as String? ?? '');
    _descCtrl =
        TextEditingController(text: e?['description'] as String? ?? '');
    _sortCtrl =
        TextEditingController(text: e?['sort_order']?.toString() ?? '');
    _isActive = e?['is_active'] == true || e == null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _iconCtrl.dispose();
    _imageCtrl.dispose();
    _descCtrl.dispose();
    _sortCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final data = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        if (_iconCtrl.text.trim().isNotEmpty) 'icon': _iconCtrl.text.trim(),
        if (_imageCtrl.text.trim().isNotEmpty)
          'image': _imageCtrl.text.trim(),
        if (_descCtrl.text.trim().isNotEmpty)
          'description': _descCtrl.text.trim(),
        if (_sortCtrl.text.trim().isNotEmpty)
          'sort_order': int.tryParse(_sortCtrl.text.trim()) ?? 0,
        'is_active': _isActive,
      };
      if (_isEditing) {
        await widget.service
            .updateCategory(widget.editing!['id'] as String, data);
      } else {
        await widget.service.createCategory(data);
      }
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString()), backgroundColor: AppColors.error));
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
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.category_outlined,
                      color: AppColors.success, size: 18),
                ),
                const SizedBox(width: 10),
                Text(_isEditing ? 'Edit Category' : 'New Category',
                    style: AppTextStyles.h3),
              ]),
              const SizedBox(height: 22),
              _SLabel('Category Name'),
              _SField(
                ctrl: _nameCtrl,
                label: 'Name',
                hint: 'e.g. Smartphones',
                prefix: Icons.category_outlined,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              _SLabel('Icon Name (optional)'),
              _SField(
                ctrl: _iconCtrl,
                label: 'Icon',
                hint: 'e.g. phone_android, headphones, watch',
                prefix: Icons.insert_emoticon_outlined,
              ),
              _SLabel('Image URL (optional)'),
              _SField(
                ctrl: _imageCtrl,
                label: 'Image URL',
                hint: 'https://example.com/category.jpg',
                prefix: Icons.image_outlined,
              ),
              _SLabel('Description (optional)'),
              _SField(
                ctrl: _descCtrl,
                label: 'Description',
                hint: 'Short category description',
                prefix: Icons.notes_rounded,
                maxLines: 2,
              ),
              _SLabel('Sort Order (optional)'),
              _SField(
                ctrl: _sortCtrl,
                label: 'Sort Order',
                hint: '0',
                numeric: true,
                prefix: Icons.sort_rounded,
              ),
              const SizedBox(height: 4),
              Row(children: [
                Expanded(
                    child: Text('Active',
                        style: AppTextStyles.body2
                            .copyWith(color: AppColors.textPrimary))),
                Switch(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                  activeColor: AppColors.success,
                ),
              ]),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    foregroundColor: AppColors.textDark,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    disabledBackgroundColor: AppColors.border,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.textSecondary))
                      : Text(
                          _isEditing ? 'Save Changes' : 'Create Category',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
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
//  SHARED WIDGETS
// =============================================================================

class _NewBtn extends StatelessWidget {
  final VoidCallback onPressed;
  const _NewBtn({required this.onPressed});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('New',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.textPrimary,
          foregroundColor: AppColors.textDark,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        ),
      );
}

class _FilterBar extends StatelessWidget {
  final String selected;
  final Map<String, int> counts;
  final ValueChanged<String> onSelect;
  const _FilterBar(
      {required this.selected,
      required this.counts,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const filters = [('all', 'All'), ('active', 'Active'), ('inactive', 'Inactive')];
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isSel ? AppColors.textPrimary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: isSel ? AppColors.textPrimary : AppColors.border),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(f.$2,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isSel
                            ? AppColors.textDark
                            : AppColors.textSecondary,
                      )),
                  if (count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: isSel
                            ? AppColors.textDark.withOpacity(0.12)
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$count',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSel
                                ? AppColors.textDark
                                : AppColors.textSecondary,
                          )),
                    ),
                  ],
                ]),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool isActive;
  const _StatusPill({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final c = isActive ? AppColors.success : AppColors.textHint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withOpacity(0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
            isActive
                ? Icons.check_circle_outline
                : Icons.pause_circle_outline,
            size: 10,
            color: c),
        const SizedBox(width: 3),
        Text(isActive ? 'Active' : 'Inactive',
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w700, color: c)),
      ]),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 11, color: AppColors.textHint),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
        ]),
      );
}

class _EmptyState extends StatelessWidget {
  final String label;
  final bool isFiltered;
  final VoidCallback onNew;
  const _EmptyState(
      {required this.label, required this.isFiltered, required this.onNew});

  @override
  Widget build(BuildContext context) => Center(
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
                    border: Border.all(color: AppColors.border)),
                child: const Icon(Icons.storefront_outlined,
                    size: 36, color: AppColors.textHint),
              ),
              const SizedBox(height: 20),
              Text(isFiltered ? 'No $label found' : 'No $label yet',
                  style: AppTextStyles.h3.copyWith(fontSize: 17)),
              const SizedBox(height: 8),
              Text(
                isFiltered
                    ? 'Try adjusting your search or filter'
                    : 'Create your first ${label.replaceAll('s', '')} to get started',
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
              if (!isFiltered) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onNew,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text('Create ${label[0].toUpperCase()}${label.substring(1)}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    foregroundColor: AppColors.textDark,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ],
          ),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
            ],
          ),
        ),
      );
}

// =============================================================================
//  SHARED FORM FIELDS
// =============================================================================

class _SLabel extends StatelessWidget {
  final String text;
  const _SLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 2),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.3)),
      );
}

class _SField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String? hint;
  final bool numeric;
  final IconData? prefix;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  const _SField({
    required this.ctrl,
    required this.label,
    this.hint,
    this.numeric = false,
    this.prefix,
    this.validator,
    this.formatters,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          onChanged: onChanged,
          style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500),
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          inputFormatters: formatters,
          validator: validator,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            labelStyle:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            hintStyle:
                const TextStyle(color: AppColors.textHint, fontSize: 13),
            prefixIcon: prefix != null
                ? Icon(prefix, size: 16, color: AppColors.textHint)
                : null,
            filled: true,
            fillColor: AppColors.surfaceAlt,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.textSecondary)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.error)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.error)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          ),
        ),
      );
}