import 'dart:io';

import 'package:get/get.dart';

Future<bool> alertExitApp(){
  Get.defaultDialog(
    title: "Exit App",
    middleText: "Are you sure you want to exit?",
    textConfirm: "Yes",
    textCancel: "No",
    onConfirm: (){
      exit(0) ;
    },
    onCancel: (){
      Get.back() ;
    },
    
  ) ;  
  return Future.value(true) ;
}