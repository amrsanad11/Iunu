import 'package:iunu/core/class/StatusRequest.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HandlingDataView extends StatelessWidget {
  const HandlingDataView({
    super.key,
    required this.statusRequest,
    required this.widget,
  });

  final Widget widget;
  final StatusRequest statusRequest;

  @override
  Widget build(BuildContext context) {
    return statusRequest == StatusRequest.loading
        ? Center(
            child: Lottie.asset("assets/loading.json", width: 100, height: 100),
          )
        : statusRequest == StatusRequest.success
        ? widget
        : statusRequest == StatusRequest.failure
        ? Center(child: Text("Failure"))
        : statusRequest == StatusRequest.serverfailure
        ? Center(child: Text("Server Failure"))
        : statusRequest == StatusRequest.offlinefailure
        ? Center(child: Text("Offline Failure"))
        : widget;
  }
}
