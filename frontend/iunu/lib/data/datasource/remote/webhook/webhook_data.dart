import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class WebhookData {
 Crud crud;
 WebhookData(this.crud);

 // Get webhook
 Future<dynamic> paymobWebhook() async {
   var response = await crud.getData(AppLink.paymobWebhook);
   return response.fold((l) => l, (r) => r);
 }
 
 // Add webhook
 Future<dynamic> stripeWebhook(Map<String, dynamic> webhookData) async {
   var response = await crud.postData(AppLink.stripeWebhook, webhookData);
   return response.fold((l) => l, (r) => r);
 }
 
 // Get   webhook transactions
 Future<dynamic> tabbyWebhook() async {
   var response = await crud.getData(AppLink.tabbyWebhook);
   return response.fold((l) => l, (r) => r);
 }

 // Get   webhook transactions
 Future<dynamic> tamaraWebhook() async {
   var response = await crud.getData(AppLink.tamaraWebhook);
   return response.fold((l) => l, (r) => r);
 }
}