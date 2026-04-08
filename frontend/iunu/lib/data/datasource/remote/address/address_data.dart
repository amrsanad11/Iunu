import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class AddressData {
  Crud crud;
  AddressData(this.crud);

  // Get all addresses
  Future<dynamic> getAddresses() async {
    var response = await crud.getData(AppLink.addresses);
    return response.fold((l) => l, (r) => r);
  }

  // Add address
  Future<dynamic> addAddress(Map<String, dynamic> addressData) async {
    var response = await crud.postData(AppLink.createAddress, addressData);
    return response.fold((l) => l, (r) => r);
  }

  // Update address
  Future<dynamic> updateAddress(
    String addressId,
    Map<String, dynamic> addressData,
  ) async {
    var response = await crud.putData(
      AppLink.updateAddress(addressId),
      addressData,
    );
    return response.fold((l) => l, (r) => r);
  }

  // Delete address
  Future<dynamic> deleteAddress(String addressId) async {
    var response = await crud.deleteData(AppLink.deleteAddress(addressId));
    return response.fold((l) => l, (r) => r);
  }

  // Set default address
  Future<dynamic> setDefaultAddress(String addressId) async {
    var response = await crud.postData(
      AppLink.setDefaultAddress(addressId),
      {},
    );
    return response.fold((l) => l, (r) => r);
  }
}
