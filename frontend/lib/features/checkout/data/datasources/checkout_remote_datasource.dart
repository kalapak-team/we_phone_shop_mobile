import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../cart/data/models/cart_item_model.dart';

class CheckoutRemoteDataSource {
  final ApiClient _apiClient;

  CheckoutRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  /// Sync local cart to server: clear server cart then add each item.
  Future<void> syncCart(List<CartItemModel> items) async {
    // Clear server cart first
    await _apiClient.delete(ApiConstants.cart);
    // Add each item to server cart
    for (final item in items) {
      await _apiClient.post(
        ApiConstants.cartItems,
        data: {
          'product_id': item.productId,
          if (item.variantId != null) 'variant_id': item.variantId,
          'quantity': item.quantity,
        },
      );
    }
  }

  /// Place an order with payment method.
  Future<Map<String, dynamic>> checkout({
    required String addressId,
    required String paymentMethod,
    String? shippingMethod,
    String? notes,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.checkout,
      data: {
        'address_id': addressId,
        'payment_method': paymentMethod,
        if (shippingMethod != null) 'shipping_method': shippingMethod,
        if (notes != null) 'notes': notes,
      },
    );
    return response.data;
  }

  /// Generate KHQR QR code for an order.
  Future<Map<String, dynamic>> generateKhqr(String orderNumber) async {
    final response = await _apiClient.post(
      '${ApiConstants.paymentKhqr}/$orderNumber/khqr',
    );
    return response.data;
  }

  /// Check payment status (polling).
  Future<Map<String, dynamic>> checkPaymentStatus(String orderNumber) async {
    final response = await _apiClient.get(
      '${ApiConstants.paymentStatus}/$orderNumber/status',
    );
    return response.data;
  }

  /// Confirm payment manually (used when QR was scanned and paid via banking app).
  Future<Map<String, dynamic>> confirmPayment(String orderNumber) async {
    final response = await _apiClient.post('/payments/$orderNumber/confirm');
    return response.data;
  }
}
