import '../../../core/network/api_client.dart';

class AdminService {
  final ApiClient _client;
  AdminService(this._client);

  // ─── Dashboard ────────────────────────────────────────────────
  Future<Map<String, dynamic>> getDashboard() async {
    final res = await _client.get('/admin/dashboard');
    return res.data['data'] as Map<String, dynamic>;
  }

  // ─── Orders ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> getOrders({
    int page = 1,
    String? status,
    String? search,
  }) async {
    final res = await _client.get(
      '/admin/orders',
      queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
        'per_page': 20,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<void> updateOrderStatus(
    String orderNumber,
    String status, {
    String? comment,
    String? trackingNumber,
  }) async {
    await _client.put(
      '/admin/orders/$orderNumber/status',
      data: {
        'status': status,
        if (comment != null) 'comment': comment,
        if (trackingNumber != null) 'tracking_number': trackingNumber,
      },
    );
  }

  // ─── Products ─────────────────────────────────────────────────
  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    String? search,
    bool? isActive,
  }) async {
    final res = await _client.get(
      '/admin/products',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        if (isActive != null) 'is_active': isActive ? 1 : 0,
        'per_page': 20,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data) async {
    final res = await _client.post('/admin/products', data: data);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProduct(
    String id,
    Map<String, dynamic> data,
  ) async {
    final res = await _client.put('/admin/products/$id', data: data);
    return res.data as Map<String, dynamic>;
  }

  Future<void> deleteProduct(String id) async {
    await _client.delete('/admin/products/$id');
  }

  Future<void> toggleProductActive(String id, bool isActive) async {
    await _client.put('/admin/products/$id', data: {'is_active': !isActive});
  }

  // ─── Users ────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getUsers({
    int page = 1,
    String? search,
    String? role,
  }) async {
    final res = await _client.get(
      '/admin/users',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        if (role != null && role.isNotEmpty) 'role': role,
        'per_page': 20,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<void> toggleUserActive(String id) async {
    await _client.put('/admin/users/$id/toggle-active');
  }

  // ─── Coupons ──────────────────────────────────────────────────
  Future<Map<String, dynamic>> getCoupons({
    int page = 1,
    String? search,
  }) async {
    final res = await _client.get(
      '/admin/coupons',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        'per_page': 20,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createCoupon(Map<String, dynamic> data) async {
    final res = await _client.post('/admin/coupons', data: data);
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<void> deleteCoupon(String id) async {
    await _client.delete('/admin/coupons/$id');
  }

  Future<void> updateCoupon(String id, Map<String, dynamic> data) async {
    await _client.put('/admin/coupons/$id', data: data);
  }

  Future<void> toggleCouponActive(String id, bool current) async {
    await _client.put('/admin/coupons/$id', data: {'is_active': !current});
  }

  // ─── Brands ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> getBrands({int page = 1, String? search}) async {
    final res = await _client.get(
      '/admin/brands',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        'per_page': 20,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<void> createBrand(Map<String, dynamic> data) async {
    await _client.post('/admin/brands', data: data);
  }

  Future<void> updateBrand(String id, Map<String, dynamic> data) async {
    await _client.put('/admin/brands/$id', data: data);
  }

  Future<void> deleteBrand(String id) async {
    await _client.delete('/admin/brands/$id');
  }

  // ─── Categories ───────────────────────────────────────────────
  Future<Map<String, dynamic>> getCategories({
    int page = 1,
    String? search,
  }) async {
    final res = await _client.get(
      '/admin/categories',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        'per_page': 20,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<void> createCategory(Map<String, dynamic> data) async {
    await _client.post('/admin/categories', data: data);
  }

  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    await _client.put('/admin/categories/$id', data: data);
  }

  Future<void> deleteCategory(String id) async {
    await _client.delete('/admin/categories/$id');
  }
}
