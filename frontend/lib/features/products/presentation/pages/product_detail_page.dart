import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/images/network_image_widget.dart';
import '../../../cart/data/models/cart_item_model.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../wishlist/data/models/wishlist_item_model.dart';
import '../../../wishlist/presentation/bloc/wishlist_bloc.dart';
import '../../data/models/product_model.dart';
import '../../domain/entities/product_entity.dart';

class ProductDetailPage extends StatefulWidget {
  final String slug;

  const ProductDetailPage({super.key, required this.slug});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final ApiClient _apiClient = sl<ApiClient>();
  ProductEntity? _product;
  bool _isLoading = true;
  String? _error;
  int _currentImageIndex = 0;
  int _selectedVariantIndex = -1;
  int _quantity = 1;
  final PageController _imageController = PageController();

  // Extra detail data not in ProductEntity
  List<Map<String, dynamic>> _images = [];
  List<Map<String, dynamic>> _variants = [];
  Map<String, dynamic> _specs = {};
  String? _shortDescription;
  int _viewCount = 0;
  int _soldCount = 0;
  String? _brandLogo;
  String? _categoryName;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _apiClient.get(
        '${ApiConstants.products}/${widget.slug}',
      );
      final data = response.data['data'] as Map<String, dynamic>;

      _images =
          (data['images'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      _variants =
          (data['variants'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      _specs = data['specs'] is Map
          ? Map<String, dynamic>.from(data['specs'])
          : {};
      _shortDescription = data['short_description'];
      _viewCount = data['view_count'] ?? 0;
      _soldCount = data['sold_count'] ?? 0;
      _brandLogo = data['brand']?['logo'];
      _categoryName = data['category']?['name'];

      setState(() {
        _product = ProductModel.fromJson(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  double get _effectivePrice {
    if (_selectedVariantIndex >= 0 &&
        _selectedVariantIndex < _variants.length) {
      return double.tryParse(
            _variants[_selectedVariantIndex]['price'].toString(),
          ) ??
          _product!.price;
    }
    return _product!.price;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.textPrimary),
            )
          : _error != null
          ? _buildError()
          : _buildContent(),
      bottomNavigationBar: _product != null ? _buildBottomBar() : null,
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          Text('Failed to load product', style: AppTextStyles.body1),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _loadProduct,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.textPrimary,
              foregroundColor: AppColors.background,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final product = _product!;
    return CustomScrollView(
      slivers: [
        // Image gallery with app bar
        SliverAppBar(
          expandedHeight: 400,
          pinned: true,
          backgroundColor: AppColors.surface,
          leading: _circleButton(
            Icons.arrow_back,
            () => Navigator.of(context).pop(),
          ),
          actions: [
            _circleButton(Icons.share_outlined, () {}),
            const SizedBox(width: 4),
            BlocBuilder<WishlistBloc, WishlistState>(
              buildWhen: (prev, curr) =>
                  curr is WishlistLoaded || curr is WishlistInitial,
              builder: (context, state) {
                final isWished = context.read<WishlistBloc>().isWishlisted(
                  _product?.id ?? '',
                );
                return _circleButton(
                  isWished ? Icons.favorite : Icons.favorite_border,
                  () {
                    if (_product == null) return;
                    HapticFeedback.mediumImpact();
                    final wishItem = WishlistItemModel(
                      id: 'wish_${_product!.id}',
                      productId: _product!.id,
                      name: _product!.name,
                      slug: _product!.slug,
                      thumbnail: _product!.thumbnail,
                      price: _product!.price,
                      originalPrice: _product!.originalPrice,
                      stockQuantity: _product!.stockQuantity,
                      brandName: _product!.brandName,
                      categoryName: _product!.categoryName,
                      rating: _product!.rating,
                      reviewCount: _product!.reviewCount,
                      addedAt: DateTime.now(),
                    );
                    context.read<WishlistBloc>().add(
                      WishlistToggleItem(item: wishItem),
                    );
                  },
                  iconColor: isWished ? AppColors.error : Colors.white,
                );
              },
            ),
            const SizedBox(width: 8),
          ],
          flexibleSpace: FlexibleSpaceBar(background: _buildImageGallery()),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand & Category row
                Row(
                  children: [
                    if (_brandLogo != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: NetworkImageWidget(
                          imageUrl: _brandLogo!,
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (product.brandName != null)
                      Text(
                        product.brandName!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (_categoryName != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '•',
                          style: TextStyle(color: AppColors.textHint),
                        ),
                      ),
                      Text(
                        _categoryName!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),

                // Product name
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),

                // Short description
                if (_shortDescription != null)
                  Text(
                    _shortDescription!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                const SizedBox(height: 12),

                // Rating, reviews, sold
                _buildRatingRow(product),
                const SizedBox(height: 16),

                // Price section
                _buildPriceSection(product),
                const SizedBox(height: 20),

                // Variants
                if (_variants.isNotEmpty) ...[
                  _buildVariantsSection(),
                  const SizedBox(height: 20),
                ],

                // Quantity selector
                _buildQuantitySelector(product),
                const SizedBox(height: 24),

                // Specs
                if (_specs.isNotEmpty) ...[
                  _buildSpecsSection(),
                  const SizedBox(height: 24),
                ],

                // Description
                if (product.description != null &&
                    product.description!.isNotEmpty) ...[
                  _buildDescriptionSection(product),
                  const SizedBox(height: 24),
                ],

                // Stock & delivery info
                _buildInfoCards(product),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap, {Color? iconColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor ?? Colors.white, size: 18),
      ),
    );
  }

  Widget _buildImageGallery() {
    final imageUrls = _images.isNotEmpty
        ? _images.map((e) => e['image_url'] as String).toList()
        : [_product?.thumbnail ?? ''];

    return Stack(
      children: [
        PageView.builder(
          controller: _imageController,
          itemCount: imageUrls.length,
          onPageChanged: (i) => setState(() => _currentImageIndex = i),
          itemBuilder: (_, i) => Container(
            color: AppColors.surface,
            child: NetworkImageWidget(
              imageUrl: imageUrls[i],
              width: double.infinity,
              height: 400,
              fit: BoxFit.contain,
            ),
          ),
        ),
        // Image counter
        if (imageUrls.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                imageUrls.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: i == _currentImageIndex ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _currentImageIndex
                        ? AppColors.textPrimary
                        : AppColors.textHint.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        // Thumbnail strip
        if (imageUrls.length > 1)
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(imageUrls.length, (i) {
                  final isActive = i == _currentImageIndex;
                  return GestureDetector(
                    onTap: () {
                      _imageController.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isActive
                              ? AppColors.textPrimary
                              : AppColors.border,
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: NetworkImageWidget(
                          imageUrl: imageUrls[i],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRatingRow(ProductEntity product) {
    return Row(
      children: [
        // Stars
        ...List.generate(5, (i) {
          final fill = product.rating - i;
          return Icon(
            fill >= 1
                ? Icons.star
                : fill >= 0.5
                ? Icons.star_half
                : Icons.star_border,
            color: const Color(0xFFFFD700),
            size: 18,
          );
        }),
        const SizedBox(width: 6),
        Text(
          product.rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '(${product.reviewCount} reviews)',
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const Spacer(),
        // Sold count
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department,
                color: Color(0xFFFF6B35),
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '$_soldCount sold',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection(ProductEntity product) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            CurrencyFormatter.format(_effectivePrice),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -1,
            ),
          ),
          if (product.isOnSale) ...[
            const SizedBox(width: 12),
            Text(
              CurrencyFormatter.format(product.originalPrice!),
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.textHint,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '-${product.discountPercent.toInt()}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVariantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Variant',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_variants.length, (i) {
            final v = _variants[i];
            final isSelected = i == _selectedVariantIndex;
            final price = double.tryParse(v['price'].toString()) ?? 0;
            final inStock = (v['stock_quantity'] ?? 0) > 0;
            return GestureDetector(
              onTap: inStock
                  ? () => setState(
                      () => _selectedVariantIndex = _selectedVariantIndex == i
                          ? -1
                          : i,
                    )
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.textPrimary.withValues(alpha: 0.1)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.textPrimary
                        : inStock
                        ? AppColors.border
                        : AppColors.border.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v['name'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: inStock
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(price),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: inStock
                            ? AppColors.textSecondary
                            : AppColors.textHint,
                      ),
                    ),
                    if (!inStock)
                      const Text(
                        'Out of stock',
                        style: TextStyle(fontSize: 10, color: AppColors.error),
                      ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector(ProductEntity product) {
    return Row(
      children: [
        const Text(
          'Quantity',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _qtyButton(Icons.remove, () {
                if (_quantity > 1) setState(() => _quantity--);
              }),
              SizedBox(
                width: 48,
                child: Text(
                  '$_quantity',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _qtyButton(Icons.add, () {
                if (_quantity < product.stockQuantity) {
                  setState(() => _quantity++);
                }
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        child: Icon(icon, color: AppColors.textPrimary, size: 18),
      ),
    );
  }

  Widget _buildSpecsSection() {
    final specEntries = _specs.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Specifications',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Column(
            children: List.generate(specEntries.length, (i) {
              final entry = specEntries[i];
              final isLast = i == specEntries.length - 1;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : const Border(
                          bottom: BorderSide(
                            color: AppColors.border,
                            width: 0.5,
                          ),
                        ),
                ),
                child: Row(
                  children: [
                    _specIcon(entry.key),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 100,
                      child: Text(
                        _formatSpecKey(entry.key),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value.toString(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _specIcon(String key) {
    IconData icon;
    switch (key.toLowerCase()) {
      case 'processor':
        icon = Icons.memory;
      case 'ram':
        icon = Icons.developer_board;
      case 'storage':
        icon = Icons.sd_storage;
      case 'display':
        icon = Icons.smartphone;
      case 'camera':
        icon = Icons.camera_alt;
      case 'battery':
        icon = Icons.battery_full;
      case 'os':
        icon = Icons.phone_android;
      case 'connectivity':
        icon = Icons.wifi;
      default:
        icon = Icons.info_outline;
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: AppColors.textSecondary, size: 16),
    );
  }

  String _formatSpecKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Widget _buildDescriptionSection(ProductEntity product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: Text(
            product.description!,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCards(ProductEntity product) {
    return Column(
      children: [
        _infoCard(
          icon: Icons.inventory_2_outlined,
          title: 'In Stock',
          subtitle: '${product.stockQuantity} units available',
          color: product.isInStock ? AppColors.success : AppColors.error,
          bgColor: (product.isInStock ? AppColors.success : AppColors.error)
              .withValues(alpha: 0.1),
        ),
        const SizedBox(height: 8),
        _infoCard(
          icon: Icons.local_shipping_outlined,
          title: 'Free Delivery',
          subtitle: 'Estimated 2-5 business days',
          color: AppColors.info,
          bgColor: AppColors.info.withValues(alpha: 0.1),
        ),
        const SizedBox(height: 8),
        _infoCard(
          icon: Icons.verified_user_outlined,
          title: '1 Year Warranty',
          subtitle: 'Official manufacturer warranty',
          color: AppColors.success,
          bgColor: AppColors.success.withValues(alpha: 0.1),
        ),
        const SizedBox(height: 8),
        _infoCard(
          icon: Icons.replay_outlined,
          title: '7-Day Returns',
          subtitle: 'Free returns within 7 days',
          color: AppColors.warning,
          bgColor: AppColors.warning.withValues(alpha: 0.1),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          // Total price
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Price',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyFormatter.format(_effectivePrice * _quantity),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Add to cart button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                final product = _product!;
                final variant =
                    _selectedVariantIndex >= 0 &&
                        _selectedVariantIndex < _variants.length
                    ? _variants[_selectedVariantIndex]
                    : null;
                final cartItem = CartItemModel(
                  id: '${product.id}_${variant?['id'] ?? 'default'}_${DateTime.now().millisecondsSinceEpoch}',
                  productId: product.id,
                  variantId: variant?['id'],
                  name: product.name,
                  variantName: variant?['name'],
                  thumbnail: product.thumbnail,
                  price: _effectivePrice,
                  originalPrice: product.originalPrice,
                  quantity: _quantity,
                  stockQuantity: product.stockQuantity,
                  brandName: product.brandName,
                  color: variant?['color'],
                  storage: variant?['storage'],
                );
                context.read<CartBloc>().add(CartAddItem(item: cartItem));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} added to cart'),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_bag_outlined, size: 20),
              label: const Text('Add to Cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textPrimary,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
