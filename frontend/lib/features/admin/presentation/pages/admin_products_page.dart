import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/admin_service.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final _service = sl<AdminService>();
  final _searchCtrl = TextEditingController();
  bool? _activeFilter;
  List _products = [];
  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = true}) async {
    if (reset) _page = 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _service.getProducts(
        page: _page,
        search: _searchCtrl.text,
        isActive: _activeFilter,
      );
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _products = reset ? data : [..._products, ...data];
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

  Future<void> _delete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Product', style: AppTextStyles.h3),
        content: Text(
          'Are you sure you want to delete "$name"?',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _service.deleteProduct(id);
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

  Future<void> _toggle(String id, bool current) async {
    try {
      await _service.toggleProductActive(id, current);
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

  Future<void> _showForm([Map<String, dynamic>? product]) async {
    List brands = [];
    List categories = [];
    try {
      final bRes = await _service.getBrands();
      final cRes = await _service.getCategories();
      brands = bRes['data'] as List? ?? [];
      categories = cRes['data'] as List? ?? [];
    } catch (_) {}
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProductForm(
        service: _service,
        product: product,
        brands: brands,
        categories: categories,
        onSaved: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        backgroundColor: AppColors.gold,
        child: const Icon(Icons.add, color: AppColors.textDark),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  style: AppTextStyles.body2,
                  decoration: InputDecoration(
                    hintText: 'Search products…',
                    hintStyle: AppTextStyles.caption,
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onSubmitted: (_) => _load(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: _activeFilter == null,
                      onTap: () {
                        setState(() => _activeFilter = null);
                        _load();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Active',
                      selected: _activeFilter == true,
                      onTap: () {
                        setState(() => _activeFilter = true);
                        _load();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Inactive',
                      selected: _activeFilter == false,
                      onTap: () {
                        setState(() => _activeFilter = false);
                        _load();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading && _products.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  )
                : _products.isEmpty
                ? const Center(child: Text('No products found'))
                : RefreshIndicator(
                    onRefresh: () => _load(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      itemCount: _products.length + (_page < _lastPage ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        if (i == _products.length) {
                          return TextButton(
                            onPressed: () {
                              _page++;
                              _load(reset: false);
                            },
                            child: const Text('Load More'),
                          );
                        }
                        final p = _products[i] as Map<String, dynamic>;
                        final isActive = p['is_active'] == true;
                        final stock = p['stock_quantity'] ?? 0;
                        final lowStock = stock < 5;
                        final thumbnail = p['thumbnail'] as String?;
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Thumbnail
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: thumbnail != null && thumbnail.isNotEmpty
                                    ? Image.network(
                                        thumbnail,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _thumbFallback(),
                                      )
                                    : _thumbFallback(),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p['name'] ?? '—',
                                      style: AppTextStyles.body2.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          '\$${p['price']}',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.success,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Stock: $stock',
                                          style: AppTextStyles.caption.copyWith(
                                            color: lowStock
                                                ? AppColors.warning
                                                : AppColors.textHint,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (p['brand'] != null)
                                      Text(
                                        (p['brand'] as Map)['name'] ?? '',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.textHint,
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Switch(
                                    value: isActive,
                                    onChanged: (_) =>
                                        _toggle(p['id'] as String, isActive),
                                    activeColor: AppColors.success,
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: AppColors.info,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => _showForm(p),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => _delete(
                                          p['id'] as String,
                                          p['name'] as String? ?? '',
                                        ),
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(
                                            color: AppColors.error,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _thumbFallback() => Container(
    width: 56,
    height: 56,
    color: AppColors.surfaceAlt,
    child: const Icon(Icons.phone_android, color: AppColors.textHint, size: 28),
  );
}

// ─── Product Form ─────────────────────────────────────────────────────────────

class _ProductForm extends StatefulWidget {
  final AdminService service;
  final Map<String, dynamic>? product;
  final List brands;
  final List categories;
  final VoidCallback onSaved;

  const _ProductForm({
    required this.service,
    required this.product,
    required this.brands,
    required this.categories,
    required this.onSaved,
  });

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _origPriceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _shortDescCtrl;
  late final TextEditingController _thumbnailCtrl;

  String? _brandId;
  String? _categoryId;
  bool _isActive = true;
  bool _isFeatured = false;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?['name'] ?? '');
    _priceCtrl = TextEditingController(text: p?['price']?.toString() ?? '');
    _origPriceCtrl = TextEditingController(
      text: p?['original_price']?.toString() ?? '',
    );
    _stockCtrl = TextEditingController(
      text: p?['stock_quantity']?.toString() ?? '',
    );
    _shortDescCtrl = TextEditingController(text: p?['short_description'] ?? '');
    _thumbnailCtrl = TextEditingController(text: p?['thumbnail'] ?? '');
    _brandId = (p?['brand'] as Map<String, dynamic>?)?['id'] as String?;
    _categoryId = (p?['category'] as Map<String, dynamic>?)?['id'] as String?;
    _isActive = p?['is_active'] as bool? ?? true;
    _isFeatured = p?['is_featured'] as bool? ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _origPriceCtrl.dispose();
    _stockCtrl.dispose();
    _shortDescCtrl.dispose();
    _thumbnailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = <String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'price': double.parse(_priceCtrl.text.trim()),
      'stock_quantity': int.parse(_stockCtrl.text.trim()),
      'is_active': _isActive,
      'is_featured': _isFeatured,
      if (_origPriceCtrl.text.trim().isNotEmpty)
        'original_price': double.parse(_origPriceCtrl.text.trim()),
      if (_shortDescCtrl.text.trim().isNotEmpty)
        'short_description': _shortDescCtrl.text.trim(),
      if (_brandId != null) 'brand_id': _brandId,
      if (_categoryId != null) 'category_id': _categoryId,
      if (_thumbnailCtrl.text.trim().isNotEmpty)
        'images': [
          {
            'image_url': _thumbnailCtrl.text.trim(),
            'is_primary': true,
            'sort_order': 0,
          },
        ],
    };

    try {
      if (_isEdit) {
        await widget.service.updateProduct(
          widget.product!['id'] as String,
          data,
        );
      } else {
        await widget.service.createProduct(data);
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

  InputDecoration _dec(String label) => InputDecoration(
    labelText: label,
    labelStyle: AppTextStyles.caption,
    filled: true,
    fillColor: AppColors.surfaceAlt,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEdit ? 'Edit Product' : 'Add Product',
                    style: AppTextStyles.h3,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Thumbnail preview
              if (_thumbnailCtrl.text.isNotEmpty) ...[
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _thumbnailCtrl.text,
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 120,
                        width: 120,
                        color: AppColors.surfaceAlt,
                        child: const Icon(
                          Icons.broken_image,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              TextFormField(
                controller: _thumbnailCtrl,
                style: AppTextStyles.body2,
                decoration: _dec('Image URL'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nameCtrl,
                style: AppTextStyles.body2,
                decoration: _dec('Product Name *'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      style: AppTextStyles.body2,
                      decoration: _dec('Price *'),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        if (double.tryParse(v.trim()) == null) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _origPriceCtrl,
                      style: AppTextStyles.body2,
                      decoration: _dec('Original Price'),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v != null &&
                            v.trim().isNotEmpty &&
                            double.tryParse(v.trim()) == null) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _stockCtrl,
                style: AppTextStyles.body2,
                decoration: _dec('Stock Quantity *'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (int.tryParse(v.trim()) == null) return 'Must be integer';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _brandId,
                dropdownColor: AppColors.surface,
                style: AppTextStyles.body2,
                decoration: _dec('Brand'),
                items: widget.brands
                    .map(
                      (b) => DropdownMenuItem<String>(
                        value: (b as Map<String, dynamic>)['id'] as String,
                        child: Text(b['name'] as String? ?? ''),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _brandId = v),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _categoryId,
                dropdownColor: AppColors.surface,
                style: AppTextStyles.body2,
                decoration: _dec('Category'),
                items: widget.categories
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: (c as Map<String, dynamic>)['id'] as String,
                        child: Text(c['name'] as String? ?? ''),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _shortDescCtrl,
                style: AppTextStyles.body2,
                decoration: _dec('Short Description'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _ToggleTile(
                      label: 'Active',
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ToggleTile(
                      label: 'Featured',
                      value: _isFeatured,
                      onChanged: (v) => setState(() => _isFeatured = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.textDark,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEdit ? 'Save Changes' : 'Create Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.caption),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.success,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: selected ? AppColors.textDark : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
