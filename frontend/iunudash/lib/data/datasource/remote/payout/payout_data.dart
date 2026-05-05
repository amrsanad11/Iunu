import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class PayoutData {
  Crud crud;
  PayoutData(this.crud);

  Future<dynamic> getPayoutBalance() async {
    var response = await crud.getData(ApiLinks.balance);
    return response.fold(
      (l) => throw Exception('Failed to load payout balance: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getPayoutStats() async {
    var response = await crud.getData(ApiLinks.payoutstats);
    return response.fold(
      (l) => throw Exception('Failed to load payout stats: $l'),
      (r) => r,
    );
  }

  Future<dynamic> requestPayout(Map<String, dynamic> payoutData) async {
    var response = await crud.postData(ApiLinks.payoutrequest,  payoutData);
    return response.fold(
      (l) => throw Exception('Failed to request payout: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getPayoutHistory() async {
    var response = await crud.getData(ApiLinks.payouthistory);
    return response.fold(
      (l) => throw Exception('Failed to load payout history: $l'),
      (r) => r,
    );
  }



  
}