import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/core/services/services.dart';
import 'package:iunu/core/services/whatsapp_service.dart';
import 'package:iunu/data/datasource/remote/checkout/checkout_data.dart';
import 'package:get/get.dart';

class CheckoutController extends GetxController {
  CheckoutData checkoutData = CheckoutData(Get.find());
  MyServices myServices = Get.find();

  StatusRequest statusRequest = StatusRequest.none;

  // Checkout data
  Map<String, dynamic>? selectedAddress;
  String selectedPaymentMethod = 'card'; // card, wallet, cash_on_delivery
  List<Map<String, dynamic>> cartItems = [];
  double subtotal = 0.0;
  double tax = 0.0;
  double shipping = 0.0;
  double total = 0.0;

  String? orderId;

  @override
  void onInit() {
    super.onInit();

    // Get cart data from arguments
    if (Get.arguments != null) {
      cartItems = List<Map<String, dynamic>>.from(
        (Get.arguments['cartItems'] as List?) ?? [],
      );
      subtotal = Get.arguments['subtotal'] ?? 0.0;
      tax = Get.arguments['tax'] ?? 0.0;
      shipping = Get.arguments['shipping'] ?? 0.0;
      total = Get.arguments['total'] ?? 0.0;
    }
  }

  void selectAddress(Map<String, dynamic> address) {
    selectedAddress = address;
    update();
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod = method;
    update();
  }

  Future<void> placeOrder() async {
    if (selectedAddress == null) {
      Get.snackbar(
        'Address Required',
        'Please select a delivery address',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    // Prepare order data
    Map<String, dynamic> orderData = {
      'address_id': selectedAddress!['id'],
      // 'payment_method': selectedPaymentMethod,
      'payment_method': 'paymob',
      'items': cartItems
          .map(
            (item) => {
              'product_id': item['product_id'],
              'quantity': item['quantity'],
              'price': item['price'],
              'subtotal': item['subtotal'],
              'product_name': item['product_name'],
            },
          )
          .toList(),
    };
    var response = await checkoutData.createOrder(orderData);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        orderId = response['data']['order_id'];
        
        // Send order details via WhatsApp
        try {
          await WhatsAppService.sendOrderDetailsToWhatsApp(
            orderId: orderId ?? '',
            total: total,
            paymentMethod: selectedPaymentMethod,
            deliveryAddress: _formatDeliveryAddress(),
            items: cartItems,
          );
        } catch (e) {
          // Log error but don't stop the order process
          print('WhatsApp message error: $e');
          // Optionally show warning but continue
          Get.snackbar(
            'Note',
            'Order placed but WhatsApp message could not be sent',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
        
        // If payment method is card or wallet, initiate payment
        if (selectedPaymentMethod == 'card' ||
            selectedPaymentMethod == 'wallet') {
          await initiatePayment();
        } else {
          // Cash on delivery - go directly to success
          Get.offAllNamed(
            AppRoutes.orderSuccess,
            arguments: {'orderId': orderId},
          );
        }
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to place order',
          snackPosition: SnackPosition.BOTTOM,
        );
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> initiatePayment() async {
    if (orderId == null) return;

    statusRequest = StatusRequest.loading;
    update();

    Map<String, dynamic> checkoutPayload = {
      'order_id': orderId,
      'payment_method': selectedPaymentMethod,
      'amount': total,
    };

    var response = await checkoutData.createCheckout(checkoutPayload);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        // Get payment URL or token
        String? paymentUrl = response['data']['payment_url'];

        if (paymentUrl != null) {
          // Navigate to payment webview or external browser
          // For now, we'll simulate success
          await Future.delayed(const Duration(seconds: 2));
          await verifyPayment();
        }
      } else {
        Get.snackbar(
          'Payment Error',
          response['message'] ?? 'Payment initiation failed',
          snackPosition: SnackPosition.BOTTOM,
        );
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> verifyPayment() async {
    if (orderId == null) return;

    var response = await checkoutData.verifyPayment(orderId!);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success' &&
          response['data']['payment_status'] == 'completed') {
        Get.offAllNamed(
          AppRoutes.orderSuccess,
          arguments: {'orderId': orderId},
        );
      } else {
        Get.snackbar(
          'Payment Failed',
          'Payment verification failed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  void goToAddressList() {
    Get.toNamed(AppRoutes.address);
  }

  void goToAddAddress() {
    Get.toNamed(AppRoutes.addAddress);
  }

  /// Format delivery address for WhatsApp message
  String _formatDeliveryAddress() {
    if (selectedAddress == null) return '';
    
    return '${selectedAddress!['full_name'] ?? ''}\n'
        '${selectedAddress!['street'] ?? ''}, ${selectedAddress!['city'] ?? ''}\n'
        '${selectedAddress!['state'] ?? ''} ${selectedAddress!['country'] ?? ''}\n'
        'Phone: ${selectedAddress!['phone'] ?? ''}';
  }
}
