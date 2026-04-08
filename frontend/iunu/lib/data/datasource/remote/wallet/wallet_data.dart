import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class WalletData {
 Crud crud;
 WalletData(this.crud);

 // Get wallet balance
 Future<dynamic> getWalletBalance() async {
   var response = await crud.getData(AppLink.walletBalance);
   return response.fold((l) => l, (r) => r);
 }
 
 // Add funds to wallet
 Future<dynamic> addFunds(Map<String, dynamic> walletData) async {
   var response = await crud.postData(AppLink.addFunds, walletData);
   return response.fold((l) => l, (r) => r);
 }
 
 // Get wallet transactions
 Future<dynamic> getWalletTransactions() async {
   var response = await crud.getData(AppLink.walletTransactions);
   return response.fold((l) => l, (r) => r);
 }
}