import 'package:iunudash/core/services/services.dart';
import 'package:get/get.dart';

translateDb(columnar , columnen){
  MyServices myServices = Get.find() ;

  if (myServices.sharedPreferences.getString('language') == 'ar'){
    return columnar ;
  }else{
    return columnen ;
  }
}