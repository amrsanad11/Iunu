import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  // Egyptian phone number for orders (01123986798 -> 201123986798)
  static const String orderPhoneNumber = '201123986798';

  /// Send order details via WhatsApp
  /// Converts Egyptian number format (01X) to international format (201X)
  static Future<void> sendOrderDetailsToWhatsApp({
    required String orderId,
    required double total,
    required String paymentMethod,
    required String deliveryAddress,
    required List<Map<String, dynamic>> items , 
  }) async {
    try {
      // Format order details message
      String message = _buildOrderMessage(
        orderId: orderId,
        total: total,
        paymentMethod: paymentMethod,
        deliveryAddress: deliveryAddress,
        items: items,
      );

      // Open WhatsApp with message
      await _openWhatsApp(message);
    } catch (e) {
      throw Exception('Failed to open WhatsApp: $e');
    }
  }

  /// Convert Egyptian phone number (01X) to international format (201X)
  static String _convertEgyptianPhoneToInternational(String phone) {
    if (phone.startsWith('0')) {
      return '20${phone.substring(1)}';
    }
    return phone;
  }

  /// Build formatted order message
  static String _buildOrderMessage({
    required String orderId,
    required double total,
    required String paymentMethod,
    required String deliveryAddress,
    required List<Map<String, dynamic>> items,
  }) {
    String itemsList = items.asMap().entries.map((entry) {
      int index = entry.key + 1;
      var item = entry.value;
      return '$index. ${item['product_name']}\n   Qty: ${item['quantity']} × EGP ${item['price']}';
    }).join('\n');

    return '''
*Order Details*

Order ID: $orderId
Total Amount: EGP $total
Payment Method: $paymentMethod

*Items:*
$itemsList

*Delivery Address:*
$deliveryAddress

Thank you for your order!
''';
  }

  /// Open WhatsApp with pre-filled message
  static Future<void> _openWhatsApp(String message) async {
    // Encode message for URL
    final String encodedMessage = Uri.encodeComponent(message);
    
    // WhatsApp URL scheme with phone and message
    final String whatsappUrl =
        'https://wa.me/$orderPhoneNumber?text=$encodedMessage';

    try {
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(
          Uri.parse(whatsappUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw Exception('Could not launch WhatsApp');
      }
    } catch (e) {
      throw Exception('Failed to launch WhatsApp: $e');
    }
  }
}
